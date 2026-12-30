# --------------------------------------------------------------------
# GEN_Main_STM32_MCU.cmake
# Main: STM32 MCU selection, CPU flags and Cube BSP paths
#
# Included only from GEN_Main_Compiler_STM32.cmake, which itself runs
# only when COMPILE_FOR_STM32 is true. Other GEN targets never load this.
# --------------------------------------------------------------------

option(STM32WB55_FEATURE                                      "MCU STM32WB55"                                           OFF)
option(STM32WB5M_FEATURE                                      "MCU STM32WB5M"                                           OFF)
option(STM32F407_FEATURE                                      "MCU STM32F407"                                           OFF)
option(STM32F411_FEATURE                                      "MCU STM32F411"                                           OFF)
option(STM32F446_FEATURE                                      "MCU STM32F446"                                           OFF)
option(STM32F072_FEATURE                                      "MCU STM32F072"                                           ON )
option(STM32F303_FEATURE                                      "MCU STM32F303"                                           OFF)
option(STM32_BOARD_NUCLEO_WB55_FEATURE                        "Board NUCLEO-WB55"                                        OFF)
option(STM32_BOARD_F072B_DISCO_FEATURE                        "Board STM32F072B-DISCO"                                   ON )

include("${GEN_DIRECTORY}/Common/CMake/Main/STM32/GEN_Main_STM32_Series.cmake")

set(_GEN_STM32_MCU_COUNT 0)
foreach(_GEN_STM32_MCU_OPT
    STM32WB55_FEATURE
    STM32WB5M_FEATURE
    STM32F407_FEATURE
    STM32F411_FEATURE
    STM32F446_FEATURE
    STM32F072_FEATURE
    STM32F303_FEATURE)
  if(${_GEN_STM32_MCU_OPT})
    math(EXPR _GEN_STM32_MCU_COUNT "${_GEN_STM32_MCU_COUNT} + 1")
  endif()
endforeach()

if(_GEN_STM32_MCU_COUNT EQUAL 0 AND NOT GEN_STM32_HAL_ONLY)
  if(GEN_PROJECT_MCU_OPTIONS_DECLARED)
    message(FATAL_ERROR "[ GEN STM32 ] The project CMakeLists did not select an STM32 micro.")
  endif()
  set(STM32F072_FEATURE ON CACHE BOOL "MCU STM32F072" FORCE)
  set(STM32_BOARD_F072B_DISCO_FEATURE ON CACHE BOOL "Board STM32F072B-DISCO" FORCE)
  set(_GEN_STM32_MCU_COUNT 1)
  message(STATUS "[ GEN STM32 ] No MCU FEATURE selected; defaulting to STM32F072_FEATURE")
endif()

if(_GEN_STM32_MCU_COUNT GREATER 1)
  message(FATAL_ERROR "[ GEN STM32 ] Select exactly one MCU FEATURE (STM32WB55_FEATURE, STM32F072_FEATURE, ...).")
endif()

if(GEN_STM32_HAL_ONLY AND (STM32F072_FEATURE OR STM32WB55_FEATURE))
  message(FATAL_ERROR "[ GEN STM32 ] A series HAL FEATURE cannot be combined with STM32F072_FEATURE or STM32WB55_FEATURE.")
endif()

set(GEN_DIRECTORY_SOURCES_PLATFORMS_MICROCONTROLLERS_STM32
    "${GEN_DIRECTORY}/GEN/Platforms/Microcontrollers/STM32")

if(GEN_STM32_HAL_ONLY)
  # Series package paths, startup, linker and HAL conf were set by GEN_Main_STM32_Series.cmake.
