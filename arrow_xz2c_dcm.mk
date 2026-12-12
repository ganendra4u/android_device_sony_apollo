#
# Copyright (C) 2018-2020 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Dolby Atmos (must be set before inheriting the device and Arrow configuration)
TARGET_USE_DOLBY := true

# Inherit from xz2c device
$(call inherit-product, device/sony/xz2c_dcm/device.mk)

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/arrow/config/common.mk)

PRODUCT_NAME := arrow_xz2c_dcm
PRODUCT_DEVICE := xz2c_dcm
PRODUCT_MANUFACTURER := Sony
PRODUCT_BRAND := Sony
PRODUCT_MODEL := Xperia XZ2 Compact(Docomo)

PRODUCT_GMS_CLIENTID_BASE := android-sony

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRODUCT_DEVICE="H8324" \
    PRODUCT_NAME="H8324" \
    PRIVATE_BUILD_DESC="H8324-user 10 52.1.A.3.49 052001A003004902006556692 release-keys"

BUILD_FINGERPRINT := Sony/H8324/H8324:10/52.1.A.3.49/052001A003004902006556692:user/release-keys

-include vendor/private/keys/keys.mk

DEVICE_MAINTAINER := ganx0000
DEVICE_MAINTAINER_LINK := t.me/ganx0000
