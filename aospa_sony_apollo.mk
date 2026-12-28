#
# Copyright (C) 2018-2020 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# AOSPA already uses aospa_apollo for the Xiaomi Mi 10T.
PRODUCT_GMS_CLIENTID_BASE := android-sony
TARGET_BOOT_ANIMATION_RES := 1080
WITH_GMS := true

$(call inherit-product, device/sony/apollo/device.mk)
$(call inherit-product, vendor/aospa/target/product/aospa-target.mk)

# Setup keystore
-include vendor/lineage-priv/keys/keys.mk

PRODUCT_NAME := aospa_sony_apollo
PRODUCT_DEVICE := apollo
PRODUCT_MANUFACTURER := Sony
PRODUCT_BRAND := Sony
PRODUCT_MODEL := Xperia XZ2 Compact

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="H8324-user 10 52.1.A.3.49 052001A003004902006556692 release-keys" \
    BuildFingerprint=Sony/H8324/H8324:10/52.1.A.3.49/052001A003004902006556692:user/release-keys
