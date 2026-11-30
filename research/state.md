# Engineering notebook

## 30 November 2026

The working checkout is the local Windows directory opened for this project, `C:\Users\james\github.com\jamtho\essential-behaviour`. The existing Ubuntu WSL 2 distribution sees the same files at `/mnt/c/Users/james/github.com/jamtho/essential-behaviour`. Keep one copy of the research record. Use the native Linux directory `~/build/essential-behaviour` for build trees and compiler output. Git has no remote.

The host can now compile programs under Linux and run Windows USB ADB from either PowerShell or WSL. The next physical step is to connect and unlock the Yoga Book with a USB data cable, enable USB debugging and accept the authorisation prompt for this computer when it appears. The first inventory and panel trial await the tablet. [Measured host state](../evidence/2026-11-30-host.md)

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
adb_usb=/mnt/c/Users/james/AppData/Local/Microsoft/WinGet/Packages/Google.PlatformTools_Microsoft.Winget.Source_8wekyb3d8bbwe/platform-tools/adb.exe
"$adb_usb" -d get-state
"$adb_usb" -d shell getprop ro.product.model
"$adb_usb" -d shell -T sh < tools/tablet-inventory.sh
```

The script accepts the expected X90F/L model strings and uses stock shell utilities over a single USB session. If the model string differs, compare the physical label before expanding the match. Record successful output under `evidence/` with the date, transport and starting posture. An empty property or an inaccessible path leaves the corresponding fact unresolved. A recovery partition label alone gives no assurance of successful recovery. The script's syntax and wrong-model exit were checked locally. Running it on this Android build is still pending.

### Native WSL USB passthrough

WinGet identified usbipd-win 5.3.0. Automatic approval review rejected installing its system-wide driver and service because the default inbound firewall rule permits local-subnet access to TCP 3240. Installation is pending James's specific approval for that change and immediate restriction of the rule to the WSL virtual adapter. The direct Windows ADB route above is available independently.

If approved, suppress automatic restarts at installation, inspect the effective firewall rule and restrict it to the WSL adapter before sharing a device. WSL reported NAT networking. Windows reported `vEthernet (WSL (Hyper-V firewall))`. Verify the live interface and rule after installation. Check the Yoga Book's identity using its appearance on cable insertion and its USB hardware IDs. Use `usbipd bind --busid <verified-id>` from an administrator shell, then `usbipd attach --wsl --busid <verified-id>` while WSL is running. Check `lsusb` and `adb -d get-state` as the normal Ubuntu user. A new ADB authorisation prompt is possible because Linux has its own host key. Detach when done and unbind to remove persistent sharing. Recheck device identity after a reconnect or change of USB mode. [Microsoft WSL USB guide](https://learn.microsoft.com/en-gb/windows/wsl/connect-usb) · [usbipd-win](https://github.com/dorssel/usbipd-win)

The first behavioural test is whether the panel remembers pen or keyboard selection across a fold and return. [Experiment and source evidence](../experiments/panel.md)
