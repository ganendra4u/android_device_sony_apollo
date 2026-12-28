# Retrofit dynamic partitions

Each Apollo slot has a separate set of `system`, `vendor` and `oem` block
devices. The logical partition metadata lives on `system_a` or `system_b`.
For Docomo, the three devices in **one** slot total 5,507,121,152 bytes.
The `qti_dynamic_partitions` group may use 5,502,926,848 bytes of that slot.

`compat/prepare.sh` applies these patches to a dedicated Calcite checkout.
They adapt parts of the Android Open Source Project's previous implementation
from the parents of the following upstream removals:

| Project | Commits | Restored behavior |
| --- | --- | --- |
| `build/make` | `ef1e7c0e4a`, `307dbb62c5` | Pass the retrofit flag through product configuration, check the actual per-slot sizes and build slot-independent empty metadata. |
| `system/fs/fs_mgr` | `bec3ccc6`, `faeda745`, `a5e99cd8` | Select the correct physical slot, interpret slot suffix flags and translate the backing devices for updates. |
| `system/extras` | `7e8973118` | Support `lpmake --auto-slot-suffixing`. |
| `system/core` | `3934dc9f3f` | Resolve logical partitions against their slot in fastbootd. |
| `system/update_engine` | `12ffe801`, `565b42c9` | Use per-slot capacity and write the new table on the inactive slot. |

The normal `m otapackage` target produces a full A/B update for devices
already using this layout. The old `otardppackage` conversion path and
Virtual A/B are outside this port. Verify backup and recovery options before
installing. Test both slot directions on hardware before relying on OTA updates.

To check metadata and slot handling on a Linux build host after lunch:

```sh
m out/host/linux-x86/nativetest64/liblp_test/liblp_test out/target/product/apollo/super_empty.img
out/host/linux-x86/nativetest64/liblp_test/liblp_test --gtest_filter='*AutoSlotSuffixing*:*UpdateRetrofit*'
PYTHONPATH=external/avb:build/make/tools/releasetools python3 -B -m unittest test_check_partition_sizes
```
