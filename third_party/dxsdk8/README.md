# DirectX 8 SDK (third_party)

Microsoft DirectX 8 SDK headers and libraries for the Renegade MinGW port.

## Layout

| Path | Purpose |
|------|---------|
| `include/` | Official SDK headers (`d3d8.h`, `d3dx8.h`, …) |
| `include_compat/` | `D3dx8*.h` case aliases for Linux cross-compiles |
| `lib/` | MSVC `.lib` files for **d3d8**, **dxguid**, **dinput8** (import libs) |
| `lib/d3dx8.lib` | MSVC **static** D3DX — used by VC6 only, **not** with MinGW |
| `lib/mingw/libd3dx8.a` | Optional import lib (not used by default MinGW build) |
| `tools/gen-mingw-import-lib.sh` | Regenerate `lib/mingw/libd3dx8.a` if linking to `d3dx8.dll` |

## Meson (`Code/deps/dxsdk8/meson.build`)

- **Compile:** `-I` to `include/` and `include_compat/` (global `dxsdk8_compile_args` in `Code/meson.build`)
- **Link:** `d3d8.lib`, `dxguid.lib`, `dinput8.lib` from `lib/`
- **D3DX:** `Code/ww3d2/mingw/d3dx8_stubs.cpp` (no `d3dx8.dll`, no `lib/mingw/libd3dx8.a`)

## Runtime

- **`d3d8.dll`** — loaded by `DX8Wrapper` via `LoadLibrary` (required)
- **`d3dx8.dll`** — **not** required for the MinGW build (embedded D3DX stubs)

## MinGW vs MSVC `d3dx8.lib`

The 2 MB `lib/d3dx8.lib` from the SDK embeds MSVC C++ objects (`_except_list`, RTTI). **Do not link it with i686-w64-mingw32-g++.** The default MinGW build uses embedded stubs instead. Optionally, `tools/gen-mingw-import-lib.sh` can build `lib/mingw/libd3dx8.a` if you switch the Meson link line back to importing `d3dx8.dll`.

## Fixes applied in-tree

- `include/dxfile.h` — removed stray `0x1A` byte at EOF (broke GCC)
