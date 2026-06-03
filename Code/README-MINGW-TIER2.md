# MinGW ported libraries (Renegade)

Static libraries built with Meson and `wwlib/cross_mingw32.txt`.

**Tier 0–1:** wwlib, wwdebug, WWMath, wwsaveload, wwutil, wwbitpack, wwtranslatedb, wwnet, BinkMovie  
**Tier 2:** ww3d2, wwphys, WWAudio  
**Tier 3:** SControl, wwui, Combat (Combat needs headers from `Commando/` for `datasafe.h`)

## Unified build (all ported libraries + `renegade.exe`)

```bash
cd Code
./meson-setup-mingw.sh build-mingw   # wrappers + cross paths (preferred)
ninja -C build-mingw Commando/lib/renegade.exe
```

`meson-setup-mingw.sh` points Meson at `mingw-g++-static.sh` / `mingw-gcc-static.sh` so the link line never picks `libwinpthread.dll.a`. The executable is linked with `-static-libgcc`, `-static-libstdc++`, `-mcrtdll=msvcrt-os`, `-DPTW32_STATIC_LIB`, and `libwinpthread.a` via `-Wl,--whole-archive` (see `Code/meson.build`).

Verify no MinGW runtime DLLs:

```bash
i686-w64-mingw32-objdump -p build-mingw/Commando/lib/renegade.exe | grep "DLL Name"
```

Expect only Windows system DLLs (`KERNEL32`, `USER32`, `msvcrt`, …), not `libgcc_s_*`, `libstdc++-6`, or `libwinpthread-1`.

## DirectX 8 SDK

Headers and import libraries live in `third_party/dxsdk8/`. D3DX is in `ww3d2/mingw/d3dx8_stubs.cpp` (no **`d3dx8.dll`**). Runtime still needs **`d3d8.dll`** only.

Archives land under `Code/build-mingw/<lib>/lib*.a`. Per-library `meson setup` in subfolders still works.

## Build (single library)

```bash
cd Code/wwlib
meson setup build-mingw --cross-file cross_mingw32.txt
ninja -C build-mingw
```

## Artifacts

| Library       | Archive                         | Notes |
|---------------|----------------------------------|-------|
| wwsaveload    | `wwsaveload/build-mingw/libwwsaveload.a` | |
| wwtranslatedb | `wwtranslatedb/build-mingw/libwwtranslatedb.a` | C++98 loop fixes |
| wwnet         | `wwnet/build-mingw/libwwnet.a` | `mingw/wol_nat_stub.*`, no Commando NAT |
| ww3d2         | `ww3d2/build-mingw/libww3d2.a` | D3DX8 stubs in `ww3d2/mingw/`; `animatedsoundmgr.cpp` / `soundrobj.cpp` still excluded |
| wwphys        | `wwphys/build-mingw/libwwphys.a` | Path header case; `gridcull.h` include guard |
| wwui          | `wwui/build-mingw/libwwui.a` | Port notes: `wwui/README-porting.md` (config dialog, loading bar) |
| WWAudio       | `WWAudio/build-mingw/libwwaudio.a` | FAudio path: `WWAudio/mingw/README-wwaudio.md` |

## External / stubbed SDKs

- **DirectX 8**: system `d3d8.h` + project D3DX8 stubs (`ww3d2/mingw/`)
- **Miles Sound System**: `WWAudio/mingw/mss_stub.h` + `mss_stubs.cpp` (link-only; runtime is silent)
- **WOL NAT**: `wwnet/mingw/wol_nat_stub.*` (no GameSpy stack)

## Dependency order

```
wwsaveload, wwtranslatedb
wwnet  → wwbitpack, wwutil
ww3d2  → tier 1
wwphys → ww3d2
WWAudio → ww3d2 headers (ww3d.h)
```

## Common GCC fixes applied

- `for (int i …)` scope: second loops need `for (int i` or a prior `int i`
- Include guards on header-only implementations (`gridcull.h`)
- `member.field` instead of `member ## .field` in editable macros (`projectormanager.h`)
- Nested types used with `DEFINE_AUTO_POOL` moved to public class scope
- Template dependent names: `this->Vector`, `this->First`, etc.

## Next steps

1. Re-enable `animatedsoundmgr.cpp` / `soundrobj.cpp` in `ww3d2/meson.build` now that WWAudio links.
2. Replace Miles stubs with real `mss32.lib` / headers when available.
3. ~~Top-level `Code/meson.build`~~ — done (`cnc-renegade-libs`, 15 static libs).
4. **Commando** executable — link Combat + remaining Commando sources (not in Meson yet).
