# Building wwdebug with MinGW-w64 (i686)

Use Meson with the same cross file used for `wwlib`.

## Build

```bash
cd Code/wwdebug
meson setup build-mingw --cross-file ../wwlib/cross_mingw32.txt
ninja -C build-mingw
```

Output artifact: `build-mingw/libwwdebug.a`

## Notes

- `WWDEBUG_BREAK` now uses `__builtin_trap()` on GCC/MinGW.
- `WWProfile_Get_Ticks` uses `__rdtsc()` on GCC/MinGW.
- This build targets Win32 (`i686`) and links against `msvcrt` (`-mcrtdll=msvcrt-os`).
