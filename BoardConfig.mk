#
# Copyright (C) 2018-2020 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from tama-common
-include device/sony/tama-common/BoardConfigCommon.mk

DEVICE_PATH := device/sony/apollo

# Display
TARGET_SCREEN_DENSITY := 480

# Kernel
TARGET_KERNEL_CONFIG := tama_apollo_dcm_defconfig

# HIDL
DEVICE_MANIFEST_FILE += $(DEVICE_PATH)/manifest.xml

# Partitions
BOARD_USERDATAIMAGE_PARTITION_SIZE := 51448807424

# Existing plaintext /data cannot be converted in place. Enable only for a
# planned clean install and keep the same setting for all subsequent OTAs.
APOLLO_ENABLE_FBE ?= false
ifeq ($(APOLLO_ENABLE_FBE),true)
    # Don't package an encrypted fstab with unmodified Android 17 userspace.
    $(foreach f,system/core/init/Android.bp system/core/init/init.cpp system/vold/Android.bp system/vold/KeyUtil.cpp,\
        $(if $(findstring FSCRYPT_LEGACY_SESSION_KEYRING,$(file <$(f))),,\
            $(error Missing fscrypt v1 support in $(f). See device/sony/apollo/compat/fbe/README.md)))
    ifeq ($(findstring entry != nullptr && entry->fs_mgr_flags.wrapped_key,$(file <system/vold/FsCrypt.cpp)),)
        $(error Missing /metadata null check. See device/sony/apollo/compat/fbe/README.md)
    endif
    $(call soong_config_set_bool,fscrypt,legacy_session_keyring,true)
    TARGET_RECOVERY_FSTAB :=
    TARGET_RECOVERY_FSTAB_GENRULE := gen_tama_fstab_fbe_v1
else ifneq ($(APOLLO_ENABLE_FBE),false)
    $(error APOLLO_ENABLE_FBE must be true or false)
endif

# Properties
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/system.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# WiFi: replace tama-common's legacy dual-interface flag with explicit combinations.
WIFI_HIDL_FEATURE_DUAL_INTERFACE :=
WIFI_HAL_INTERFACE_COMBINATIONS := {{{STA}, 1}, {{AP}, 1}}, {{{STA}, 1}, {{P2P, NAN}, 1}}, {{{AP}, 2}}, {{{STA}, 2}}

# Inherit from the proprietary version
-include vendor/sony/apollo/BoardConfigVendor.mk
