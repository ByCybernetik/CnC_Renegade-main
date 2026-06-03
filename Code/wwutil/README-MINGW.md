# Building wwutil with MinGW-w64 (i686)

Depends on `wwlib`, `wwdebug`, and `WWMath`.

## Build

```bash
cd Code/wwutil
meson setup build-mingw --cross-file ../wwlib/cross_mingw32.txt
ninja -C build-mingw
```

Output: `build-mingw/libwwutil.a`

## MinGW-specific fixes

- `miscutil.cpp`: `time_t` for `ctime()` (not `long`).
- `stackdump.cpp`: `crtdbg.h` only on MSVC; uses `IMAGEHLP.DLL` at runtime when present.
