# Apollo: file-based encryption for Linux 4.9

**FBE v1 is enabled by default for `eng`, `userdebug` and `user`.** Leave
`APOLLO_ENABLE_FBE` unset for clean installs and subsequent encrypted OTAs.
Existing plaintext data cannot be migrated by changing the fstab. Android
sets policies on empty directories and may boot into recovery with a wipe
prompt if this fails.

## Platform setup before lunch

Use the matching `aospa-calcite` Apollo and tama-common branches. After a fresh
checkout or `repo sync`, apply the compatibility patch before lunch:

```sh
bash device/sony/apollo/compat/fbe/platform.sh restore
```

Product configuration checks the platform files without changing them. The
helper uses `pixelos-fscrypt-v1.patch`, adapted to Calcite's init defaults
from the following PixelOS Android 17 QPR2 sources:

- `PixelOS-AOSP/android_system_core` at `80305f011094c4cabf2e5a2df699b7089fad5bc2`
- `PixelOS-AOSP/android_system_vold` at `3fca65869f37cde63883fba0b91fd4ec6b089023`

The explicit `restore` command needs writable platform sources. Expect local
changes to `system/core/init/{Android.bp,init.cpp}` and
`system/vold/{Android.bp,FsCrypt.cpp,KeyUtil.cpp}`. Already prepared files
stay untouched. A full or partial resync invalidates the configuration cache.
The helper checks all pending changes together before applying them. If a
hunk conflicts, review the reported source file and update the bundled patch
for that platform revision. Later configuration passes only verify the result.

Optional read-only verification after selecting Apollo:

```sh
bash device/sony/apollo/compat/fbe/platform.sh check
```

## Clean install from plaintext userdata

**Verify an off-device backup and recovery plan before flashing.** Plan for a
full userdata format, which erases internal storage. OrangeFox R12.0 may be
unable to decrypt Android 17 userdata even if the ROM boots. Keep the recovery
ramdisk repack procedure unchanged. Do not let the installer strip
`fileencryption` from the generated fstab.

For a separate plaintext diagnostic build only, set `APOLLO_ENABLE_FBE=false`
before running `compat/prepare.sh` and lunch and use a separate output directory.
Never flash a plaintext build over encrypted userdata.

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