elseif(STM32WB55_FEATURE)
  if(NOT STM32_BOARD_NUCLEO_WB55_FEATURE)
    message(FATAL_ERROR "[ GEN STM32 ] STM32WB55 currently requires STM32_BOARD_NUCLEO_WB55_FEATURE.")
  endif()

  set(GEN_STM32_MCU_DEFINE "STM32WB55xx")
  set(GEN_STM32_CPU_FLAGS "-mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=hard")
  set(GEN_STM32_BOARD_NAME "NUCLEO-WB55")

  set(GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE
      "${GEN_DIRECTORY}/ThirdPartyLibraries/STM32/STM32CubeWB")
  set(GEN_DIRECTORY_STM32CUBE_HAL
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE}/Drivers/STM32WBxx_HAL_Driver")
  set(GEN_DIRECTORY_STM32CUBE_CMSIS
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE}/Drivers/CMSIS")
  set(GEN_DIRECTORY_STM32CUBE_DEVICE
      "${GEN_DIRECTORY_STM32CUBE_CMSIS}/Device/ST/STM32WBxx")
  set(GEN_DIRECTORY_STM32_BSP
      "${GEN_DIRECTORY_SOURCES_PLATFORMS_MICROCONTROLLERS_STM32}/BSP/NUCLEO_WB55")
  set(GEN_DIRECTORY_STM32_BSP_USB
      "${GEN_DIRECTORY_STM32_BSP}/USB")
  set(GEN_DIRECTORY_STM32CUBE_USBDEV
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE}/Middlewares/ST/STM32_USB_Device_Library")

  set(GEN_STM32_STARTUP_FILE
      "${GEN_DIRECTORY_STM32_BSP}/startup_stm32wb55xx_cm4.s")
  set(GEN_STM32_SYSTEM_FILE
      "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Source/Templates/system_stm32wbxx.c")
  set(GEN_STM32_LINKER_SCRIPT
      "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Source/Templates/gcc/linker/stm32wb55xx_flash_cm4.ld")
  set(GEN_STM32_BOARD_SOURCE
      "${GEN_DIRECTORY_STM32_BSP}/nucleo_wb55.c")
  set(GEN_STM32_IT_SOURCE
      "${GEN_DIRECTORY_STM32_BSP}/stm32wbxx_it.c")
  set(GEN_STM32_HAL_CONF
      "${GEN_DIRECTORY_STM32_BSP}/stm32wbxx_hal_conf.h")
  set(GEN_STM32_HAL_HEADER
      "${GEN_DIRECTORY_STM32CUBE_HAL}/Inc/stm32wbxx_hal.h")
  set(GEN_STM32_CMSIS_CORE
      "${GEN_DIRECTORY_STM32CUBE_CMSIS}/Include/core_cm4.h")
  set(GEN_STM32_DEVICE_HEADER
      "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Include/stm32wb55xx.h")
elseif(STM32F072_FEATURE)
  if(NOT STM32_BOARD_F072B_DISCO_FEATURE)
    message(FATAL_ERROR "[ GEN STM32 ] STM32F072 currently requires STM32_BOARD_F072B_DISCO_FEATURE.")
  endif()

  set(GEN_STM32_MCU_DEFINE "STM32F072xB")
  set(GEN_STM32_CPU_FLAGS "-mcpu=cortex-m0 -mthumb -mfloat-abi=soft")
  set(GEN_STM32_BOARD_NAME "STM32F072B-DISCO")

  set(GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE
      "${GEN_DIRECTORY}/ThirdPartyLibraries/STM32/STM32CubeF0")
  set(GEN_DIRECTORY_STM32CUBE_HAL
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE}/Drivers/STM32F0xx_HAL_Driver")
  set(GEN_DIRECTORY_STM32CUBE_CMSIS
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE}/Drivers/CMSIS")
  set(GEN_DIRECTORY_STM32CUBE_DEVICE
      "${GEN_DIRECTORY_STM32CUBE_CMSIS}/Device/ST/STM32F0xx")
  set(GEN_DIRECTORY_STM32_BSP
      "${GEN_DIRECTORY_SOURCES_PLATFORMS_MICROCONTROLLERS_STM32}/BSP/STM32F072B_DISCO")
  set(GEN_DIRECTORY_STM32_BSP_USB
      "${GEN_DIRECTORY_STM32_BSP}")
  set(GEN_DIRECTORY_STM32CUBE_USBDEV
      "")

  set(GEN_STM32_STARTUP_FILE
      "${GEN_DIRECTORY_STM32_BSP}/startup_stm32f072xb.s")
  set(GEN_STM32_SYSTEM_FILE
      "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Source/Templates/system_stm32f0xx.c")
  set(GEN_STM32_LINKER_SCRIPT
      "${GEN_DIRECTORY_STM32_BSP}/stm32f072xb_flash.ld")
  set(GEN_STM32_BOARD_SOURCE
      "${GEN_DIRECTORY_STM32_BSP}/stm32f072b_disco.c")
  set(GEN_STM32_IT_SOURCE
      "${GEN_DIRECTORY_STM32_BSP}/stm32f0xx_it.c")
  set(GEN_STM32_HAL_CONF
      "${GEN_DIRECTORY_STM32_BSP}/stm32f0xx_hal_conf.h")
  set(GEN_STM32_HAL_HEADER
      "${GEN_DIRECTORY_STM32CUBE_HAL}/Inc/stm32f0xx_hal.h")
  set(GEN_STM32_CMSIS_CORE
      "${GEN_DIRECTORY_STM32CUBE_CMSIS}/Include/core_cm0.h")
  set(GEN_STM32_DEVICE_HEADER
      "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Include/stm32f072xb.h")
