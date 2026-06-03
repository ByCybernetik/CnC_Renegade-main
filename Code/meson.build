# Unified MinGW build for ported Westwood static libraries.
#
#   cd Code
#   ./meson-setup-mingw.sh build-mingw
#   (or: PATH="$PWD/wwlib:$PATH" meson setup build-mingw --cross-file wwlib/cross_mingw32.txt)
#   ninja -C build-mingw
#
# Single library (unchanged):
#   cd Code/wwlib && meson setup build-mingw --cross-file cross_mingw32.txt

project('cnc-renegade', ['c', 'cpp'],
  version : '1.0',
  meson_version : '>= 0.56',
  default_options : [
    'cpp_std=gnu++98',
    'buildtype=release',
    'warning_level=1',
  ],
)

renegade_cpp_args = [
  '-std=gnu++98',
  '-DWINVER=0x0400',
  '-D_WIN32_WINNT=0x0400',
  '-DWIN32',
  '-D_WINDOWS',
  '-DWIN32_LEAN_AND_MEAN',
  '-DNDEBUG',
  '-fpermissive',
  '-D_int64=long long',
  '-DPTW32_STATIC_LIB',
]

# No libgcc_s_*.dll / libstdc++-6.dll — only system DLLs (see mingw-win98-build skill).
renegade_link_args = [
  '-mcrtdll=msvcrt-os',
  '-static-libgcc',
  '-static-libstdc++',
]
renegade_exe_link_tail = [
  '-Wl,--whole-archive',
  '-l:libwinpthread.a',
  '-Wl,--no-whole-archive',
]

renegade_wwlib_cpp_args = renegade_cpp_args + [
  '-DREGEX_MALLOC',
  '-DSTDC_HEADERS',
]

subdir('deps/dxsdk8')
add_global_arguments(dxsdk8_compile_args, language : 'cpp')

_ww_backend = get_option('wwaudio_backend')
if _ww_backend == 'faudio'
  subdir('deps/faudio')
  if get_option('wwaudio_mpg123')
    subdir('deps/mpg123')
  endif
elif _ww_backend == 'openal'
  subdir('deps/openal-dll')
  if get_option('wwaudio_mpg123')
    subdir('deps/mpg123')
  endif
endif

subdir('wwlib/lib')
subdir('wwdebug/lib')
subdir('wwsaveload/lib')
subdir('WWMath/lib')
subdir('wwutil/lib')
subdir('wwbitpack/lib')
subdir('wwtranslatedb/lib')
subdir('wwnet/lib')
subdir('ww3d2/lib')
subdir('WWAudio/lib')
subdir('WWAudio/tools')
subdir('wwphys/lib')
subdir('BinkMovie/lib')
subdir('SControl/lib')
subdir('wwui/lib')
subdir('Combat/lib')
subdir('Scripts/lib')
subdir('Commando/lib')

summary('executable', renegade_exe.full_path(), section : 'Targets')
summary('wwlib', wwlib_lib.full_path(), section : 'Static libraries')
summary('wwdebug', wwdebug_lib.full_path(), section : 'Static libraries')
summary('wwsaveload', wwsaveload_lib.full_path(), section : 'Static libraries')
summary('wwmath', wwmath_lib.full_path(), section : 'Static libraries')
summary('wwutil', wwutil_lib.full_path(), section : 'Static libraries')
summary('wwbitpack', wwbitpack_lib.full_path(), section : 'Static libraries')
summary('wwtranslatedb', wwtranslatedb_lib.full_path(), section : 'Static libraries')
summary('wwnet', wwnet_lib.full_path(), section : 'Static libraries')
summary('ww3d2', ww3d2_lib.full_path(), section : 'Static libraries')
summary('wwaudio', wwaudio_lib.full_path(), section : 'Static libraries')
if get_option('wwaudio_backend') == 'faudio' and get_option('wwaudio_mpg123')
  summary('mp3_faudio_player', mp3_faudio_player.full_path(), section : 'Targets')
endif
summary('wwphys', wwphys_lib.full_path(), section : 'Static libraries')
summary('binkmovie', binkmovie_lib.full_path(), section : 'Static libraries')
summary('scontrol', scontrol_lib.full_path(), section : 'Static libraries')
summary('wwui', wwui_lib.full_path(), section : 'Static libraries')
summary('combat', combat_lib.full_path(), section : 'Static libraries')
summary('scripts_dll', scripts_dll.full_path(), section : 'Targets')
