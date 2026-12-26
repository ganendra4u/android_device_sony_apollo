# Apollo: optional file-based encryption for Linux 4.9

**Keep `APOLLO_ENABLE_FBE` unset for the initial camera and SELinux test on
plaintext userdata.** The default is `false` for every build variant. Switching
the flag does not migrate existing data. Android sets policies on empty
directories and may boot into recovery with a wipe prompt if this fails.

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

## Select a build configuration

Only opt in for a planned clean installation **after** verifying an off-device
backup and a recovery plan. Allow for a full userdata format, including internal
storage. OrangeFox R12.0 may be unable to decrypt Android 17 userdata even if
the ROM boots. Keep the recovery ramdisk repack procedure unchanged. Do not let
the installer strip `fileencryption` from the generated fstab.

```sh
export APOLLO_ENABLE_FBE=true
bash device/sony/tama-common/patches/apply.sh apply
```

Set this before lunch and keep it in the build environment for every subsequent
update of an encrypted device. Use separate output directories for testing the
two configurations. Never flash the plaintext configuration over encrypted data.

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