elseif(NOT GEN_STM32_HAL_ONLY)
  message(FATAL_ERROR
    "[ GEN STM32 ] BSP is available for STM32WB55 and STM32F072. "
    "Enable STM32WB55_FEATURE, STM32F072_FEATURE, or a series FEATURE such as STM32G0_FEATURE.")
endif()

# Compatibility aliases used by older STM32 CMake comments and USB wiring.
set(GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBEWB "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE}")
set(GEN_DIRECTORY_STM32CUBEWB_HAL "${GEN_DIRECTORY_STM32CUBE_HAL}")
set(GEN_DIRECTORY_STM32CUBEWB_CMSIS "${GEN_DIRECTORY_STM32CUBE_CMSIS}")
set(GEN_DIRECTORY_STM32CUBEWB_DEVICE "${GEN_DIRECTORY_STM32CUBE_DEVICE}")
set(GEN_DIRECTORY_STM32CUBEWB_USBDEV "${GEN_DIRECTORY_STM32CUBE_USBDEV}")

if(NOT GEN_STM32_HAL_ONLY)
foreach(_GEN_STM32_REQUIRED
    "${GEN_STM32_HAL_HEADER}"
    "${GEN_STM32_CMSIS_CORE}"
    "${GEN_STM32_DEVICE_HEADER}"
    "${GEN_STM32_STARTUP_FILE}"
    "${GEN_STM32_SYSTEM_FILE}"
    "${GEN_STM32_LINKER_SCRIPT}"
    "${GEN_STM32_HAL_CONF}"
    "${GEN_STM32_BOARD_SOURCE}"
    "${GEN_STM32_IT_SOURCE}"
    "${GEN_DIRECTORY_STM32_BSP}/diskio_stm32.c"
    "${GEN_DIRECTORY_STM32_BSP}/syscalls.c"
    "${GEN_DIRECTORY_SOURCES_PLATFORMS_MICROCONTROLLERS_STM32}/GEN_STM32_Board.h")
  if(NOT EXISTS "${_GEN_STM32_REQUIRED}")
    message(FATAL_ERROR "[ GEN STM32 ] Missing BSP file: ${_GEN_STM32_REQUIRED}")
  endif()
endforeach()
endif()

enable_language(ASM)

add_definitions(-D${GEN_STM32_MCU_DEFINE})
add_definitions(-DUSE_HAL_DRIVER)
if(GEN_MCU_ACTIVE_DEFINE)
  add_definitions(-D${GEN_MCU_ACTIVE_DEFINE})
endif()

separate_arguments(_GEN_STM32_CPU_FLAG_LIST UNIX_COMMAND "${GEN_STM32_CPU_FLAGS}")
add_compile_options(${_GEN_STM32_CPU_FLAG_LIST})
add_compile_options(-ffunction-sections -fdata-sections)

if(STM32F072_FEATURE)
  add_compile_options($<$<CONFIG:Release>:-Os>)
endif()

set(CMAKE_EXE_LINKER_FLAGS
    "${CMAKE_EXE_LINKER_FLAGS} ${GEN_STM32_CPU_FLAGS} -T\"${GEN_STM32_LINKER_SCRIPT}\" --specs=nano.specs -Wl,--gc-sections -Wl,--print-memory-usage")

message(STATUS "[ GEN STM32 HAL: ${GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE} (${GEN_STM32_MCU_DEFINE}, ${GEN_STM32_BOARD_NAME}) ]")

unset(_GEN_STM32_MCU_COUNT)
unset(_GEN_STM32_MCU_OPT)
unset(_GEN_STM32_REQUIRED)
unset(_GEN_STM32_CPU_FLAG_LIST)
