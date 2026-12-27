#!/bin/bash
# Compatibility entry point for existing host-side checks.
set -eu
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
exec python3 "$here/prepare_fbe.py" "${1:-check}"
