# A live Linux image for the X90F and an older factory recovery package

## Which image should go on the test USB stick?

**Lubuntu 24.04.5 desktop amd64 is the best-tested candidate so far.** We booted the unmodified release to a live desktop in QEMU, then checked the drivers in that exact image against the physical Yoga Book. It covers both the initial boot experiment and a later lower-panel pen trial. The tablet stayed in stock Android throughout.

The file `lubuntu-24.04.5-desktop-amd64.iso` was 4,064,491,520 bytes. Its SHA-256 was `303a769f681014c801844e33d7918842878067eb644e3c418d699db25f4b4bc6`. We verified the detached signature on `SHA256SUMS` with the Ubuntu CD image key, fingerprint `843938DF228D22F7B3742BC0D94AA3F0EFE21092`, before comparing the image digest. A verified copy is staged in `~/build/essential-behaviour/lubuntu-live/` in Ubuntu on the workstation. [Official release directory](https://cdimage.ubuntu.com/lubuntu/releases/24.04/release/) · [Ubuntu image verification](https://documentation.ubuntu.com/security/software-integrity/image-verification/)

On 1 December we repeated the boot with Secure Boot keys from an archived X90F capsule. The VM refused this same image. Whether the tablet's current policy accepts it remains open. [Firmware comparison](2026-12-01-firmware-trust-and-pen.md#usb-boot-controls)

The QEMU guest had 4 GiB of RAM, an emulated xHCI controller, read-only USB media, no internal disk and no network adapter. OVMF used secure pflash and a private copy of its Microsoft-enrolled variable store. The first GRUB choice was **Try or Install Lubuntu**. That led to a graphical chooser. Selecting **Try Lubuntu** opened the LXQt desktop. The running guest reported:

```text
$ uname -r
7.0.0-31-generic
$ mokutil --sb-state
SecureBoot enabled
$ findmnt -no source,fstype /
/cow   overlay
$ findmnt -no source,fstype /cdrom
/dev/sda1 iso9660
```

These screen labels apply after the tablet firmware has accepted the USB stick. We have yet to see the tablet's own boot menu or establish which external images it trusts.

### What the live filesystem contains

We inspected `casper/filesystem.squashfs` and its kernel configuration, module aliases, dependency files and firmware. The kernel package was `7.0.0-31.31~24.04.1`. The previous Debian 13.8 live image supplied a boot control but omitted the lower-panel switch. [Debian comparison](2026-11-30-os-bringup.md#debian-live-usb-rehearsal-on-the-workstation)

| Function | Evidence from this Lubuntu image |
| --- | --- |
| Android Yoga Book board | The `YETI-11` DMI alias resolves to `x86_android_tablets`. |
| Lower-panel mode switching | `CONFIG_YOGABOOK=m`. The platform alias `yogabook-touch-kbd-digitizer-switch` resolves to `lenovo_yogabook`. |
| Pen and touch | The image contains `i2c_hid_of`, `wacom`, `goodix_ts` and `hideep`. It also ships XInput and the Xorg Wacom driver. |
| Display and backlight | The image contains `i915` and `lp855x_bl`. The LPSS platform PWM provider is built in. |
| Wi-Fi | The physical PCI alias resolves to `brcmfmac`. The firmware binary, regulatory data and X90 board configuration all resolve to readable, valid Zstandard files. |

Against the extracted module tree, `modprobe --show-depends` resolved the board, switch, four input drivers above, graphics, backlight, wireless, PWM and GPIO/PMIC LED providers. For each loadable dependency it reported, we checked the file existed. Runtime binding, physical interrupts, display output, pen pressure and Wi-Fi association still require the tablet.

### How we identified the radio

An authorised, read-only ADB session on `YB1-X90F_USR_S110086_1710170829_WW08_EP_ROW` found PCI function `0000:01:00.0`, vendor/device `14e4:43ec`, subsystem `14e4:0000`, class `028000`. Its stock PCI driver link ended in `pcieh`, and `/proc/modules` listed `bcmdhd_pcie`. The factory firmware directory contained Broadcom 4356 A2 PCIe filenames. This identifies the transport even though Android presents `wlan0` under a virtual sysfs path.

Lubuntu's `brcmfmac4356-pcie.bin.zst` and `.clm_blob.zst` links resolved to Cypress files. It also shipped `brcmfmac4356-pcie.Intel Corporation-CHERRYVIEW D1 PLATFORM.txt.zst`. The upstream firmware change identifies the X90F/L as the source board for that NVRAM configuration. [Upstream board configuration](https://kernel.googlesource.com/pub/scm/linux/kernel/git/hansg/linux-firmware/+/76ad2755a29fcace1a948b4413313dfac3aff284)

## What can we recover?

**We still lack an authenticated restore package for the installed S110086 build.** A public archive lists three candidates with the precise model and build string, labelled `otafull`, `SD` and `flashfiles`. The archive returned HTTP 403 to the workstation for the OTA lookup. Those entries establish filenames to search for. They leave the contents, authenticity, supported starting states and data-loss behaviour open. [Archive listing](https://mirrors-obs-2.lolinet.com/firmware/lenowow/2016/Yoga_Book/YB1-X90F/)

We could inspect an older Wi-Fi package, `YB1-X90F_USR_S100043_1709020000_WW08_BP_ROW-flashfiles.zip`, through public HTTP byte ranges. The ZIP directory had 19 entries. We read the two JSON manifests and selected images offline. The archive includes Android boot and recovery images, an EFI system volume, a firmware capsule, a partition table and system images. The following results apply to **S100043 BP**. The tablet runs **S110086 EP**. [Archived comparison package](https://archive.org/details/yb-1-x-90-f-usr-s-100043-1709020000-ww-08-bp-row-flashfiles)

| Default profile | Effects in the text manifest |
| --- | --- |
| `flash_update.json`, profile `update` | Marks formatting the data partition as mandatory. Also writes the bootloader and recovery. Running the default profile would put user data at risk even though its name says “update”. |
| `flash_recover_dnx.json`, profile `blank` | Describes complete data loss, initialises the partition table and erases both bootloader partitions. |

The older EFI volume's manifest maps `Android-IA` to `\EFI\BOOT\bootx64.efi`; its executable contains the text `kernelflinger-04.1C`. The tablet reports a bootloader label ending in `kernelflinger-04_1c`. Both older Android images contain kernel `3.14.79-x86_64-g8bd197c`; the running unit reports `3.14.79-x86_64-g7f80a31`. Version labels give us a comparison point. The different kernel commits rule out an exact kernel match.

The older boot and recovery images passed RSA/SHA-256 verification against the certificate embedded in their Android Verified Boot v1 trailers. We checked both the signed byte length and the intended partition. The embedded certificate fingerprint was `493bf1056b3371f951ca3cf4a9a96ce842df04ef2e34813ec519719b95941ebe`. Its public key differs from the current system's OTA public key. We have yet to establish the tablet bootloader's trust in that image-signing key. Separately, the older recovery ramdisk's `res/keys` contains an RSA modulus matching the current system's OTA certificate. This helps explain what a future OTA signature check can establish. [Android boot signature format](https://android.googlesource.com/platform/docs/source.android.com/+/126616c1a409b70b4eeef1db490b62b67286b97c/en/security/verifiedboot/verified-boot.html) · [Measured stock OTA certificate](2026-11-30-os-bringup.md#recovery-material-readable-in-android)

For a candidate whole-file-signed Android OTA, we exercised a workstation check using the Android 7.1.1 project's signed RSA/SHA-256 fixture. OpenSSL verified the signed byte range against the independently supplied fixture certificate. The check rejected the same archive when given the Yoga Book's OTA certificate, an unsigned ZIP, and a copy with one signed byte changed. This is a way to test the next candidate offline. We still need to match its authenticated target/build metadata and determine how stock recovery could apply it. Factory flash archives have a different format and need their own provenance checks. [Android recovery fixtures](https://android.googlesource.com/platform/bootable/recovery/+/android-7.1.1_r1/tests/testdata/) · [Android host verifier](https://android.googlesource.com/platform/build/+/a0b3f427cab3bb2ea38515760f5a7e913b7b5dfe/tools/releasetools/check_ota_package_signature.py)
