# Runtime: soft_oal.dll next to renegade.exe (not built or deployed by Meson).
# Build: headers + import library for OpenAL32.dll only.

_oal_root = meson.current_source_dir() / '..' / '..' / '..' / 'third_party'
_oal_inc = _oal_root / 'openal-soft' / 'include'
_oal_libdir = _oal_root / 'openal-prebuilt' / 'lib'

openal_dep = declare_dependency(
  compile_args : ['-I' + _oal_inc],
  link_args : ['-L' + _oal_libdir, '-l:libOpenAL32.dll.a'],
)
meson.override_dependency('openal-soft', openal_dep)

message('OpenAL: link OpenAL32.dll; soft_oal.dll is supplied with the game install')
