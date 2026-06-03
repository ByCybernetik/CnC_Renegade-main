# Standalone MP3 → FAudio test (same decode as game). Only with FAudio + mpg123.

if get_option('wwaudio_backend') != 'faudio' or not get_option('wwaudio_mpg123')
  subdir_done()
endif

faudio_dep = dependency('faudio', required : true)
mpg123_dep = dependency('libmpg123', required : true)

inc = include_directories('..', '../mingw')

_cpp = renegade_cpp_args + ['-DWWAUDIO_HAVE_MPG123']
_link = renegade_link_args

mp3_faudio_player = executable(
  'mp3_faudio_player',
  files(
    'mp3_faudio_player.cpp',
    '../mingw/mp3_decode_mpg123.cpp',
  ),
  include_directories : inc,
  cpp_args : _cpp,
  link_args : _link + ['-lwinmm'],
  dependencies : [faudio_dep, mpg123_dep],
  install : false,
)

_fa_dll = meson.project_build_root() / 'subprojects' / 'faudio' / 'libFAudio_shared-0.dll'
custom_target(
  'copy_faudio_for_mp3_player',
  input : _fa_dll,
  output : 'libFAudio_shared-0.dll',
  command : ['cp', '@INPUT@', '@OUTPUT@'],
  build_by_default : true,
  install : false,
)

message('mp3_faudio_player: run from build-mingw/WWAudio/tools/ (FAudio.dll copied by ninja)')
