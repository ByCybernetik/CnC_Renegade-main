# Static libmpg123 built with the game (MP3 decode for WWAudio).
# Sources: third_party/mpg123

cmake_mod = import('cmake')

_mpg_opts = cmake_mod.subproject_options()
_mpg_opts.set_install(false)
_mpg_opts.set_override_option('buildtype', 'release')
# MinGW: off_t is 8 bytes; cmake cross-check can wrongly report 4.
_mpg_opts.add_cmake_defines({
  'BUILD_SHARED_LIBS': 'OFF',
  'BUILD_LIBOUT123': 'OFF',
  'LFS_LARGEFILE_64': 'OFF',
  'LFS_SENSITIVE': 'OFF',
  'MPG123_SIZEOF_OFF_T': '8',
})

_mpg_cmake = cmake_mod.subproject('mpg123', options: _mpg_opts)

mpg123_dep = _mpg_cmake.dependency('libmpg123')
meson.override_dependency('libmpg123', mpg123_dep)

message('mpg123: static libmpg123 (bundled)')
