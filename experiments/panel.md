# What does the Yoga Book lower panel require of a driver?

For this investigation we are keeping the YB1-X90F board and its controllers. We want to bring up the pen and keyboard surface, obtain input reports and establish the conditions for switching or powering down either input. Existing firmware, stock drivers and upstream Linux can each supply part of the answer. A specialised Linux build is one candidate materialisation.

## What this unit establishes

| Component | Observation on the running Android kernel | Engineering significance |
| --- | --- | --- |
| Wacom pen digitiser | The pen input node resolves to I²C client `3-0009`, named `WAC_I2C_EMR`, bound to `wacom_i2c`. | We can follow an actual pen input device back to a bus and a driver on this board. |
| Goodix controller | I²C client `1-0014` identifies as `gt9xx_ts` and is bound to that driver. | The X90 upstream board description independently places a Goodix sensor at address `0x14` in the keyboard half. |
| Flat Keyboard and smartpad | Android registers these under `/sys/devices/virtual/input/`. | A virtual keyboard event is an output of software. Its registration alone cannot identify which bus transaction, driver or userspace process produced it. |

The adapter numbers above are Linux enumeration on the stock build. For a port, identify the controller and board wiring as well as the address. Our earlier pen and keyboard trials established that both input paths worked in the reference system. They supplied no bus trace and established no obligation to reproduce Android's app behaviour. [Driver bindings](../evidence/2026-11-30-panel-bindings.md) · [Operator observations](../evidence/2026-11-30-panel-fold.md)

## Bringing the pen out of reset

Linux v6.12 describes the X90 Wacom client at address `0x09` as HID over I²C. Its board data supplies the HID descriptor register `0x0001`, an active-low reset signal, an interrupt and a 150 ms delay following reset release. The matching transport driver enables supplies, releases reset and waits for the configured delay during power-up. These are facts about a particular implementation. The minimum time before this controller can reliably answer remains unknown. [X90 board data](https://github.com/torvalds/linux/blob/v6.12/drivers/platform/x86/x86-android-tablets/lenovo.c) · [HID-over-I²C power-up path](https://github.com/torvalds/linux/blob/v6.12/drivers/hid/i2c-hid/i2c-hid-of.c)

A public mirror of the Android kernel takes another route. Its board code registers a Wacom client at `0x09`, with a hardware-revision branch for adapter choice. Its Wacom driver sends a device query during probe. In a separate path, a failed wake command triggers a reset helper that holds the line low for 100 ms before driving it high. That 100 ms measures a different interval from upstream's 150 ms after release. Agreement on the address supports further comparison. Correspondence between this source revision and the exact kernel binary on James's tablet is still unverified. [Mirrored board setup](https://github.com/jekhor/yogabook-linux-android-kernel/blob/b7aa015ab794b516da7b6cb76e5e2d427e3b8b0c/arch/x86/platform/intel-mid/device_libs/platform_wacom.c) · [Mirrored Wacom driver](https://github.com/jekhor/yogabook-linux-android-kernel/blob/b7aa015ab794b516da7b6cb76e5e2d427e3b8b0c/drivers/input/touchscreen/wacom_i2c.c)

For a replacement, the useful question is what makes the first transaction succeed. That involves addressing the right controller, establishing power and reset states, and determining when the digitiser is ready. Compare the probe, wake and failure-recovery paths separately. A source constant is a candidate timing constraint. Establishing a hardware bound would take a controller specification or measurements covering the relevant starting states.

## Reuse in a specialised Linux system

The Linux v6.12 switch driver has a platform path for the Android X90 and a WMI path for the Windows X91. It coordinates already-bound keyboard and pen devices. UKL's published kernel submodule points to a Linux 6.3.0 tree containing an earlier Yoga Book WMI driver. Its name alone gives us no evidence that the X90 platform path is available there. [Linux v6.12 switch driver](https://github.com/torvalds/linux/blob/v6.12/drivers/platform/x86/lenovo-yogabook.c) · [Pinned UKL kernel](https://github.com/unikernelLinux/linux/tree/93f08d2f22baaf4d7c6f4c8fd3005c6d0c2271c2) · [Earlier WMI driver](https://github.com/unikernelLinux/linux/blob/93f08d2f22baaf4d7c6f4c8fd3005c6d0c2271c2/drivers/platform/x86/lenovo-yogabook-wmi.c)

The subsequent investigation traced the Android mirror's query and IRQ-to-evdev paths, matched three physical I²C clients to upstream board data, resolved the Ubuntu module aliases and built a RAM-only EFI probe. The equivalent UKL source comparison identified the missing X90 board registration and platform switch path. A real pen contact under a replacement kernel is the next driver acceptance test once boot access is established. [Hardware and VM evidence](../evidence/2026-11-30-os-bringup.md) · [OS routes and estimates](../research/os-routes.md)

## Sources for comparison

- Lenovo lists Android source for YB1-X90F/L under DS118515. Compare the build identifier from the tablet before treating an archive as corresponding source. Archive contents and per-file licences still need inspection. [Lenovo download record](https://pcsupport.lenovo.com/sg/en/products/Tablets/Yoga-Series/YOGA-Book/downloads/DS118515)
- The upstream driver carries a GPL-2.0 identifier. Its existence makes reuse of the switching logic credible. Input drivers, firmware description, power management and a bootable kernel for this unit are further dependencies. [Current upstream source](https://github.com/torvalds/linux/blob/master/drivers/platform/x86/lenovo/yogabook.c)
- Jekhor's umbrella project describes its installation procedure for the X91 Windows models and links component repositories. The Yoga Book Linux project names the X91L as its physical acceptance target. Follow component origins and licences before reuse. [Porting repository](https://github.com/jekhor/yogabook-linux) · [Hardware support boundaries](https://yoga-book.github.io/hardware-support.html)
- An independent Debian guide targets the Android X90L/F and reports firmware differences during pre-boot USB use. Its repository declares GPLv3 and includes packaged binaries. The guide's claims about boot access, individual package provenance and a recovery path for our unit remain unverified. [Android Debian guide](https://github.com/mykolakushch/lenovo-yoga-book-yb1-x90l-debian)
- UKL links an application with a patched Linux kernel and glibc. Its build instructions refer to Linux 6.3, and GitHub identifies the top-level repository as LGPL-2.1. Driver revision, component licences and board support would need checking for an actual build. There is no tablet result from our project yet. [UKL repository](https://github.com/unikernelLinux/ukl)
