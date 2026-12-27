Copyright (C) 2019 The LineageOS Project

Device configuration for Sony Xperia XZ2 Compact
=========================================

The Sony Xperia XZ2 Compact (codenamed _"apollo"_) is a high-end smartphone from Sony.

## Android 17 QPR2 (cp4a)

PixelOS selects `custom_apollo.mk` when its product configuration is present.
The camera flag override in `compat/release` keeps CameraService enabled on
the 4.9 Binder driver. SELinux defaults to enforcing in `tama-common`.

All Apollo variants default to file-based encryption (FBE v1). After a sync,
select Apollo as usual. Early product configuration automatically prepares
`system/core/init` and `system/vold` for Linux 4.9. Moving from plaintext
userdata requires a clean install. See [Apollo FBE v1](compat/fbe/README.md)
for compatibility, backup requirements and post-boot checks.

It was announced in July 2019. Release date was August 2019.

## Device specifications

Basic   | Spec Sheet
-------:|:-------------------------
SoC     | Qualcomm SDM845 Snapdragon 845
CPU     | Octa-core (4x2.8 GHz Kryo 385 Gold & 4x1.8 GHz Kryo 385 Silver)
GPU     | Adreno 630
Memory  | 4 GB RAM
Shipped Android Version | 8.0
Storage | 64 GB
Battery | Non-removable Li-Ion 3400 mAh battery
Display | 1080 x 2160 pixels, 18:9 ratio, 5.99 inches, IPS LCD (~403 ppi density)
Camera  | Dual 12 MP, 4-axis OIS, 2x optical zoom, dual PDAF, dual-LED (dual tone) flash

## Device picture

![Sony Xperia XZ2 Compact](https://fdn2.gsmarena.com/vv/pics/sony/sony-xperia-xz2-compact-001.jpg "Sony Xperia XZ2 Compact")
