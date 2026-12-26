# Apollo: file-based encryption for Linux 4.9

**FBE v1 is enabled by default for `eng`, `userdebug` and `user`.** Leave
`APOLLO_ENABLE_FBE` unset for clean installs and subsequent encrypted OTAs.
Existing plaintext data cannot be migrated by changing the fstab. Android
sets policies on empty directories and may boot into recovery with a wipe
prompt if this fails.

## Restore the sources

The backup in `pixelos-fscrypt-v1.patch` is relative to the Android checkout
root. It contains only changes to these PixelOS Android 17 QPR2 revisions:

- `PixelOS-AOSP/android_system_core` at `80305f011094c4cabf2e5a2df699b7089fad5bc2`
- `PixelOS-AOSP/android_system_vold` at `3fca65869f37cde63883fba0b91fd4ec6b089023`

Use the matching `lineage-24.2` device and tama-common branches. On a fresh
checkout, restore once from the Android root. Repeating this is safe. If either
project has diverged, inspect the differences before proceeding.

```sh
bash device/sony/apollo/compat/fbe/platform.sh restore
bash device/sony/apollo/compat/fbe/platform.sh check
```

## Clean install from plaintext userdata

**Verify an off-device backup and recovery plan before flashing.** Plan for a
full userdata format, which erases internal storage. OrangeFox R12.0 may be
unable to decrypt Android 17 userdata even if the ROM boots. Keep the recovery
ramdisk repack procedure unchanged. Do not let the installer strip
`fileencryption` from the generated fstab.

```sh
unset APOLLO_ENABLE_FBE
bash device/sony/tama-common/patches/apply.sh apply
```

The pre-build check is read-only. For a separate plaintext diagnostic build
only, set `APOLLO_ENABLE_FBE=false` before lunch and use a separate output
directory. Never flash a plaintext build over encrypted userdata.

The Soong flag enables a session keyring inherited from init. Vold uses it only
for raw v1 keys when the filesystem returns `ENOTTY` for the modern key ioctls.
The legacy eviction path drops reclaimable inodes; files still in use may stay
accessible until closed. The generated vendor, first-stage and recovery fstabs
request `aes-256-xts:aes-256-cts:v1` for both ext4 and F2FS. The observed phone
uses ext4. F2FS also needs the encryption feature at filesystem creation time.
The temporary `/metadata` mount cannot store persistent encryption keys. This
configuration only enables file-based encryption, without metadata encryption.

Before flashing, check both copies of `fstab.qcom` in the product output for
the intended `fileencryption` setting. After boot, check `adb shell getenforce`,
`adb shell getprop ro.crypto.type` and `adb shell dumpsys media.camera`.
For FBE, expect `file` and confirm directory policies in the vold/init log, then
test unlocking after a cold reboot. `ro.crypto.state` alone is inconclusive.
