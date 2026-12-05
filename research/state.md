# Engineering notebook

## 5 December 2026

James chose an independently useful first application for Linux on the X90F. He wants to use a browser for agent work and Tailscale for private network access. The stock Lubuntu Firefox rendered a page and ran JavaScript in a disconnected VM with 4 GiB of RAM. In a persistent virtual USB trial, Firefox read back browser data after reboot and Tailscale started without reinstallation. The live-media shutdown helper caused concern when we observed ext4 write errors. Skipping that helper in the guest eliminated the observed errors on both shutdowns. James offered a spare card believed to be 256 GB. Lenovo's published limit is 128 GB, so record the capacity the tablet actually reports when the card is inserted. [Terminal trial and hardware checks](../evidence/2026-12-05-agent-terminal.md)

The locked X90F answered Ubuntu fastboot over the existing cable. It reported `kernelflinger-04.1C` and acknowledged a normal restart. James saw a local startup credential prompt. Windows subsequently regained authorised ADB on the original S110086 build, with boot complete and temporary USB sharing removed. This gives us a cable exit from the bootloader. The next Linux milestone is to identify an external medium the physical firmware can see and accept. [Physical round trip and USB identities](../evidence/2026-12-05-x90f-fastboot-return.md)

## 1 December 2026

The running tablet identifies an AUO panel, a native 1200 × 1920 DSI mode and a compositor period of about 60 Hz. Six default timings in the older firmware archive match those active dimensions. In a diskless EFI VM, the original Lubuntu kernel displayed a console marker before the live filesystem mounted. The physical firmware-to-Linux display handoff remains open. [Panel identification, timings and early Linux console](../evidence/2026-12-01-x90f-display.md)

Android also exposes a distinct SD slot controller. Lubuntu mounted its live root from an emulated card after a direct kernel start. Standard OVMF offered no boot option for the same card. A default live boot added a partition to the boot medium, while a repeat with `nopersistent` preserved the card contents through live-root mounting. [Physical SD host, firmware control and write comparison](../evidence/2026-12-01-x90f-microsd.md)

Three I²C clients on the running X90F match Lenovo's explicit kernel registration code and upstream Linux's board wiring. The firmware's enabled Atmel touchscreen entry leads to a PnP node while Android actually drives a HiDeep controller at a different address. We also checked which USB drivers the verified Lubuntu ISO can use before mounting its live filesystem and exercised the RAM probe's three-minute power-off path in a VM. [Board, USB handoff and failure rehearsal](../evidence/2026-12-01-x90f-board-and-live-usb.md)

