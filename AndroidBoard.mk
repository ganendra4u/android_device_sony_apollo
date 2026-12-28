# SPDX-License-Identifier: Apache-2.0

# Supply the image to Qualcomm's build tasks. Their generic wrapper builds
# every enabled DTB and cannot pass a space-separated list to Sony's Kbuild.
apollo_obj := $(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ
apollo_boot := $(apollo_obj)/arch/arm64/boot
apollo_dt_names := somc/sdm845-tama-apollo_dcm somc/sdm845-v2-tama-apollo_dcm somc/sdm845-v2.1-tama-apollo_dcm
apollo_overlays := $(addprefix $(apollo_boot)/dts/,$(addsuffix -overlay.dtbo,$(apollo_dt_names)))
TARGET_PREBUILT_KERNEL := $(apollo_boot)/$(BOARD_KERNEL_IMAGE_NAME)

apollo_clang := $(abspath prebuilts/clang/host/linux-x86/clang-r547379/bin)
apollo_make := PATH=$(apollo_clang):$$PATH prebuilts/build-tools/linux-x86/bin/make \
    -C $(TARGET_KERNEL_SOURCE) O=$(abspath $(apollo_obj)) ARCH=arm64 \
    LLVM=1 LLVM_IAS=1 HOSTLDFLAGS=-fuse-ld=lld $(TARGET_KERNEL_ADDITIONAL_FLAGS)

# Qualcomm Make modules put KERNEL_OBJ/usr/include ahead of bionic. Expose
# only the missing vendor headers there; bionic supplies asm/ for each ABI.
apollo_make_headers := linux/ion.h linux/msm_ion.h linux/sockev.h scsi/ufs/ioctl.h scsi/ufs/ufs.h
apollo_sources := $(sort $(shell find $(TARGET_KERNEL_SOURCE) -name .git -prune -o -type f -print))
$(apollo_obj)/usr: $(apollo_obj)/headers_install.stamp
$(apollo_obj)/headers_install.stamp: $(apollo_sources) $(TARGET_DEVICE_DIR)/AndroidBoard.mk
	mkdir -p $(apollo_obj)
	$(apollo_make) $(TARGET_KERNEL_CONFIG)
	$(apollo_make) INSTALL_HDR_PATH=$(abspath $(apollo_obj))/uapi headers_install
	rm -rf $(apollo_obj)/usr/include
	cd $(apollo_obj) && for h in $(apollo_make_headers); do \
	    mkdir -p usr/include/$${h%/*} && cp uapi/include/$$h usr/include/$$h || exit 1; \
	done
	touch $@

$(TARGET_PREBUILT_KERNEL): .KATI_IMPLICIT_OUTPUTS := $(apollo_overlays)
$(TARGET_PREBUILT_KERNEL): $(apollo_obj)/headers_install.stamp
	$(apollo_make) -j$$(prebuilts/build-tools/linux-x86/bin/toybox nproc) \
	    CONFIG_BUILD_ARM64_APPENDED_DTB_IMAGE_NAMES='"$(apollo_dt_names)"' $(BOARD_KERNEL_IMAGE_NAME)

$(PRODUCT_OUT)/kernel: $(TARGET_PREBUILT_KERNEL)
	cp $< $@

$(BOARD_PREBUILT_DTBOIMAGE): $(HOST_OUT_EXECUTABLES)/mkdtimg $(apollo_overlays)
	$< create $@ --page_size=$(BOARD_KERNEL_PAGESIZE) $(apollo_overlays)
