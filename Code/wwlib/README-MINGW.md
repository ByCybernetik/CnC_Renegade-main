# Building wwlib with MinGW-w64 (i686)

Static library build for `Code/wwlib` using Meson and `i686-w64-mingw32-g++`.

## Prerequisites

- `meson`, `ninja`
- MinGW cross toolchain: `i686-w64-mingw32-gcc`, `i686-w64-mingw32-g++`
- Win32 headers (included with mingw-w64; provides `ddraw.h`, `windows.h`, etc.)

## Build (cross-compile from Linux)

```bash
cd Code/wwlib
meson setup build-mingw --cross-file cross_mingw32.txt
ninja -C build-mingw
```

Output: `build-mingw/libwwlib.a`

## Native MinGW on Windows

```bash
cd Code\wwlib
meson setup build-mingw -Dcpp_args="-DNDEBUG ..."
ninja -C build-mingw
```

## Differences from MSVC `wwlib.dsp`

| Item | Notes |
|------|--------|
| `Except.cpp` | Not built; `mingw/except_stubs.cpp` provides no-op registration |
| `regexpr.cpp` / `gnu_regex.c` | Excluded (GNU regex sources not in repo) |
| `LCW_Comp` | MSVC asm only; MinGW stub returns `0` |
| Blit asm in `blitblit.h` / `rlerle.h` | MSVC-only; GCC uses C++ template paths |
| SEH in `thread.cpp` | Threads run without `__try`/`__except` filter on GCC |

## Debug build

```bash
meson setup build-mingw-debug --cross-file cross_mingw32.txt -Dbuildtype=debug \
  -Dcpp_args="-D_DEBUG -DWWDEBUG"
ninja -C build-mingw-debug
```

With `WWDEBUG`, link may require `wwmemlog` from `Code/wwdebug` or extended stubs.
