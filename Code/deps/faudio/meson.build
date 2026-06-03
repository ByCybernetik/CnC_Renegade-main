# FAudio (XAudio2-compatible) for WWAudio Miles shim — builds FAudio.dll for MinGW cross.

cmake_mod = import('cmake')

_fa_root = meson.current_source_dir() / '..' / '..' / '..' / 'third_party' / 'faudio'

_fa_opts = cmake_mod.subproject_options()
_fa_opts.set_install(false)
_fa_opts.set_override_option('buildtype', 'release')
_fa_opts.add_cmake_defines({
  'BUILD_SHARED_LIBS': 'ON',
  'BUILD_SDL3': 'OFF',
  'PLATFORM_WIN32': 'ON',
  'BUILD_UTILS': 'OFF',
  'BUILD_TESTS': 'OFF',
  'FAUDIO_INSTALL': 'OFF',
  'WMA_DECODING': 'OFF',
  'XNASONG': 'OFF',
})

_fa_cmake = cmake_mod.subproject('faudio', options: _fa_opts)

faudio_dep = _fa_cmake.dependency('FAudio-shared')
meson.override_dependency('faudio', faudio_dep)

message('FAudio: shared FAudio.dll (copy next to renegade.exe for Wine/Windows)')
