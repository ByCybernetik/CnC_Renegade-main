# third_party/dxsdk8 — D3D8 headers + import libs. D3DX is in ww3d2/mingw/d3dx8_stubs.cpp (no d3dx8.dll).

_dx8 = meson.current_source_dir() / '..' / '..' / '..' / 'third_party' / 'dxsdk8'

dxsdk8_compile_args = [
  '-I' + (_dx8 / 'include'),
  '-I' + (_dx8 / 'include_compat'),
]

dxsdk8_link_args = [
  '-L' + (_dx8 / 'lib'),
  '-l:d3d8.lib',
  '-l:dxguid.lib',
  '-l:dinput8.lib',
]

dxsdk8_dep = declare_dependency(
  compile_args : dxsdk8_compile_args,
  link_args : dxsdk8_link_args,
)
