# X90F boot and input investigation, 30 November 2026

## Measured on the physical tablet

Stock Lenovo YB1-X90F, Android 7.1.1, build `YB1-X90F_USR_S110086_1710170829_WW08_EP_ROW`. Windows USB ADB reported the device as authorised. The Android shell read sysfs, selected boot properties and input capabilities. Android stayed running throughout. [Initial inventory](2026-11-30-yb1-x90f.md)

| Read on Android | Result |
| --- | --- |
| `/sys/class/dmi/id/{sys_vendor,product_name,product_version}` | `Intel Corporation`, `CHERRYVIEW D1 PLATFORM`, `YETI-11` |
| Board and BIOS | `Cherry Trail Tablet`, `CHTTYETI.X64.0514.R1B.1701240934`, dated 24 January 2017 |
| `ro.boot.flash.locked`, `ro.boot.verifiedbootstate` | `1`, `green` |
| EFI sysfs | Variable names included `Boot0000`, `Boot0001`, `BootOrder`, `BootCurrent`, `OsIndicationsSupported`, `SetupMode` and `SecureBoot`. The shell could not read the SecureBoot/SetupMode values using either standard path. The `fw_platform_size` file was absent. |
| EFI handoff from the stock loader | Four bytes read from `/sys/kernel/boot_params/data` at offset `0x1c0` were `45 4c 36 34` (`EL64`). Lenovo's x86 boot header puts `efi_info.efi_loader_signature` at that offset and its kernel interprets `EL64` as a 64-bit EFI handoff. This establishes the architecture used on this boot. External-media selection and firmware trust remain open. |
| ACPI tables | DSDT present, 123,523 bytes. Reading its signature as the Android shell returned permission denied. The kernel did expose individual ACPI controller paths. |
| Graphics | `inteldrmfb`, connected `DSI-1`, mode `1200x1920`; internal `intel_backlight` present |
| Storage | Internal eMMC descends from `80860F14:00`. The earlier partition inventory identified `android_recovery` on `mmcblk0p4`. No recovery boot or restore has been exercised. |
| Wireless | `wlan0` appeared as a virtual netdev. The shell probes did not establish a physical radio driver or the firmware files an alternative OS needs. |

The controller path comes from `/sys/bus/acpi/devices/808622C1:*/path`. The bus/client and driver come from `/sys/bus/i2c/devices/<client>` and its `driver` link.

| Input surface | Stock client and driver | ACPI controller |
| --- | --- | --- |
| Lower capacitive surface | `1-0014`, `gt9xx_ts` | `\_SB_.PCI0.I2C2` |
| Lower Wacom digitiser | `3-0009`, `WAC_I2C_EMR` → `wacom_i2c` | `\_SB_.PCI0.I2C4` |
| Display touchscreen | `5-006c`, `ist940e` | `\_SB_.PCI0.I2C6` |

On this boot `event9` was named `Wacom I2C Digitizer`. `getevent -p /dev/input/event9` advertised X from 0 to 13,190, Y from 0 to 21,224 and pressure from 0 to 2,047. Key capabilities included pen, eraser, touch and two stylus buttons. Its input ID reported bus `0018` (I²C) and vendor `056a`. These are advertised ranges; no calibration, latency or resolution measurement was made.

### Recovery material readable in Android

On the same build, an ordinary authorised ADB shell could read three stock files. The copies are in `~/build/essential-behaviour/stock-S110086/` on the Ubuntu host. Reading `/system/bin/install-recovery.sh` returned permission denied. The stock boot and recovery images still need an independent source.

| Stock file | Bytes | SHA-256 |
| --- | ---: | --- |
| `/system/recovery-from-boot.p` | 217,470 | `bc02f9bc95f083cf9cfcadb806e888d714fa65d82bfff4a6ca9766badd5bf9df` |
| `/system/etc/recovery-resource.dat` | 1,942,553 | `3fb78d5aba23b09f9d72a91a68f1d76067f03132caaa104471abe48c85ee5d45` |
| `/system/etc/security/otacerts.zip` | 1,135 | `32dd4367eff68e799999c80bfe3888e08cbff3831a5f783c3671e783117fa9fc` |

