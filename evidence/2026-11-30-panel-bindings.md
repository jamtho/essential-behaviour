# Yoga Book lower-panel driver bindings, 30 November 2026

The running tablet reported `Lenovo YB1-X90F`. This capture used Windows USB ADB and the existing Android shell. It read kernel metadata. The panel mode and posture at capture were unrecorded. [Android build and kernel](2026-11-30-yb1-x90f.md)

```text
[selected input nodes and ancestor drivers]
event11 | Flat Keyboard | /sys/devices/virtual/input/input17
event4 | lenovo-smartpad_ts | /sys/devices/virtual/input/input4
event5 | lenovo-smartpad_wake | /sys/devices/virtual/input/input5
event6 | lenovo-smartpad_touch | /sys/devices/virtual/input/input6
event7 | gpio-lesskey | /sys/devices/platform/gpio-lesskey.1.auto/input/input7
event8 | gpio-keys | /sys/devices/platform/gpio-keys.2.auto/input/input8
event9 | Wacom I2C Digitizer | /sys/devices/pci0000:00/808622C1:03/i2c-3/3-0009/input/input9
[candidate I2C devices]
1-0014 | gt9xx_ts | gt9xx_ts
i2c:gt9xx_ts
3-0009 | WAC_I2C_EMR | wacom_i2c
i2c:WAC_I2C_EMR
```

The first section resolved the device links for selected panel and button names under `/sys/class/input/event*/device`. The second read the I²C clients’ `name`, `driver` symlink and `modalias`. The filter selected names associated with touch and pen drivers. These entries describe kernel bindings at one instant. The collection did not sample the electrical bus or a mode transition.

To repeat the I²C portion on this build, run the following in the authorised tablet shell. Rediscover the clients by name on a different kernel because adapter numbering can change.

```sh
for id in 1-0014 3-0009; do
    device=/sys/bus/i2c/devices/$id
    printf '%s\n' "$id"
    cat "$device/name" "$device/modalias"
    readlink "$device/driver"
done
```
