# Run in a stock Android shell through USB ADB. See research/state.md.
# Use one shell session so the identity check applies to all subsequent reads.
model=$(getprop ro.product.model) || exit 1
case "$model" in
    YB1-X90F|YB1-X90L|'Lenovo YB1-X90F'|'Lenovo YB1-X90L') ;;
    *) echo 'Unrecognised model. Check ro.product.model and the physical model label before collecting an inventory.' >&2; exit 2 ;;
esac

for prop in ro.product.model ro.product.device ro.product.board ro.hardware \
    ro.product.cpu.abilist ro.product.cpu.abi ro.build.version.release \
    ro.build.version.sdk ro.build.display.id ro.bootloader ro.boot.verifiedbootstate \
    ro.boot.flash.locked sys.usb.config sys.usb.state; do
    printf '%s=' "$prop"
    getprop "$prop"
done
printf 'kernel_release='
uname -r
printf 'kernel_machine='
uname -m
grep -m 1 '^model name' /proc/cpuinfo

for field in bios_vendor bios_version bios_date; do
    path=/sys/class/dmi/id/$field
    if [ -r "$path" ]; then
        printf '%s=' "$field"
        cat "$path"
    fi
done

echo '[internal input device names]'
for entry in /sys/class/input/event*; do
    [ -r "$entry/device/name" ] || continue
    case "$(readlink -f "$entry")" in
        */bluetooth/*|*/usb[0-9]*/*) continue ;;
        */virtual/*)
            # Stock Android exposes the Halo keyboard and smartpad as virtual inputs.
            case "$(cat "$entry/device/name")" in
                'Flat Keyboard'|lenovo-smartpad_ts|lenovo-smartpad_wake|lenovo-smartpad_touch) ;;
                *) continue ;;
            esac ;;
    esac
    printf '%s ' "${entry##*/}"
    cat "$entry/device/name"
done

echo '[partition sizes in 1024-byte blocks]'
cat /proc/partitions
echo '[kernel eMMC partition names and labels]'
for info in /sys/block/mmcblk0/mmcblk0p*/uevent; do
    [ -r "$info" ] || continue
    grep -E '^(DEVNAME|PARTNAME)=' "$info"
done
echo '[partition labels exposed to the shell]'
for directory in /dev/block/by-name /dev/block/platform/*/by-name; do
    [ -d "$directory" ] && [ -x "$directory" ] || continue
    for partition in "$directory"/*; do
        [ -L "$partition" ] || continue
        target=$(readlink "$partition")
        printf '%s %s\n' "${partition##*/}" "${target##*/}"
    done
    break
done
