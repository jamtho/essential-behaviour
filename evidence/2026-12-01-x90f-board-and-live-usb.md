# Which board description can a Linux port use?

The stock YB1-X90F binds the lower pen, lower keyboard surface and upper touchscreen at the same three I²C addresses named in Lenovo's published kernel and in upstream Linux. A port can use the firmware names of the bus controllers. It needs board-specific knowledge to find the devices attached to them. The upper touchscreen supplies a particularly clear test of that distinction.

## Three independently identifiable clients

We checked the Wi-Fi model and S110086 build over authorised USB ADB before reading sysfs. The archived firmware comparison uses Lenovo's older S100043 BP capsule. The vendor source is the checksum-verified DS118515 release, whose kernel revision differs from the installed binary. The upstream comparison uses Linux v6.12. [Source versions](2026-11-30-os-bringup.md#matched-against-lenovos-source-release) · [Lenovo source release](https://pcsupport.lenovo.com/gb/en/downloads/ds118515) · [Upstream board declarations](https://github.com/torvalds/linux/blob/v6.12/drivers/platform/x86/x86-android-tablets/lenovo.c#L95-L167)

| Physical input | Stock Android client and driver | Lenovo board source | Upstream controller and address |
| --- | --- | --- | --- |
| Lower keyboard surface | `1-0014`, `gt9xx_ts` | `platform_gt9xx.c`, adapter 1 by default | `\_SB_.PCI0.I2C2`, `0x14` |
| Lower Wacom pen | `3-0009`, `wacom_i2c` | `platform_wacom.c`, adapter 3 by default | `\_SB_.PCI0.I2C4`, `0x09` |
| Upper touchscreen | `5-006c`, `ist940e` | `platform_ist940e.c`, adapter 5 | `\_SB_.PCI0.I2C6`, `0x6c` |

All three Lenovo files live under `arch/x86/platform/intel-mid/device_libs/` in the published Cherry Trail kernel. Its Wi-Fi production configuration enables all three. Each initialiser obtains the adapter and calls `i2c_new_device` with a name and address. Two files select adapter 4 when `yeti_hw_ver == 0`. The observed bindings agree with their default branches. A reusable board description needs the board revision, the controller path and the address. Stock adapter numbers alone would transfer poorly between kernels. [Physical pen input ancestry](2026-11-30-panel-bindings.md) · [Lenovo source archive and checksum](https://pcsupport.lenovo.com/gb/en/downloads/ds118515)

## The touchscreen the firmware reports

The archived capsule contains a checksum-valid 123,523-byte DSDT with SHA-256 `217d540c9400f9ca12171f67516c19672d906e3870ecd39c58e3d69e21ea7ddd`, and 14 distinct checksum-valid SSDT templates. The running tablet exposes a DSDT of that length and eight SSDTs. Each of the eight lengths occurs in the archive. Its ACPI table files are readable only by root. The length comparison leaves byte identity open. Disassembly of the archived DSDT alongside the eight size-matched templates still left two external methods unresolved. [Firmware versions and capsule digest](2026-12-01-firmware-trust-and-pen.md#firmware-evidence)

The archived DSDT names seven `808622C1` I²C controllers. On the physical unit all seven paths exist and report ACPI status 15. Under the sixth controller, the archive describes `TCS0` as an `ATML1000` touchscreen compatible with `PNP0C50`. Both alternatives in its current-resource method specify address `0x4a`.

On the tablet, that same `TCS0` path reports status 15 and has a physical-node link to a PnP device. Android has **no I²C client at `5-004a`**. The client with a bound touchscreen driver is **`5-006c`**, named `ist940e`. The sibling Atmel and Synaptics alternatives, `TCS3` and `SYN1`, both report status 0. A scan of static I²C serial-bus descriptors in the archived DSDT and 14 SSDTs found none at the three measured input addresses. This scan does not evaluate arbitrary AML or measure bus traffic.

Linux v6.12 matches this unit's three DMI strings and skips automatic ACPI I²C client creation. Its X90 board driver supplies the clients explicitly. For a smaller Linux build, retaining that driver and its GPIO and interrupt dependencies is a concrete starting point. For an independent port, the first pen test is to obtain a contact report at `I2C4/0x09`. A correctly enumerated bus or an enabled ACPI touchscreen alone would leave that test open. [Upstream ACPI exception](https://github.com/torvalds/linux/blob/v6.12/drivers/acpi/x86/utils.c#L321-L331) · [Upstream client wiring](https://github.com/torvalds/linux/blob/v6.12/drivers/platform/x86/x86-android-tablets/lenovo.c#L95-L167)

## Can Lubuntu still read the USB stick after the firmware starts Linux?

The physical Android kernel bound the Intel `8086:22b5` controller to `xhci_hcd` and `8086:22b7` to `dwc3-pci`. It registered `dwc3.0.auto` as a USB device controller. The ACPI OTG node `INT3496:00` reported status 0 in this boot. These observations were made while the tablet was plugged into the Windows PC in peripheral mode. Pre-boot operation with a stick is a separate measurement.

The older capsule's setup component contains the English labels **xHCI Mode**, **USB OTG Support** and **USB VBUS**. Its boot manager contains **Boot From File**. These strings give us names to recognise if a firmware menu is visible on this unit. They leave menu reachability, active settings and removable-media enumeration on S110086 unresolved. The attended photo showed the Android fastboot menu. [Older capsule and community pre-boot USB report](2026-12-01-firmware-trust-and-pen.md#usb-boot-controls)

We indexed all four CPIO archives in the verified Lubuntu 24.04.5 ISO's `/casper/initrd` and compared them with the configuration, built-in list and module inventory from that ISO's live filesystem. The kernel is `7.0.0-31-generic`. The initramfs SHA-256 is `c2e7d76c76232af499d25ad102fdd6a3408a9625f1a684ced03fcb3446e62eaa`. [ISO verification and virtual USB boot](2026-11-30-live-media-and-recovery.md)

| Available during boot | Relevant drivers |
| --- | --- |
| Built into the kernel | xHCI host and PCI support, USB role-switch framework, SCSI disk, loop, SquashFS |
| In the original initramfs | USB mass storage, UAS and OverlayFS |
| On the live filesystem only | Intel xHCI role-switch driver, DWC3 and DWC3 PCI, Intel CHT Whiskey Cove and INT3496 connector drivers, X90 board driver and Yoga Book panel switch |

Ordinary USB mass storage has an early driver path. Whether the micro-USB port stays in host mode across the firmware-to-kernel handoff is still a physical question. If the distribution loader starts and Linux subsequently reports that it cannot find the live medium, capture that exact message. It would distinguish loss of access to the stick from an earlier firmware signature refusal and focus the investigation on port role and storage discovery. The original ISO's early driver inventory and decoded firmware tables are kept in the workstation's Ubuntu research cache.

## A failure rehearsal for the RAM-only probe

We booted the existing EFI diagnostic under QEMU with the tablet's three SMBIOS identity strings, a read-only virtual boot volume, no network and no emulated Yoga Book I²C controllers. Linux 6.8.0-151 reached userspace through 64-bit EFI and took the target-board branch. Its board driver reported a missing `I2C1` handle. The pen and Goodix clients both reported unbound. The probe recorded no pen success, announced its deadline at 167 seconds of kernel uptime and powered the VM off at 182 seconds. This exercises the failure path that would matter if an attended session lost its USB connection. Physical power-off, pen input and acceptance of the diagnostic by the tablet firmware are still unmeasured. [Original diagnostic and VM control](2026-11-30-os-bringup.md)