The certificate archive contained one entry, `releasekey.x509.pem`, with SHA-256 certificate fingerprint `577e297a92c93731b818e2f93335dc640b595c8a976b36bd58982981e5461425`. This is a reference for checking a candidate Android OTA package signature. A full factory package may use a different signing scheme.

### Matched against Lenovo's source release

Lenovo's DS118515 V2.0 archive, `lenovo_yb1_x90f_l_osc_201803.7z`, was 283,507,727 bytes. Its SHA-256 matched Lenovo's published `4844016b3d7d701aac49022f26323268f3ccea9dd1a88164069819a2c8dad5d6`. Under `YB1_source_code/kernel/cht/` we checked the boot-parameter header, `arch/x86/kernel/setup.c`, the Wi-Fi production configuration `arch/x86/configs/yeti_10_row_wifi_usr_defconfig` and the Wacom driver. The configuration enables EFI, the EFI stub, DesignWare I²C, Goodix GT9xx and Wacom I²C. The archive inventory shows no `boot.img` or `recovery.img`. [Lenovo's source release](https://pcsupport.lenovo.com/gb/en/downloads/ds118515)

The vendor's `drivers/input/touchscreen/wacom_i2c.c` and the pinned community copy were byte-identical (21,311 bytes, SHA-256 `778bab40559e4fcea560d67348f35bc282a3b2baa090df6ac5d193f3966050be`). The vendor kernel Makefile gives 3.14.55 and the tablet runs 3.14.79. We can attribute that file to Lenovo's release while leaving the source revision of the running driver open. [Pinned community copy](https://github.com/jekhor/yogabook-linux-android-kernel/blob/b7aa015ab794b516da7b6cb76e5e2d427e3b8b0c/drivers/input/touchscreen/wacom_i2c.c)

## Checked against an alternative kernel

Ubuntu Noble amd64 packages `linux-image-6.8.0-151-generic`, `linux-modules-6.8.0-151-generic` and `linux-modules-extra-6.8.0-151-generic`, all package version `6.8.0-151.151`, were retrieved through Ubuntu APT and extracted into a separate sysroot. We ran `depmod -b` and `modprobe -d … -S 6.8.0-151-generic -R` against that sysroot. The actual tablet DMI alias matched `x86_android_tablets`. The alias for `platform:yogabook-touch-kbd-digitizer-switch` matched `lenovo_yogabook`. The Goodix board ID matched `goodix_ts`; `i2c:hid-over-i2c` included `i2c_hid_of`.

The upstream v6.8 X90 board data names the same three ACPI controllers and I²C addresses as the running tablet. It registers the panel switch and supplies GPIO, reset and interrupt descriptions. Ubuntu's config enables DesignWare I²C, Cherryview pin control, Cherry Trail Whiskey Cove PMIC support, framebuffer console and evdev. Its modules include the board support, panel switch, Wacom HID, Goodix, i915 and LP855x backlight drivers. [Upstream v6.8 board data](https://github.com/torvalds/linux/blob/v6.8/drivers/platform/x86/x86-android-tablets/lenovo.c) · [Switch implementation](https://github.com/torvalds/linux/blob/v6.8/drivers/platform/x86/lenovo-yogabook.c)

The Android source mirror's probe queries the controller for axis and pressure maxima. Its interrupt handler reads a controller report and emits contact, tool, X, Y and pressure through Linux input, ending the frame with `input_sync`. This explains which observable output to compare across kernels. Source identity with the shipping binary remains unverified. [Mirrored Wacom driver](https://github.com/jekhor/yogabook-linux-android-kernel/blob/b7aa015ab794b516da7b6cb76e5e2d427e3b8b0c/drivers/input/touchscreen/wacom_i2c.c)

In UKL's pinned Linux tree, the Yoga Book switch registers a `wmi_driver`. The Android board-registration source in that revision has no YETI-11 match or X90 switch declaration. Upstream v6.8 has both. That identifies two concrete pieces of a backport if we retain the UKL kernel baseline. The supporting subsystem APIs, configuration and transitive dependencies still need a build test. [UKL board table](https://github.com/unikernelLinux/linux/blob/93f08d2f22baaf4d7c6f4c8fd3005c6d0c2271c2/drivers/platform/x86/x86-android-tablets.c) · [UKL switch](https://github.com/unikernelLinux/linux/blob/93f08d2f22baaf4d7c6f4c8fd3005c6d0c2271c2/drivers/platform/x86/lenovo-yogabook-wmi.c)

## Built and run on the workstation

One unsigned x86-64 unified kernel image was built from the packaged Ubuntu kernel, 25 loadable modules and a RAM-resident diagnostic. Local file `build/linux-probe/EFI/BOOT/BOOTX64.EFI`, 19,855,360 bytes, SHA-256 `68fce9c26f22a8596c14932714c9db4bf42567dc000690dee562b8bef1aed314`. This hash identifies the tested artifact. Fresh builds can differ in timestamps. [Builder, initial userspace and VM test](../implementations/linux-probe/README.md)

QEMU 8.2 and OVMF booted that file via the fallback EFI path on a read-only virtual FAT drive, with no network or physical disks attached. Serial output:

```text
[    2.285241] yb-probe: init reached; kernel=6.8.0-151-generic efi_bits=64
[    2.302498] yb-probe: board=Standard PC (Q35 + ICH9, 2009) / pc-q35-8.2
[    2.304938] yb-probe: board differs from X90F; hardware probe skipped
[    2.305535] yb-probe: diagnostic complete
```

An isolated userspace fixture also tested the pen checker with synthetic ioctl responses and event frames. It accepted an in-range I²C pen contact and rejected hover, USB input, finger-only capability, a dropped frame, zero pressure and an out-of-range coordinate. Physical boot, driver probe, visible display output and an actual pen report under the new kernel remain untested.

## Debian live USB rehearsal on the workstation

The 64-bit stock EFI handoff motivated a test of Debian's unmodified amd64 standard live image. We downloaded `debian-live-13.8.0-amd64-standard.iso` (2,024,095,744 bytes) into `~/build/essential-behaviour/debian-live/`. We checked the detached signature on `SHA512SUMS` with `gpgv`, the Debian role keyring and the CD signing key fingerprint published by Debian, `DF9B9C49EAA9298432589D76DA87E80D6294BE9B`. The image SHA-512 matched the signed manifest, `ad6ecd351993f03a5863f73f0cf5a06a43c230a5fa73d6823fe6d11c8dd2eeb6df43da5153a01c6fa1c4356c5c77a22910a81c8d2e47987df5a20138fd31ebcf`. [Debian live images](https://www.debian.org/CD/live/) · [Debian image verification](https://www.debian.org/CD/verify)

QEMU used a Q35 machine with SMM, secure pflash, `OVMF_CODE_4M.secboot.fd` and a private copy of the pre-enrolled `OVMF_VARS_4M.ms.fd`. We attached the ISO as a read-only removable USB storage device on an emulated xHCI controller. The guest had 2 GiB RAM, with no internal disk or network adapter. The firmware serial log showed it starting the USB drive. The GRUB screen highlighted **Live system (amd64)**. Selecting it reached the automatic `user@debian` console on kernel `6.12.117+deb13-amd64`. In that guest the EFI `SecureBoot` variable's data byte was 1. This tests the distribution media against the VM's enrolled keys. Lenovo firmware acceptance and USB startup still require a physical trial.

The ISO's own `live/filesystem.squashfs` contains a kernel configuration with `CONFIG_X86_ANDROID_TABLETS=m`, `CONFIG_HID_WACOM=m`, `CONFIG_I2C_HID_OF=m`, `CONFIG_TOUCHSCREEN_GOODIX=m` and `CONFIG_DRM_I915=m`. Its module aliases match the tablet's `YETI-11` DMI. The same configuration says `# CONFIG_YOGABOOK is not set`, and its aliases contain no match for `platform:yogabook-touch-kbd-digitizer-switch`. This image is a candidate for testing the boot path. A failed pen-mode change on it would tell us little about the physical pad. The Ubuntu package checked above includes the switch driver.
