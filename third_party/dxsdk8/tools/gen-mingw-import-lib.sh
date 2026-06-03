#!/bin/bash
# Build lib/mingw/libd3dx8.a — MinGW import library for d3dx8.dll (not MSVC d3dx8.lib).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${ROOT}/lib/mingw/libd3dx8.a"
SRC_LIB="${ROOT}/lib/mingw/.libd3dx8.import-src.a"
DEF_FILE="${ROOT}/lib/mingw/.d3dx8.def"
DLL_NAME="d3dx8.dll"
MINGW_NM="${MINGW_NM:-i686-w64-mingw32-nm}"
MINGW_DLLTOOL="${MINGW_DLLTOOL:-i686-w64-mingw32-dlltool}"

mkdir -p "$(dirname "${DEST}")"

write_def_from_lib() {
  local lib="$1"
  {
    echo "LIBRARY ${DLL_NAME}"
    echo "EXPORTS"
    "${MINGW_NM}" "${lib}" 2>/dev/null | awk '/ T _D3DX/ || / T _D3D/ {
      sym = $3
      sub(/^_/, "", sym)
      print sym
    }' | sort -u
  } > "${DEF_FILE}"
}

if [[ -n "${D3DX8_DLL:-}" && -f "${D3DX8_DLL}" ]]; then
  TMP="$(mktemp -d)"
  trap 'rm -rf "${TMP}"' EXIT
  gendef - "${D3DX8_DLL}" > "${TMP}/d3dx8.def"
  sed -i "s/^LIBRARY .*/LIBRARY ${DLL_NAME}/" "${TMP}/d3dx8.def"
  "${MINGW_DLLTOOL}" -d "${TMP}/d3dx8.def" -l "${DEST}" -D "${DLL_NAME}"
  echo "Created ${DEST} from ${D3DX8_DLL}"
  exit 0
fi

SYS_LIB="/usr/i686-w64-mingw32/lib/libd3dx8d.a"
if [[ ! -f "${SYS_LIB}" && ! -f "${SRC_LIB}" ]]; then
  echo "error: install mingw-w64 libd3dx8d.a or set D3DX8_DLL to d3dx8.dll" >&2
  exit 1
fi

if [[ -f "${SYS_LIB}" ]]; then
  cp -f "${SYS_LIB}" "${SRC_LIB}"
fi

write_def_from_lib "${SRC_LIB}"
"${MINGW_DLLTOOL}" -d "${DEF_FILE}" -l "${DEST}" -D "${DLL_NAME}"
echo "Created ${DEST} (imports ${DLL_NAME})"
