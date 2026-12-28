Copyright (C) 2019 The LineageOS Project

Device configuration for Sony Xperia XZ2 Compact
=========================================

The Sony Xperia XZ2 Compact (codenamed _"apollo"_) is a high-end smartphone from Sony.

Sony announced the Xperia XZ2 Compact in February 2018.

## Device specifications

Basic   | Spec Sheet
-------:|:-------------------------
SoC     | Qualcomm SDM845 Snapdragon 845
CPU     | Octa-core (4x2.8 GHz Kryo 385 Gold & 4x1.8 GHz Kryo 385 Silver)
GPU     | Adreno 630
Memory  | 4 GB RAM
Shipped Android Version | 8.0
Storage | 64 GB
Battery | 2870 mAh
Display | 5-inch 1080 x 2160 IPS LCD
Camera  | 19 MP rear, 5 MP front

## Building on AOSPA Calcite

From a freshly synced AOSPA Calcite source root (tested with manifest
`7cc777c302f086713f9d0fc0111c613b91ec33f4`), download the Sony recipe and
sync the projects through Barista. Use a dedicated checkout: Barista removes
projects from the previous device recipe when switching products.

```sh
mkdir -p vendor/aospa/products/sony_apollo
curl -fL https://raw.githubusercontent.com/ganendra4u/android_device_sony_apollo/aospa-calcite/compat/beans.xml \
    -o vendor/aospa/products/sony_apollo/beans.xml
python3 vendor/aospa/build/tools/barista.py aospa_sony_apollo
```

After syncing, run the setup script before lunch. It configures sparse checkouts
for the supplemental Lineage projects, patches display, libui and libmeminfo,
removes isolated compute apps' DSP manager access on Tama, restores FBE support
in init and vold, and exports the Sony kernel headers. It also removes four
stale HIDL references from Calcite's restored FCM 6 in `hardware/interfaces`.
The [retrofit patches](compat/retrofit/README.md) restore per-slot partition
handling in the build tools, first-stage mount, fastbootd and update_engine.
Repeat the setup after a sync. Keep local work in these projects backed up.

```sh
bash device/sony/apollo/compat/prepare.sh
export SOONG_NINJA=ninja
source build/envsetup.sh
lunch aospa_sony_apollo cp2a userdebug
m otapackage
```

The OTA is written to `out/target/product/apollo/aospa_sony_apollo-ota.zip`.
For a configuration check only, use `m nothing`. The Ninja executor avoids
missing AIDL `.rsp` files seen with Siso on the verification host.

`aospa_apollo` is the Xiaomi product. The Sony build uses `PRODUCT_DEVICE := apollo`
and `out/target/product/apollo`. The product optionally includes
`vendor/lineage-priv/keys/keys.mk` for signing. Keep this directory outside
the published recipe. Publicly available signing keys are suitable only for
testing: anyone with a copy can sign an update. Use your own private keys
from the first build for any release channel.

To check the kernel and overlays without building a ROM, use the installed
kernel path as the Make target. The generic `kernel` target also builds boot.

```sh
m out/target/product/apollo/kernel dtboimage
python3 device/sony/apollo/compat/kernel/verify-images.py
out/host/linux-x86/bin/avbtool verify_image --image "$ANDROID_PRODUCT_OUT/dtbo.img"
```

For a targeted policy, manifest and HAL build in the default output directory:

```sh
m selinux_policy vendor_manifest.xml vendor_compatibility_matrix.xml \
    product_compatibility_matrix.xml framework_compatibility_matrix.device.xml \
    fstab.qcom fstab.qcom_ramdisk init.qcom.rc init.qcom.usb.rc init.qcom.usb.sh \
    sound_trigger.primary.sdm845 gralloc.sdm845 hwcomposer.qcom libOmxVdec libOmxVenc \
    libui.vendor libui.vendor_32 libtama_camera_egl_32 vendor.somc.hardware.camera.provider@1.0-service \
    android.hardware.power-service.lineage-libperfmgr android.hardware.thermal-service.qti \
    android.hardware.light-service.lineage android.hardware.usb@1.3-service.dual_role_usb \
    vendor.lineage.touch-service.tama vendor.lineage.livedisplay-service.sdm \
    android.hardware.nfc@1.1-service.cxd22xx libwifi-hal-qcom ipacm IPACM_cfg.xml \
    out/target/product/apollo/vendor/priv-app/ModemConfig/ModemConfig.apk
```

### Device notes

- The kernel uses `tama_apollo_dcm_defconfig` with `clang-r547379`. Its build
  rules append the three Docomo DTBs to `Image.gz` and package their matching
  overlays in `dtbo.img`. The default partition layout is for Docomo.
- The full A/B OTA assumes an existing retrofit dynamic partition layout and a
  compatible recovery. It does not convert stock partitions. Do not flash the
  logical images directly to Sony's physical `system`, `vendor` or `oem`.
- The inherited Tama `vbmeta` flags disable boot-time AVB verification. A
  successful host image check does not establish a verified boot chain.
- Back up your data before flashing. Migrating from plaintext userdata to
  [FBE v1](compat/fbe/README.md) requires a format that erases internal storage.
- The Sony vendor tree disables its native wireless display services. The
  `WfdCommon` framework jar remains on the boot class path.
- Test camera, torch, Sony image processing and encrypted cold boot on hardware.
  Calcite's `cp2a` camera service does not expose the `cp4a` freeze-aware flag.

## Device picture

![Sony Xperia XZ2 Compact](https://fdn2.gsmarena.com/vv/pics/sony/sony-xperia-xz2-compact-001.jpg "Sony Xperia XZ2 Compact")
