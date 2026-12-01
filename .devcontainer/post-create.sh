#!/usr/bin/env bash
set -euo pipefail

if [ ! -f /wrsdk/sdkenv.sh ]; then
    echo "VxWorks SDK not found at ~/Downloads/wrsdk on the host." >&2
    exit 1
fi

source_line='if [ -f /wrsdk/sdkenv.sh ]; then source /wrsdk/sdkenv.sh; fi'
if ! grep -Fxq "$source_line" "$HOME/.bashrc"; then
    printf '\n%s\n' "$source_line" >> "$HOME/.bashrc"
fi

set +u
source /wrsdk/sdkenv.sh
set -u
make -C /workspaces/vxworks7-ros2-build info
