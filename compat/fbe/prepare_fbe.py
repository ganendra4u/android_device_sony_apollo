#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Prepare Apollo's init/vold support during early product configuration."""

import argparse
import fcntl
from pathlib import Path
import subprocess
import sys


PATCH = Path(__file__).resolve().with_name("pixelos-fscrypt-v1.patch")
TOP = PATCH.parents[5]
FILES = (
    "system/core/init/Android.bp",
    "system/core/init/init.cpp",
    "system/vold/Android.bp",
    "system/vold/FsCrypt.cpp",
    "system/vold/KeyUtil.cpp",
)


def apply(*args, probe=False):
    return subprocess.run(
        ["git", "apply", *args, PATCH], cwd=TOP, check=not probe, text=True,
        stdout=subprocess.PIPE, stderr=subprocess.DEVNULL if probe else None,
    )


def prepare(mode):
    # A filtered git apply can succeed with zero matching paths. Check the
    # complete file list before trusting any individual reverse check.
    paths = [line.split("\t", 2)[2] for line in apply("--numstat").stdout.splitlines()]
    if sorted(paths) != sorted(FILES):
        sys.exit("Apollo: unexpected file list in the fscrypt v1 patch.")
    if apply("--reverse", "--check", probe=True).returncode == 0:
        print("Apollo: fscrypt v1 support is present in init and vold.")
        return

    # A sync can replace either project, or just a subset of its files.
    # Only modify files for which every forward hunk still applies.
    pending = []
    for path in FILES:
        include = "--include=" + path
        if apply("--reverse", "--check", include, probe=True).returncode != 0:
            pending.append(include)
    if not pending:
        sys.exit("Apollo: inconsistent fscrypt v1 sources.")
    apply("--check", *pending)
    if mode == "check":
        sys.exit("Apollo: fscrypt v1 support is missing. Re-select the Apollo product.")
    if mode == "preflight":
        print("Apollo: compatible sources; Apollo product configuration will prepare FBE v1.")
        return

    apply(*pending)
    apply("--reverse", "--check")
    print(f"Apollo: restored fscrypt v1 support in {len(pending)} file(s).", file=sys.stderr)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("preflight", "restore", "check"))
    mode = parser.parse_args().mode
    try:
        # Different OUT_DIRs share this checkout. Lock an existing input so
        # readers never see a restore in progress and no lock file is needed.
        with PATCH.open("rb") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX if mode == "restore" else fcntl.LOCK_SH)
            prepare(mode)
    except (OSError, subprocess.CalledProcessError) as error:
        sys.exit(f"Apollo: cannot prepare fscrypt v1. Check init and vold for conflicts: {error}")
