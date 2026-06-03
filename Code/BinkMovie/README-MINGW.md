# Building BinkMovie with MinGW-w64 (i686)

Partial port until **ww3d2** and the Bink SDK are available.

## Build

```bash
cd Code/BinkMovie
meson setup build-mingw --cross-file ../wwlib/cross_mingw32.txt
ninja -C build-mingw
```

Output: `build-mingw/libbinkmovie.a`

## What is included

- `subtitle.cpp`, `subtitleparser.cpp` (subtitle file parsing)
- `mingw/binkmovie_stubs.cpp` — no-op `BINKMovie::*` API

## Excluded (need ww3d2 + Bink)

- `BINKMovie.cpp` — DirectX8 textures, `Render2DClass`, Bink playback
- `subtitlemanager.cpp` — rendering via `ww3d.h`

Replace stubs with real sources when `ww3d2` is ported.

## MinGW-specific fixes

- `subtitleparser.h` / `subtitlemanager.h`: `#include "vector.h"` instead of backslash paths.
