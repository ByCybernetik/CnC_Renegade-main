#!/bin/bash
# Configure MinGW cross build with no libgcc/libstdc++/winpthread DLL dependencies.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
BUILD="${1:-build-mingw}"
shift || true
PATHS="${ROOT}/wwlib/cross_mingw32.paths.txt"
cat > "${PATHS}" <<EOF
[binaries]
c = '${ROOT}/wwlib/mingw-gcc-static.sh'
cpp = '${ROOT}/wwlib/mingw-g++-static.sh'
EOF
meson setup "${ROOT}/${BUILD}" \
  --cross-file "${ROOT}/wwlib/cross_mingw32.txt" \
  --cross-file "${PATHS}" \
  "$@"
