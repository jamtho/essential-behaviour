# Returning the physical X90F to Android over the cable

On 5 December 2026 the locked Wi-Fi Yoga Book answered Ubuntu fastboot's version query and accepted an ordinary restart. Windows subsequently regained authorised ADB access to the original Android build. James was beside the tablet throughout. He observed a local startup credential prompt on its return. Allow for someone to handle that prompt on a future cold start.

| Stage | Observation |
| --- | --- |
| Before restart | Windows identified one unshared Android USB parent, `17ef:79b0`. ADB reported `Lenovo YB1-X90F`, build `YB1-X90F_USR_S110086_1710170829_WW08_EP_ROW` and boot complete. The tablet reported USB power and 100% battery. |
| Bootloader entry | After `adb -d reboot bootloader`, Windows enumerated Intel `8087:09ef` on the same physical port. With the inbound rule restricted to the WSL adapter, usbipd-win temporarily shared that parent and attached it to Ubuntu. |
| Linux USB discovery | The ordinary Ubuntu user had read/write access to the device node. Its interface was `ff/42/03`, with bulk OUT endpoint `02` and bulk IN endpoint `81`. |
| Fastboot version | Ubuntu fastboot 34.0.4 listed the Linux USB port. Addressed by that port, `getvar version-bootloader` returned `kernelflinger-04.1C`, matching the physical menu photographed on 1 December. |
| Cable restart | A fresh check identified the same Intel device, fastboot interface and listed port. The ordinary `fastboot -s <port> reboot` command returned `OKAY` and exit status 0. James then reported the Android startup credential screen. Windows observed `17ef:79af` on the port and zero ADB transports during this stage of the return. |
| Android verified | The original `17ef:79b0` USB parent and authorised ADB returned. The model and full build matched the starting values, `sys.boot_completed=1`, and kernel uptime was 117.59 seconds at the check. Both Yoga Book USB identities were unshared. Android reported green verified boot, a locked bootloader and block encryption. |

The first read-only probe timed out even though Ubuntu could access the USB device. Its parser expected a lower-case `fastboot` word and a port on the same output line. This client printed `Fastboot` and put `usb:1-1` on the following line. Matching the port from the identified Linux sysfs node against the tokens in `fastboot devices -l` selected the tablet and produced the version reply. The workstation probe now accepts this layout. Four fixture cases exercised the observed layout, a single-line listing, a unique serial fallback and an unrelated port.

Future sessions can use the cable for a normal bootloader exit. The observed interactive stage still matters if the intended result is a usable Android debugging session. Booting external media and restoring a damaged Android installation remain separate experiments. [Earlier physical fallback](2026-12-01-x90f-recovery-compatibility.md#observed-on-the-physical-x90f-during-the-attended-visit) · [Workstation setup and read-only probe](2026-12-01-windows-fastboot-driver.md#a-read-only-check-before-the-attended-restart)
