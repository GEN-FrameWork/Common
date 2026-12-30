# --------------------------------------------------------------------
# GEN_Main_STM32_HAL.cmake
# Main: STM32 third-party sources
#
# Included by GEN_Main_CreateProject.cmake. The STM32Cube HAL, the CMSIS
# system file, the USB device library and FatFs stay out of the GEN
# executable sources and are compiled in one build step.
# --------------------------------------------------------------------

set(GEN_STM32_HAL_DIR "${CMAKE_BINARY_DIR}/stm32-hal")
set(GEN_STM32_THIRDPARTY_SOURCES "")
set(_GEN_STM32_APP_SOURCES "")

foreach(_GEN_STM32_SOURCE IN LISTS GEN_SOURCES_MODULES_LIST)
  if(_GEN_STM32_SOURCE MATCHES "[/\\\\]ThirdPartyLibraries[/\\\\]STM32[/\\\\]STM32Cube" OR
     _GEN_STM32_SOURCE MATCHES "[/\\\\]ThirdPartyLibraries[/\\\\]FatFs[/\\\\]")
    list(APPEND GEN_STM32_THIRDPARTY_SOURCES "${_GEN_STM32_SOURCE}")
  else()
    list(APPEND _GEN_STM32_APP_SOURCES "${_GEN_STM32_SOURCE}")
  endif()
endforeach()

if(GEN_STM32_HAL_ONLY)
  set(_GEN_STM32_HAL_ONLY_SOURCES ${GEN_STM32_THIRDPARTY_SOURCES})
  foreach(_GEN_STM32_SOURCE IN LISTS _GEN_STM32_APP_SOURCES)
    if(_GEN_STM32_SOURCE MATCHES "[/\\\\]stm32-hal-only[/\\\\]")
      list(APPEND _GEN_STM32_HAL_ONLY_SOURCES "${_GEN_STM32_SOURCE}")
    endif()
  endforeach()
  set(GEN_SOURCES_MODULES_LIST ${_GEN_STM32_HAL_ONLY_SOURCES})
  set(GEN_STM32_THIRDPARTY_SOURCES "")
else()
  set(GEN_SOURCES_MODULES_LIST ${_GEN_STM32_APP_SOURCES})
endif()

unset(_GEN_STM32_APP_SOURCES)
unset(_GEN_STM32_SOURCE)
