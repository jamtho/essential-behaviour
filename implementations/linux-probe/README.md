# A RAM-only Linux probe for the YB1-X90F

This x86-64 EFI application packages an Ubuntu distribution kernel, selected modules and a small initramfs. It boots via the standard removable-media filename. On the measured board identity, the init program loads the selected providers, reports driver bindings and waits for a fresh contact on the internal Wacom I²C client. The pen checker requires touch, nonzero pressure and in-range coordinates in a completed evdev frame. It retains no stroke data. The init program mounts only devtmpfs, proc and sysfs. The image contains no installer or network service.

On a matching physical board the program asks the kernel to power off 15 seconds after a confirmed contact, or after about three minutes if the probe stalls. This bounds a session without relying on a network connection or a writable filesystem. The VM smoke test ends from the host.

### Workstation build and boot test

We ran the following commands from the repository root in Ubuntu 24.04 amd64 under WSL 2. The final two commands use the probe scripts in the local engineering checkout. These package versions were available in the signed Ubuntu index on the day of the experiment. If the ABI has aged out, select a currently available matching image/modules/modules-extra set and repeat the alias and hardware checks.

```bash
sudo apt-get install --no-install-recommends busybox-static build-essential cpio kmod zstd \
    systemd-ukify systemd-boot-efi qemu-system-x86 ovmf
kernel=6.8.0-151-generic
work="$HOME/build/essential-behaviour/ubuntu-6.8.0-151"
mkdir -p "$work/packages" "$work/sysroot"
(
    cd "$work/packages" &&
    apt-get download "linux-image-$kernel" "linux-modules-$kernel" "linux-modules-extra-$kernel" &&
    for package in ./*.deb; do dpkg-deb -x "$package" "$work/sysroot" || exit 1; done
)
depmod -b "$work/sysroot" "$kernel"
bash implementations/linux-probe/build.sh "$kernel" "$work/sysroot" "$work/esp"
bash implementations/linux-probe/smoke.sh "$work/esp" "$work/serial.log"
```

The host test boots the EFI image from a read-only virtual disk. The x86 PC in QEMU has a different DMI identity, so success requires both the 64-bit EFI userspace marker and explicit reporting that the target-only hardware test was skipped. The final image is unsigned, even though its constituent Ubuntu kernel was distributed as a signed package. No EFI firmware acceptance or physical board support has yet been demonstrated on this tablet. [Measured results](../../evidence/2026-11-30-os-bringup.md) · [Physical acceptance and recovery](../../research/os-routes.md)
