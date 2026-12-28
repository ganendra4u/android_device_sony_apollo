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
TARGET_KERNEL_APPEND_DTB := true
APOLLO_KERNEL_COMPAT := $(DEVICE_PATH)/compat/kernel
ifneq ($(words $(wildcard \
    $(APOLLO_KERNEL_COMPAT)/kernel-headers/linux/rmnet_data.h \
    $(APOLLO_KERNEL_COMPAT)/kernel-headers/scsi/ufs/ioctl.h \
    $(APOLLO_KERNEL_COMPAT)/kernel-headers/scsi/ufs/ufs.h \
    $(APOLLO_KERNEL_COMPAT)/audio-headers/sound/lsm_params.h)),4)
    $(error Apollo kernel headers are missing. Run bash $(APOLLO_KERNEL_COMPAT)/prepare-headers.sh before lunch)
endif

# HIDL
DEVICE_MANIFEST_FILE += $(DEVICE_PATH)/manifest.xml

# Partitions
BOARD_USERDATAIMAGE_PARTITION_SIZE := 51448807424

# Clean installs and subsequent OTAs use FBE. Existing plaintext /data
# cannot be converted in place by switching the fstab policy.
APOLLO_ENABLE_FBE ?= true
ifeq ($(APOLLO_ENABLE_FBE),true)
    # The build sandbox mounts sources read-only. Setup applies the patch
    # before lunch and this check keeps a repo sync from silently dropping it.
    _apollo_fbe_dir := $(DEVICE_PATH)/compat/fbe
    $(KATI_shell_no_rerun python3 $(_apollo_fbe_dir)/prepare_fbe.py check >/dev/null)
    ifneq ($(.SHELLSTATUS),0)
        $(error Apollo FBE v1 userspace is not ready. See $(_apollo_fbe_dir)/README.md)
    endif
    # Invalidate cached product configuration after a full or partial sync.
    $(KATI_extra_file_deps $(_apollo_fbe_dir)/prepare_fbe.py $(_apollo_fbe_dir)/pixelos-fscrypt-v1.patch \
        system/core/init/Android.bp system/core/init/init.cpp \
        system/vold/Android.bp system/vold/FsCrypt.cpp system/vold/KeyUtil.cpp)
    _apollo_fbe_dir :=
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
