# X90F recovery after the Lenovo catalogue lookup

On 1 December 2026 James reported **no match** after the manual Wi-Fi YB1-X90F lookup in Lenovo Software Fix 7.7.3.12. No firmware was obtained from this lookup. The installed Android release is `YB1-X90F_USR_S110086_1710170829_WW08_EP_ROW`. The result applies to this client and lookup. Lenovo support and other archives may have different holdings. [Client version and lookup procedure](../research/os-routes.md#recovery-acquisition-checkpoint-30-november-2026)

## Exact-build archive search

The lolinet Wi-Fi directory lists three S110086 EP ZIPs, with suffixes `_otafull`, `_SD` and `-flashfiles`. Each exact file URL returned HTTP 403 when the workstation requested its first 40 bytes. The Wayback availability service returned no snapshot for those three URLs. An Internet Archive catalogue search for the model, release and older archive identifier found the S100043 BP package already under study. Other catalogues also list the exact build. We have yet to obtain its bytes and establish provenance. [Wi-Fi directory](https://mirrors-obs-2.lolinet.com/firmware/lenowow/2016/Yoga_Book/YB1-X90F/) · [Second catalogue](https://support.halabtech.com/index.php?a=downloads&b=folder&id=22019) · [Accessible older package](https://archive.org/details/yb-1-x-90-f-usr-s-100043-1709020000-ww-08-bp-row-flashfiles)

## Can the tablet's patch reconstruct recovery from the older boot image?

**The older boot image is too short.** We decoded all three source ranges in the `IMGDIFF2` header of the stock `/system/recovery-from-boot.p` previously copied from this tablet. Byte offsets below start at zero. The end is exclusive.

| Chunk | Source offset | Length | End |
| --- | ---: | ---: | ---: |
| Ordinary binary patch | 0 | 8,493,066 | 8,493,066 |
| Deflate patch | 8,493,066 | 2,436,920 | 10,929,986 |
| Ordinary binary patch | 10,929,986 | 1,476 | 10,931,462 |

Android's patch reader checks the compressed and ordinary input spans against the source image length. The archived S100043 `boot.img` contains 10,892,550 bytes, 38,912 fewer than the minimum the patch references. The optional resource data is used after inflating the relevant source chunk. It cannot supply the missing source span. A future candidate can be rejected quickly on this length check. Passing it would still require matching the source content and authenticating the resulting image. [Android 7.1.1 patch reader](https://android.googlesource.com/platform/bootable/recovery/+/android-7.1.1_r1/applypatch/imgpatch.cpp) · [Stock patch and resource hashes](2026-11-30-os-bringup.md#recovery-material-readable-in-android)

## Which parts of the factory partition layout match?

We extracted only the older ZIP member `gpt.bin` for this comparison, checked its ZIP CRC and calculated SHA-256 `1b35dbd7c5f8bfe2eebf91a80f0cefce03ee06aca4e921552fafed5c58cf7cc1`. It is a 1,524-byte Intel partition specification with 14 records. We interpreted its lengths using Intel's reference implementation, including the final entry that fills the available space. On the running S110086 tablet we first checked the model and build, then read the partition names, starts and lengths through Android sysfs. The internal eMMC reported 122,142,720 sectors of 512 bytes. The comparison only read hardware metadata. [Intel partition layout implementation](https://github.com/intel/kernelflinger/blob/ea3aad38e8f5019476e51de18d65ce0d6d433bf3/libkernelflinger/gpt.c#L604-L685)

All 14 names and lengths match when the factory specification is evaluated for this disk. Twelve starting positions also match. The two exceptions are the bootloader entries. Selected values below are in MiB from the start of the disk.

| Partition | Older specification start | Running tablet start | Length |
| --- | ---: | ---: | ---: |
| `android_bootloader` | 1 | 101 | 100 |
| `android_bootloader2` | 101 | 1 | 100 |
| `android_boot` | 201 | 201 | 30 |
| `android_recovery` | 231 | 231 | 30 |
| `android_system` | 1,578 | 1,578 | 3,840 |
| `android_data` | 5,418 | 5,418 | 54,221 |

Intel describes an update that verifies the secondary bootloader and exchanges the two entries' sector ranges. That mechanism would produce the observed ordering. The tablet's update history is unknown. Future inspection should resolve bootloader locations by their current labels. Matching partition sizes leaves firmware compatibility open, and the older factory update profile explicitly formats user data. The complete serial-free measurement and older `gpt.bin` are under `~/build/essential-behaviour/recovery-comparison-S100043/` on the workstation. [Intel bootloader update sequence](https://github.com/intel/kernelflinger/blob/ea3aad38e8f5019476e51de18d65ce0d6d433bf3/doc/fastboot.md#L118-L131) · [Factory profile effects](2026-11-30-live-media-and-recovery.md#what-can-we-recover)

## What might Windows see at the bootloader menu?

The older Lenovo EFI loader contains a USB 2.0 device descriptor with Intel vendor/product ID `8087:09ef`. Intel's reference EFI USB implementation uses the same pair. Android on this tablet enumerated as `17ef:79b0`. The bootloader ID remains a prediction until Windows observes the physical unit change mode. [Intel EFI USB implementation](https://github.com/intel/kernelflinger/blob/ea3aad38e8f5019476e51de18d65ce0d6d433bf3/libefiusb/usb.c#L55-L56) · [Measured Android USB identity](2026-11-30-yb1-x90f.md)

Windows has Google fastboot 37.0.3. We found no explicit match for the candidate ID in its installed OEM driver INFs or in the Lenovo client's driver bundle. We also unpacked the Intel DnX driver distributed with the older archive's Phone Flash Tool Lite 5.5.2.0. Its two device-INF variants list ten other IDs. We ran no archived installer. Windows may still bind an interface by another mechanism. During the attended visit, record the actual USB hardware ID and whether fastboot sees the device. If it does not, use the visible menu to return to Android. A successful normal return is useful even without a Windows bootloader driver. [Archived tool bundle](https://archive.org/details/yb-1-x-90-f-usr-s-100043-1709020000-ww-08-bp-row-flashfiles) · [Menu-only procedure](../research/os-routes.md#boot-and-return)

### Observed on the physical X90F during the attended visit

Before the restart, Windows ADB confirmed the Wi-Fi model, product and S110086 build. Android reported 100% battery and USB power. There were zero fastboot transports. After one `adb -d reboot bootloader` request over the same cable, the Android ADB transport disappeared. Windows registered `USB\VID_8087&PID_09EF` as **Cherry Trail Tablet** with Plug and Play status `CM_PROB_FAILED_INSTALL`. Google's `fastboot devices` still returned zero devices. This confirms the predicted bootloader USB ID on this unit. It also explains why this Windows configuration cannot yet issue a fastboot restart over the cable.

The photograph of the physical screen showed **NORMAL BOOT** highlighted. The legend assigns the volume buttons to move the selection and the power button to select it. The screen also showed **FASTBOOT MODE**, **SECURE BOOT – ENABLED**, **LOCK STATE – locked**, and loader version `kernelflinger-04.1C`. The enrolled signing keys remain unknown. Windows reported the compatible USB interface class `FF/42/03`, problem code 28 and no driver service for the bootloader.

After the instruction to select **NORMAL BOOT** with one short power-button press, the Intel USB device disappeared. The normal Yoga Book interfaces reappeared and authorised ADB returned. We independently read `Lenovo YB1-X90F`, the original `YB1-X90F_USR_S110086_1710170829_WW08_EP_ROW` build and `sys.boot_completed=1`. Kernel uptime was 94 seconds at that check. This demonstrates a round trip through the Android bootloader menu on the existing cable. External-media boot and recovery from an unbootable installation remain untested.
