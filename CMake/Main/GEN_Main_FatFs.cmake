# --------------------------------------------------------------------
# GEN_Main_FatFs.cmake
# Main: FatFs third-party library
#
# FatFs is platform-independent. Any GEN target can enable
# THIRDPARTYLIBRARIES_FATFS_FEATURE and must then provide its own
# diskio glue. STM32 enables the feature automatically.
# --------------------------------------------------------------------

set(GEN_DIRECTORY_THIRDPARTYLIBRARIES_FATFS
    "${GEN_DIRECTORY}/ThirdPartyLibraries/FatFs")

if(THIRDPARTYLIBRARIES_FATFS_FEATURE)

  foreach(_GEN_FATFS_REQUIRED
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FATFS}/ff.h"
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FATFS}/ff.c"
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FATFS}/ffconf.h"
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FATFS}/diskio.h"
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FATFS}/ffunicode.c"
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FATFS}/ffsystem.c"
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FATFS}/get_fattime.c")
    if(NOT EXISTS "${_GEN_FATFS_REQUIRED}")
      message(FATAL_ERROR "[ GEN FatFs ] Missing library file: ${_GEN_FATFS_REQUIRED}")
    endif()
  endforeach()

  list(APPEND GEN_INCLUDES_DIR_LIST ${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FATFS})

  message(STATUS "[ GEN FatFs: ${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FATFS} ]")

  unset(_GEN_FATFS_REQUIRED)

endif()