Ubuntu on the Windows PC identified the Yoga Book over the existing cable while Android was running. Windows then regained ADB access on the same Android boot. The next attended test is to repeat the handoff with the Intel bootloader USB identity, query its version, and try the normal restart over the cable. The physical menu remains the demonstrated way back to Android. [Android cable result and bootloader check](../evidence/2026-12-01-windows-fastboot-driver.md#android-mode-usbip-trial-on-the-windows-pc)

The verified Lubuntu image booted with Microsoft's keys in OVMF. It was refused in the same VM with the key payloads from the archived X90F S100043 firmware. Debian was also refused. The Lenovo loader started and reported unsupported boot hardware in the VM. Android on the physical S110086 unit cannot tell us its current EFI allow-list through the authorised shell. The tablet stayed in Android. The experiment and per-case logs are in `~/build/essential-behaviour/factory-menu-study/`. [Firmware evidence and controls](../evidence/2026-12-01-firmware-trust-and-pen.md)

James reported no match for the Wi-Fi X90F in Lenovo Software Fix 7.7.3.12. Three independent-mirror links for the exact S110086 release returned HTTP 403. The older S100043 boot image falls 38,912 bytes short of what the current stock recovery patch needs. The older partition specification correctly predicts all 14 sizes but its two bootloader locations are exchanged on this unit. An authenticated recovery package remains outstanding. [Recovery lookup, patch and physical partition comparison](../evidence/2026-12-01-x90f-recovery-compatibility.md)

The attended bootloader visit and return succeeded over the existing cable. The physical screen showed **NORMAL BOOT**, Secure Boot enabled and the bootloader locked. Windows saw the predicted Intel USB ID but lacked a driver for fastboot. The stock Android build reconnected over ADB and reported boot complete. External boot and exact-model recovery remain open. [Physical menu and verified return](../evidence/2026-12-01-x90f-recovery-compatibility.md#observed-on-the-physical-x90f-during-the-attended-visit) · [Pen test for a later Linux session](../evidence/2026-12-01-firmware-trust-and-pen.md#how-to-recognise-a-real-pen-stroke-after-linux-starts)

## 30 November 2026

The Windows checkout is also available inside the existing Ubuntu WSL 2 distribution under `/mnt/c`. Use the same checkout for the research record and the native Linux directory `~/build/essential-behaviour` for build trees and compiler output. James supplied the GitHub repository for review. [Project remote](https://github.com/jamtho/essential-behaviour)

The host can compile programs under Linux and run Windows USB ADB from either PowerShell or WSL. On connecting the tablet, USB debugging was already authorised. Model and build are now confirmed: Lenovo YB1-X90F, Android 7.1.1, build `YB1-X90F_USR_S110086_1710170829_WW08_EP_ROW`. The boot properties report a locked bootloader and green verified boot state. The kernel exposes an `android_recovery` partition. Its contents and the recovery procedure remain untested. [Host setup](../evidence/2026-11-30-host.md) · [First tablet capture](../evidence/2026-11-30-yb1-x90f.md)

### Reproduce the host setup

Confirm the distribution using `wsl --list --verbose` in PowerShell. Inside Ubuntu the package setup is:

```sh
sudo apt-get update
sudo apt-get install --no-install-recommends git python3 adb fastboot android-sdk-platform-tools-common usbutils build-essential
mkdir -p ~/build/essential-behaviour
```

For the Windows USB transport, install Google's portable package in PowerShell. A new terminal picks up WinGet's PATH change.

```powershell
winget install --exact --id Google.PlatformTools --source winget --scope user
adb -L tcp:localhost:5037 start-server
Get-NetTCPConnection -State Listen -LocalPort 5037 | Select-Object LocalAddress,LocalPort
adb -d get-state
```

### First tablet capture

In Ubuntu, from the project checkout, use the Windows executable for the current direct-USB route. This path was verified on this host. USB debugging authorisation happens on the unlocked tablet. If the response is `unauthorized`, accept the matching prompt and retry. If there is no device, check Windows USB enumeration and the cable first. [Android USB debugging](https://developer.android.com/tools/adb#Enabling)

```sh
local_app_data=$(powershell.exe -NoProfile -Command '$env:LOCALAPPDATA' | tr -d '\r')
adb_usb="$(wslpath -u "$local_app_data")/Microsoft/WinGet/Packages/Google.PlatformTools_Microsoft.Winget.Source_8wekyb3d8bbwe/platform-tools/adb.exe"
"$adb_usb" -d get-state
"$adb_usb" -d shell getprop ro.product.model
"$adb_usb" -d shell -T sh < tools/tablet-inventory.sh
```

The script accepts the expected X90F/L model strings and uses stock shell utilities over a single USB session. If the model string differs, compare the physical label before expanding the match. Record successful output under `evidence/` with the date, transport and starting posture when known. An empty property or an inaccessible path leaves the corresponding fact unresolved. The script ran successfully on the X90F. Its first pass skipped the virtual Halo keyboard and found no by-name links under the paths queried. The updated capture includes the known internal virtual inputs and reads the eMMC partition labels through sysfs.

### Native WSL USB passthrough

James approved installing usbipd-win 5.3.0 on the Windows PC and restricting its inbound TCP 3240 rule to the WSL virtual adapter before sharing the Yoga Book. The upstream x64 MSI matched the WinGet SHA-256 digest `1c984914aec944de19b64eff232421439629699f8138e3ddc29301175bc6d938` and passed Windows Authenticode validation. The setup uses a temporary inbound block while Windows Installer creates its default rule and suppresses host restarts. [Upstream release](https://github.com/dorssel/usbipd-win/releases/tag/v5.3.0)

The installation completed after James accepted the administrator prompt over RDP. Windows reported usbipd-win 5.3.0 and both the `usbipd` service and `VBoxUSBMon` driver running. The active inbound TCP 3240 allow rule covered only the WSL virtual adapter. The working Android handoff used a temporary share, released Windows ADB, and polled for the expected device after attachment. Ubuntu's second check identified `17ef:79b0` at 793 ms. After detaching and removing the share, Windows ADB reconnected to the same running Android boot. [USB handoff and timing evidence](../evidence/2026-12-01-windows-fastboot-driver.md#android-mode-usbip-trial-on-the-windows-pc)

Ubuntu reported NAT networking. Windows identified its interface as `vEthernet (WSL (Hyper-V firewall))`. Each session starts by checking the effective allow rule and identifying the physical USB parent. Windows temporarily hands the device to WSL during attachment. Use `lsusb` to check the measured vendor/product pair. Detach and remove the sharing record after the test, then verify that the Windows transport returned. Android uses `17ef:79b0`. The bootloader uses `8087:09ef` and needs fresh identification and its own sharing record during the attended trial. [Microsoft WSL USB guide](https://learn.microsoft.com/en-gb/windows/wsl/connect-usb) · [Measured bootloader identity](../evidence/2026-12-01-x90f-recovery-compatibility.md#observed-on-the-physical-x90f-during-the-attended-visit)

### Where to resume the hardware work

The stock pen driver advertises X, Y and pressure on the controller at `\_SB_.PCI0.I2C4`, address `0x09`. Ubuntu's 6.8.0-151-generic kernel matches this unit's DMI and includes the board, switch, HID and graphics drivers. A 19 MiB unsigned EFI diagnostic boots to userspace under QEMU/OVMF. The native build is under `~/build/essential-behaviour/ubuntu-6.8.0-151/`; a verified Windows-accessible copy is at `build/linux-probe/EFI/BOOT/BOOTX64.EFI` in this checkout. Boot acceptance and recovery on the physical device are open. The next hardware session should investigate the firmware boot choices and exact-model restore path before attempting a physical Linux boot. [Measured results](../evidence/2026-11-30-os-bringup.md) · [Route assessment](os-routes.md) · [Reproduce the build](../implementations/linux-probe/README.md)

The running tablet exposed a 64-bit EFI handoff. Lubuntu 24.04.5 desktop amd64 booted from read-only virtual USB to an LXQt desktop with Secure Boot enabled. Its image contains the panel switch and matching Wi-Fi firmware. The verified ISO is in `~/build/essential-behaviour/lubuntu-live/`. Debian 13.8 is also available as a boot control. The S100043 recovery comparison and Android OTA verification fixtures are under `~/build/essential-behaviour/`. [Media and recovery evidence](../evidence/2026-11-30-live-media-and-recovery.md) · [Physical session plan](os-routes.md#physical-work-in-order)
