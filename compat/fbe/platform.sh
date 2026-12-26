#!/bin/bash
# Restore the PixelOS userspace changes once on a fresh checkout. No device I/O.
set -eu
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
top=$(cd "$here/../../../../.." && pwd)
patch=$here/pixelos-fscrypt-v1.patch

case ${1:-check} in
    check|restore) ;;
    *) echo "Usage: $0 [check|restore]" >&2; exit 2 ;;
esac

if git -C "$top" apply --reverse --check "$patch" 2>/dev/null; then
    echo 'Apollo: fscrypt v1 changes already present in init and vold.'
    exit 0
fi

# Check both repositories together. Never reset unrelated work or apply a
# partial patch if the ROM has changed or only one repository was restored.
if ! git -C "$top" apply --check "$patch"; then
    echo 'Apollo: unexpected platform sources. Review the patch before enabling FBE.' >&2
    exit 1
fi
if [[ ${1:-check} != restore ]]; then
    echo 'Apollo: missing fscrypt v1 support. Run bash device/sony/apollo/compat/fbe/platform.sh restore.' >&2
    exit 1
fi
git -C "$top" apply "$patch"
git -C "$top" apply --reverse --check "$patch"
echo 'Apollo: restored fscrypt v1 support. FBE activation remains a separate build option.'
