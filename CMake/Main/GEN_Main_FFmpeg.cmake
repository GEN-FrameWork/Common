# --------------------------------------------------------------------
# GEN_Main_FFmpeg.cmake
# FFmpeg compiled from vendored sources like ZLib/JPEG (GEN_TPL), no
# prebuilt libs and no external configure/make/MSYS2.
# --------------------------------------------------------------------

if(NOT THIRDPARTYLIBRARIES_FFMPEG_FEATURE)
  return()
endif()

if(NOT GEN_DIRECTORY_ABS)
  get_filename_component(GEN_DIRECTORY_ABS "${GEN_DIRECTORY}" ABSOLUTE BASE_DIR "${CMAKE_SOURCE_DIR}")
endif()

set(GEN_DIRECTORY_THIRDPARTYLIBRARIES_FFMPEG     "${GEN_DIRECTORY_ABS}/ThirdPartyLibraries/ffmpeg")
set(GEN_DIRECTORY_THIRDPARTYLIBRARIES_FFMPEG_SRC "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FFMPEG}/src")

if(NOT EXISTS "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FFMPEG_SRC}/libavformat/avformat.h")
  message(FATAL_ERROR "THIRDPARTYLIBRARIES_FFMPEG_FEATURE is ON but FFmpeg sources were not found at ${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FFMPEG_SRC}")
endif()

if(COMPILE_FOR_WINDOWS OR WIN32)
  set(GEN_FFMPEG_CMAKE_CONFIG "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FFMPEG}/cmake_config/windows")
elseif(COMPILE_FOR_LINUX OR UNIX)
  set(GEN_FFMPEG_CMAKE_CONFIG "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FFMPEG}/cmake_config/linux")
else()
  message(FATAL_ERROR "FFmpeg GEN_TPL build is currently wired for Windows and Linux only.")
endif()

if(NOT EXISTS "${GEN_FFMPEG_CMAKE_CONFIG}/config.h")
  message(FATAL_ERROR "Missing FFmpeg cmake_config at ${GEN_FFMPEG_CMAKE_CONFIG} (config.h).")
endif()

# Public headers live under src/; generated config.h/avconfig.h under cmake_config/<os>.
# config dir must be first so "config.h" resolves to the GEN-managed file.
# generated/ provides libavcodec/*_list.c included by allcodecs.c / bitstream_filters.c.
set(GEN_DIRECTORY_THIRDPARTYLIBRARIES_FFMPEG_INCLUDE "${GEN_FFMPEG_CMAKE_CONFIG}")
list(APPEND GEN_INCLUDES_DIR_LIST "${GEN_FFMPEG_CMAKE_CONFIG}")
list(APPEND GEN_INCLUDES_DIR_LIST "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FFMPEG}/cmake_config/generated")
list(APPEND GEN_INCLUDES_DIR_LIST "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FFMPEG_SRC}")

# No separate binary package / DLLs.
set(GEN_DIRECTORY_THIRDPARTYLIBRARIES_FFMPEG_LIB "")
set(GEN_DIRECTORY_THIRDPARTYLIBRARIES_FFMPEG_BIN "")

message(STATUS "[ GEN FFmpeg: compile from sources (GEN_TPL) config=${GEN_FFMPEG_CMAKE_CONFIG} ]")
