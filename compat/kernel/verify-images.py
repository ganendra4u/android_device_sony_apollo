#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Check the installed Apollo kernel and the payloads of the AVB-wrapped DTBO."""

import os
from pathlib import Path
import struct
import sys


def check(condition, message):
    if not condition:
        sys.exit(f"Apollo: {message}")


def main():
    out = Path(os.environ.get("ANDROID_PRODUCT_OUT", "out/target/product/apollo"))
    obj = out / "obj/KERNEL_OBJ"
    boot = obj / "arch/arm64/boot"
    dts = boot / "dts/somc"
    names = [f"sdm845{rev}-tama-apollo_dcm" for rev in ("", "-v2", "-v2.1")]

    config = (obj / ".config").read_text().splitlines()
    check("CONFIG_MACH_SONY_APOLLO_DCM=y" in config, "expected Docomo configuration")
    check("CONFIG_FS_ENCRYPTION=y" in config, "kernel lacks fscrypt support")
    kernel = (boot / "Image.gz").read_bytes()
    kernel += b"".join((dts / f"{name}.dtb").read_bytes() for name in names)
    check((out / "kernel").read_bytes() == kernel, "unexpected kernel or appended DTBs")

    raw = (out / "prebuilt_dtbo.img").read_bytes()
    image = (out / "dtbo.img").read_bytes()
    check(len(image) == 8388608, "unexpected DTBO partition size")
    check(image.startswith(raw), "installed DTBO payload differs from mkdtimg output")
    check(image[-64:-60] == b"AVBf", "missing AVB footer")
    check(len(raw) >= 32, "truncated DTBO header")
    magic, size, header, stride, count, offset, page, version = struct.unpack_from(">8I", raw)
    check((magic, size, header, stride, count, page, version) ==
          (0xD7B7AB1E, len(raw), 32, 32, len(names), 4096, 0), "unexpected DTBO header")
    check(header <= offset <= size - count * stride, "invalid DTBO entry table")
    for index, name in enumerate(names):
        length, start = struct.unpack_from(">2I", raw, offset + index * stride)
        expected = (dts / f"{name}-overlay.dtbo").read_bytes()
        check(length == len(expected) and raw[start:start + length] == expected,
              f"overlay {index} does not match {name}")
    print("Apollo: installed kernel, three Docomo DTBs and matching overlays verified.")


if __name__ == "__main__":
    main()
