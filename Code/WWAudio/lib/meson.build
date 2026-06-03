wwaudio_sources = files(
  '../AudibleSound.cpp',
  '../AudioEvents.cpp',
  '../AudioSaveLoad.cpp',
  '../FilteredSound.cpp',
  '../Listener.cpp',
  '../listenerhandle.cpp',
  '../LogicalListener.cpp',
  '../LogicalSound.cpp',
  '../sound2dhandle.cpp',
  '../Sound3D.cpp',
  '../sound3dhandle.cpp',
  '../SoundBuffer.cpp',
  '../soundhandle.cpp',
  '../SoundPseudo3D.cpp',
  '../SoundScene.cpp',
  '../SoundSceneObj.cpp',
  '../soundstreamhandle.cpp',
  '../Threads.cpp',
  '../Utils.cpp',
  '../WWAudio.cpp',
)

inc = include_directories('..', '../mingw', '../../wwlib', '../../wwlib/mingw', '../../wwdebug', '../../WWMath', '../../wwsaveload', '../../ww3d2')

_cpp = meson.project_name() == 'cnc-renegade' ? renegade_cpp_args : [
  '-DWINVER=0x0400', '-D_WIN32_WINNT=0x0400', '-DWIN32', '-D_WINDOWS',
  '-DWIN32_LEAN_AND_MEAN', '-DNDEBUG', '-fpermissive',
]
_link = meson.project_name() == 'cnc-renegade' ? renegade_link_args : ['-mcrtdll=msvcrt-os', '-static-libgcc', '-static-libstdc++', '-Wl,-Bstatic', '-lwinpthread', '-Wl,-Bdynamic']

wwaudio_deps = []
_backend = get_option('wwaudio_backend')

if _backend == 'faudio'
  faudio_dep = dependency('faudio', required : true)

  wwaudio_sources += files(
    '../mingw/faudio_mss.cpp',
    '../mingw/audio_decode.cpp',
    '../mingw/mp3_decode_mpg123.cpp',
  )
  _cpp += ['-DWWAUDIO_USE_FAUDIO']
  wwaudio_deps += [faudio_dep]

  if get_option('wwaudio_mpg123')
    mpg123_dep = dependency('libmpg123', required : true)
    _cpp += ['-DWWAUDIO_HAVE_MPG123']
    wwaudio_deps += [mpg123_dep]
    message('WWAudio: FAudio + mpg123 (MP3)')
  else
    warning('wwaudio_mpg123=false: MP3 will not decode (WAV/ADPCM still work)')
  endif
  message('WWAudio: FAudio backend (copy FAudio.dll next to renegade.exe)')

elif _backend == 'openal'
  openal_dep = dependency('openal-soft', required : true)

  wwaudio_sources += files(
    '../mingw/openal_mss.cpp',
    '../mingw/audio_decode.cpp',
    '../mingw/mp3_decode_mpg123.cpp',
  )
  _cpp += ['-DWWAUDIO_USE_OPENAL']
  wwaudio_deps += [openal_dep]

  if get_option('wwaudio_mpg123')
    mpg123_dep = dependency('libmpg123', required : true)
    _cpp += ['-DWWAUDIO_HAVE_MPG123']
    wwaudio_deps += [mpg123_dep]
    message('WWAudio: OpenAL + mpg123 (MP3)')
  else
    warning('wwaudio_mpg123=false: MP3 will not decode (WAV/ADPCM still work)')
  endif
  message('WWAudio: OpenAL backend (soft_oal.dll at runtime)')

else
  wwaudio_sources += files('../mingw/mss_stubs.cpp')
  message('WWAudio: silent Miles stubs (no audio output)')
endif

wwaudio_lib = static_library(
  'wwaudio',
  wwaudio_sources,
  include_directories : inc,
  cpp_args : _cpp,
  link_args : _link,
  dependencies : wwaudio_deps,
  install : false,
)
