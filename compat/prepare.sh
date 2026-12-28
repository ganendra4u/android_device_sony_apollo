#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Run explicitly after syncing the Sony Barista recipe, before lunch.
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cd "$here/../../../.."

# The omitted directories define alternative implementations of Calcite HALs.
sparse() {
    local dir=$1
    shift
    test -e "$dir/.git" || { echo "Missing project: $dir" >&2; exit 1; }
    git -C "$dir" sparse-checkout init --no-cone
    printf '%s\n' "$@" | git -C "$dir" sparse-checkout set --stdin
}
sparse hardware/qcom-caf/common /compatibility_matrix.xml /libqti-perfd-client/
sparse hardware/google/pixel /power-libperfmgr/
sparse hardware/lineage/interfaces /light/ /livedisplay/ /power-libperfmgr/ /touch/ /usb/ /LICENSES/
sparse device/lineage/sepolicy /libion/ /libperfmgr/ /common/ /qcom/

apply_once() {
    local repo=$1 patch=$here/$2
    if ! git -C "$repo" apply --reverse --check "$patch" 2>/dev/null; then
        git -C "$repo" apply --check "$patch"
        git -C "$repo" apply "$patch"
    fi
    git -C "$repo" apply --reverse --check "$patch"
}
apply_once frameworks/native libui.patch
apply_once system/memory/libmeminfo libmeminfo.patch
apply_once vendor/qcom/opensource/display display.patch
apply_once device/qcom/sepolicy qcom-sepolicy.patch
# Calcite restored FCM 6 without four of its HIDL interface definitions.
apply_once hardware/interfaces fcm6.patch
# Apollo has separate system/vendor/oem block devices for each A/B slot.
apply_once build/make retrofit/build.patch
apply_once system/fs/fs_mgr retrofit/fs_mgr.patch
apply_once system/extras retrofit/lpmake.patch
apply_once system/core retrofit/fastboot.patch
apply_once system/update_engine retrofit/update_engine.patch
if [[ ${APOLLO_ENABLE_FBE-true} == true ]]; then
    bash "$here/fbe/platform.sh" restore
fi
bash "$here/kernel/prepare-headers.sh"
bash device/sony/tama-common/patches/apply.sh check

# Keep Barista's local recipe in sync with this checkout (including after a sync).
recipe=vendor/aospa/products/sony_apollo/beans.xml
if ! cmp -s "$here/beans.xml" "$recipe"; then
    install -D -m644 "$here/beans.xml" "$recipe"
fi
