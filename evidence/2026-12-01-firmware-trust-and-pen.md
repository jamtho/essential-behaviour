# Would the X90F firmware start the Linux USB stick?

**A VM using the Secure Boot keys from an archived X90F firmware capsule refused the unmodified Lubuntu and Debian sticks. It started Lenovo's own EFI loader.** The tablet runs a different Android build. Its current EFI trust database is still unknown. During a subsequent attended visit its loader reported Secure Boot enabled, and the stock Android system returned over USB. [Physical bootloader visit](2026-12-01-x90f-recovery-compatibility.md#observed-on-the-physical-x90f-during-the-attended-visit)

## Firmware evidence

The comparison capsule came from the archived Wi-Fi S100043 BP factory package. Its `BIOSUPDATE.fv` had SHA-256 `e123608127e111f1fad23c5b88aa295ff23ede482fb190e59667b1e952284af1`. UEFIExtract A66 extracted 779 leaf bodies and reported a CRC32 warning in a guided section and two unaligned volumes. The capsule contains the identifier `CHTTRVP1.X64.0514.R1B.1701240934`. The physical S110086 EP unit reports `CHTTYETI.X64.0514.R1B.1701240934`. The revision and timestamp match across the two identifiers. The board prefixes differ. [Archived factory package](https://archive.org/details/yb-1-x-90-f-usr-s-100043-1709020000-ww-08-bp-row-flashfiles) · [Running tablet identity](2026-11-30-yb1-x90f.md)

The capsule's active firmware-variable records include the platform key (`PK`), key-exchange database (`KEK`), allowed and revoked signature databases (`db` and `dbx`), and `SecureBootEnable` set to 1. The 2,111-byte allow-list contains two X.509 certificates, one with subject `CN=DB` and one for the Equifax Secure Certificate Authority. It contains no image hashes or Microsoft UEFI CA certificates. The older Lenovo loader carries a `CN=DB` signature. The Lubuntu loader carries a Microsoft UEFI CA 2011 signature chain. Debian's loader also carries a 2023 chain.

On the physical unit, the ordinary Android shell could not read the EFI allow-list or revocation list. The legacy EFI variable interface exposed entries for `SecureBoot` and `SetupMode`, but their data was unreadable. The Android boot properties report a locked bootloader and green verified boot. The bootloader screen later reported Secure Boot enabled. Its signing authorities remain unknown.

## USB boot controls

We used the same QEMU Q35 machine, xHCI USB controller and OVMF Secure Boot firmware in all four runs. Each used read-only USB media, no internal disk and no network. The baseline was OVMF's Microsoft-enrolled variable store. In a private copy we substituted the five archived variable payloads above, and compared all five byte for byte after reading the store back. Each run got a fresh copy of its specified store.

| OVMF variable store | USB media | Firmware serial output |
| --- | --- | --- |
| Microsoft-enrolled | Verified Lubuntu 24.04.5 desktop amd64 ISO | USB device enumerated. Firmware started its EFI loader. The [earlier live session](2026-11-30-live-media-and-recovery.md) reached LXQt under this policy. |
| Archived X90F key payloads | Same Lubuntu ISO | USB device enumerated. Firmware returned `Access Denied` while loading its EFI executable. |
| Archived X90F key payloads | Verified Debian 13.8 standard live amd64 ISO | USB device enumerated. Firmware returned `Access Denied` at the same stage. |
| Archived X90F key payloads | Isolated FAT volume with the older Lenovo fallback loader | Firmware started the loader. The next message was `Boot device unsupported`. The VM had no Yoga Book internal storage. |

The experiment predicts a refusal **if the physical tablet enforces the same policy**. An external drive can appear in a boot menu and still fail the signature check. Conversely, media detection itself is uncertain on the X90F. An owner reported that their USB drive was absent from the menus. The port maintainer subsequently reported that USB storage worked on their setup after enabling pre-boot USB host mode. This leaves both the USB setting and the enrolled keys on our unit to establish. [X90F owner's and port maintainer's reports](https://github.com/jekhor/yogabook-linux/issues/47)

The workstation evidence is in `~/build/essential-behaviour/factory-menu-study/` under Ubuntu. It includes the capsule, the decoded and read-back variable payloads, and a serial log for each row. The comparison Lenovo EFI executable's SHA-256 is `a20507192faec8eb78d6019085d8410913485cf7e223c291866366287f6fac1b`. [Distribution media and recovery provenance](2026-11-30-live-media-and-recovery.md) · [Debian image verification](2026-11-30-os-bringup.md#debian-live-usb-rehearsal-on-the-workstation)

## What to look for on the first call

The first call can use the existing USB cable. A person beside the tablet shows the full screen when the Android bootloader menu appears. Record its title, the visible choices and any navigation legend. Select ordinary Android start only when its label is clear, then confirm the known model and build over ADB. This establishes a return from the menu. Recovery after a damaged installation is a separate test.

The archived loader contains volume-button and power-button help text near its crash-mode text. Its target names include Android, recovery and fastboot. Neither tells us which options the normal menu on this build will display. Seeing that menu would also leave the separate UEFI removable-device picker untested. [Physical session plan](../research/os-routes.md#boot-and-return)

## How to recognise a real pen stroke after Linux starts

On the unmodified Lubuntu live desktop, we tested the supplied Xorg tools against QEMU's USB Wacom PenPartner alongside a generic USB pointer. `xsetwacom list devices` distinguished the stylus from the eraser. `xinput` identified the stylus event node and its X, Y and pressure axes. A synthetic stroke raised XInput pressure from 0 to 32639 and released it to 0. A separate read of that specific kernel input node showed tip contact (`BTN_TOUCH`), pressure 127, movement on both axes during contact, then pressure 0 and tip release. Its sysfs path identified USB. The physical lower digitiser uses I²C. [Physical controller and driver binding](2026-11-30-panel-bindings.md)

On the tablet's live desktop, run the following in a terminal. Set `pen_id` to the **STYLUS** ID from the first command and `node` to the **Device Node** shown for that ID. Both values below are examples from the VM.

```sh
xsetwacom list devices
pen_id=7
xinput list --long "$pen_id"
xinput list-props "$pen_id"
node=/dev/input/event3
udevadm info -q path -n "$node"
xinput test "$pen_id"
```

Check that the path leads to the lower Wacom I²C controller. Identify the valuator labelled `Abs Pressure` from this session's axis list. With the lower panel in pen mode, ask for one stroke there and lift the pen. Look for changing X and Y, positive pressure in contact and a return to zero. Press Ctrl+C to stop. Record the controller path and which observations passed. A moving cursor alone leaves the source and pressure unresolved. If the stylus is absent, check the board and mode-switch driver bindings before spending time on the drawing application. [Board and switch driver inventory](2026-11-30-live-media-and-recovery.md#what-the-live-filesystem-contains)
