# OrangeFox for the Redmi 15 4G / POCO M7 4G (`creek`)

OrangeFox Recovery R12.0 (`fox_12.1`) for creek only (Qualcomm SM6225). It installs to the phone's own `recovery`
partition.

Based on OrangeFox's shared tree for topaz, tapas, sapphire and creek
([OrangeFox/device/topaz](https://gitlab.com/OrangeFox/device/topaz), up to `b2bb6d1`); its history is kept here.
On one of the other phones, use that tree.

## What differs from the shared tree

- Named and built for creek; the installer accepts no other phone.
- Screen height 2340 instead of 2400: the interface was squeezed to 97.5 %.
- Flashlight: creek's LED is `led:torch_0` + `led:switch_0`; the shared tree wrote to `led:torch`, which creek
  does not have. Limited to 100 mA.
- `mkfs.erofs`, `fsck.erofs` and `dump.erofs` are included, for zips that rebuild erofs partitions.
- `/dsp` is ext4, and the boot and super sizes are creek's.

## Status

Built on 25/12/2026. Compared file by file with the build of the shared tree that boots on creek: only the changes
above differ, and every kernel module is the same. **This build itself has not been booted yet.** The flashlight
fix comes from creek's kernel source and still needs a test on a phone.

## Build

    # sync OrangeFox: https://gitlab.com/OrangeFox/sync  (--branch 12.1 --path ~/fox_12.1)
    git clone https://github.com/riza220201/recovery-xiaomi-creek ~/fox_12.1/device/xiaomi/creek
    # external/erofs-utils: replace it with AOSP's 1.8.3 or newer (12.1's has no recovery tools)
    ~/fox_12.1/device/xiaomi/creek/tools/build.sh

The result is `out/target/product/creek/OrangeFox-*.img` and `.zip`.

## Credits

The OrangeFox team, and [chickendrop89's tapas tree](https://github.com/chickendrop89/orangefox_device_xiaomi_tapas).
