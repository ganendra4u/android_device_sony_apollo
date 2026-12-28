#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
top=$(cd "$here/../../../../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/build"
make -C "$top/kernel/sony/sdm845" O="$work/build" ARCH=arm64 \
    INSTALL_HDR_PATH="$work/export" headers_install

# Use the Sony UAPI for Qualcomm interfaces. Let bionic provide the general
# Linux UAPI, including the architecture-specific asm/ headers for each ABI.
headers=(
    drm/{drm,drm_fourcc,drm_mode,msm_drm,msm_drm_pp,sde_drm}.h
    linux/{ion,ipa_qmi_service_v01,mdss_rotator,msm_ion,msm_ipa,msm_kgsl}.h
    linux/{msm_mdp,msm_mdp_ext,msm_rmnet,msm_rotator,rmnet_data,rmnet_ipa_fd_ioctl}.h
    linux/{v4l2-common,v4l2-controls,videodev2}.h
    media/{msm_media_info,msm_sde_rotator,msm_vidc}.h
    scsi/ufs/{ioctl,ufs}.h
    sound/{asound,compress_offload,compress_params}.h
    video/msm_hdmi_modes.h
)
for header in "${headers[@]}"; do
    install -D -m644 "$work/export/include/$header" "$work/kernel-headers/$header"
done
audio="$work/export/techpack/audio/include"
for header in "$audio"/{linux,sound}/*.h; do
    install -D -m644 "$header" "$work/audio-headers/${header#"$audio/"}"
done
test -f "$work/audio-headers/sound/lsm_params.h"

for dir in kernel-headers audio-headers; do
    if diff -qr "$here/$dir" "$work/$dir" >/dev/null 2>&1; then
        continue
    fi
    rm -rf "$here/$dir"
    mv "$work/$dir" "$here/$dir"
done
