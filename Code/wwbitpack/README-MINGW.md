# Building wwbitpack with MinGW-w64 (i686)

Depends on `wwlib`, `wwdebug`, `WWMath`, and `wwutil` headers.

Build `wwutil` before `wwbitpack`.

## Build

```bash
cd Code/wwbitpack
meson setup build-mingw --cross-file ../wwlib/cross_mingw32.txt
ninja -C build-mingw
```

Output: `build-mingw/libwwbitpack.a`

## MinGW-specific fixes

- Includes use `BitPacker.h` (correct case).
- `BitPacker.cpp`: `(unsigned char)` casts, `unsigned int` loop index, `shift` loop scope.
- `bitstream.cpp`: wide strings read via `USHORT` then cast to `WCHAR`.
