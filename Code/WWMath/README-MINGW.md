# Building wwmath with MinGW-w64 (i686)

Depends on headers from `wwlib`, `wwdebug`, and `wwsaveload` (include-only for persist IDs).

## Build

```bash
cd Code/WWMath
meson setup build-mingw --cross-file ../wwlib/cross_mingw32.txt
ninja -C build-mingw
```

Output: `build-mingw/libwwmath.a` (35 objects)

## MinGW-specific fixes

- `wwmath.cpp`: second loop uses `for (int a=...)` (C++98 scoping).
- `colmathobbobb.cpp` / `colmathobbtri.cpp`: `#pragma message` guarded for MSVC only.
- SSE/inline asm paths in `vp.cpp` / `quat.cpp` are disabled on GCC (C++ fallbacks).
