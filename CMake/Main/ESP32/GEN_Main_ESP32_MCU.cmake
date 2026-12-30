# --------------------------------------------------------------------
# GEN_Main_ESP32_MCU.cmake
# Main: ESP32 MCU selection and BSP paths
#
# GEN_PreProject.cmake includes this file with GEN_ESP32_MCU_SELECT_ONLY
# so the chip is known before project() loads the ESP-IDF toolchain.
# GEN_Main_Compiler_ESP32.cmake includes it again to resolve the board.
# Other GEN targets never load this.
# --------------------------------------------------------------------

option(ESP32_MCU_ESP32_FEATURE                                "MCU ESP32"                                               OFF)
option(ESP32_MCU_ESP32S2_FEATURE                              "MCU ESP32-S2"                                            OFF)
option(ESP32_MCU_ESP32S3_FEATURE                              "MCU ESP32-S3"                                            OFF)
option(ESP32_MCU_ESP32S31_FEATURE                             "MCU ESP32-S31"                                           OFF)
option(ESP32_MCU_ESP32C2_FEATURE                              "MCU ESP32-C2"                                            OFF)
option(ESP32_MCU_ESP32C3_FEATURE                              "MCU ESP32-C3"                                            OFF)
option(ESP32_MCU_ESP32C5_FEATURE                              "MCU ESP32-C5"                                            OFF)
option(ESP32_MCU_ESP32C6_FEATURE                              "MCU ESP32-C6"                                            OFF)
option(ESP32_MCU_ESP32C61_FEATURE                             "MCU ESP32-C61"                                           OFF)
option(ESP32_MCU_ESP32H2_FEATURE                              "MCU ESP32-H2"                                            OFF)
option(ESP32_MCU_ESP32H4_FEATURE                              "MCU ESP32-H4"                                            OFF)
option(ESP32_MCU_ESP32H21_FEATURE                             "MCU ESP32-H21"                                           OFF)
option(ESP32_MCU_ESP32P4_FEATURE                              "MCU ESP32-P4"                                            OFF)
option(ESP32_BOARD_DEVKITC_FEATURE                            "Board ESP32 DevKitC"                                     OFF)
option(ESP32_BOARD_S3_DEVKITC_FEATURE                         "Board ESP32-S3 DevKitC-1"                                OFF)

# Chip FEATURE, ESP-IDF target and HW define. Order matches ESP-IDF v6.1.1
# SUPPORTED_TARGETS and PREVIEW_TARGETS, without the linux preview target.
set(_GEN_ESP32_MCU_FEATURES
    ESP32_MCU_ESP32_FEATURE
    ESP32_MCU_ESP32S2_FEATURE
    ESP32_MCU_ESP32S3_FEATURE
    ESP32_MCU_ESP32S31_FEATURE
    ESP32_MCU_ESP32C2_FEATURE
    ESP32_MCU_ESP32C3_FEATURE
    ESP32_MCU_ESP32C5_FEATURE
    ESP32_MCU_ESP32C6_FEATURE
    ESP32_MCU_ESP32C61_FEATURE
    ESP32_MCU_ESP32H2_FEATURE
    ESP32_MCU_ESP32H4_FEATURE
    ESP32_MCU_ESP32H21_FEATURE
    ESP32_MCU_ESP32P4_FEATURE)
set(_GEN_ESP32_MCU_TARGETS
    esp32
    esp32s2
    esp32s3
    esp32s31
    esp32c2
    esp32c3
    esp32c5
    esp32c6
    esp32c61
    esp32h2
    esp32h4
    esp32h21
    esp32p4)
set(_GEN_ESP32_MCU_DEFINES
    HW_ESP32_MCU_ESP32
    HW_ESP32_MCU_ESP32S2
    HW_ESP32_MCU_ESP32S3
    HW_ESP32_MCU_ESP32S31
    HW_ESP32_MCU_ESP32C2
    HW_ESP32_MCU_ESP32C3
    HW_ESP32_MCU_ESP32C5
    HW_ESP32_MCU_ESP32C6
    HW_ESP32_MCU_ESP32C61
    HW_ESP32_MCU_ESP32H2
    HW_ESP32_MCU_ESP32H4
    HW_ESP32_MCU_ESP32H21
    HW_ESP32_MCU_ESP32P4)

set(_GEN_ESP32_MCU_COUNT 0)
set(_GEN_ESP32_SELECTED_TARGET "")
set(GEN_ESP32_MCU_DEFINE "")
list(LENGTH _GEN_ESP32_MCU_FEATURES _GEN_ESP32_MCU_FEATURE_COUNT)
math(EXPR _GEN_ESP32_MCU_LAST "${_GEN_ESP32_MCU_FEATURE_COUNT} - 1")
foreach(_GEN_ESP32_MCU_INDEX RANGE ${_GEN_ESP32_MCU_LAST})
  list(GET _GEN_ESP32_MCU_FEATURES ${_GEN_ESP32_MCU_INDEX} _GEN_ESP32_MCU_OPT)
  if(${_GEN_ESP32_MCU_OPT})
    math(EXPR _GEN_ESP32_MCU_COUNT "${_GEN_ESP32_MCU_COUNT} + 1")
    list(GET _GEN_ESP32_MCU_TARGETS ${_GEN_ESP32_MCU_INDEX} _GEN_ESP32_SELECTED_TARGET)
    list(GET _GEN_ESP32_MCU_DEFINES ${_GEN_ESP32_MCU_INDEX} GEN_ESP32_MCU_DEFINE)
  endif()
endforeach()

if(_GEN_ESP32_MCU_COUNT EQUAL 0)
  if(GEN_PROJECT_MCU_OPTIONS_DECLARED)
    message(FATAL_ERROR "[ GEN ESP32 ] The project CMakeLists did not select an ESP32 micro.")
  endif()
  set(ESP32_MCU_ESP32_FEATURE ON CACHE BOOL "MCU ESP32" FORCE)
  set(ESP32_BOARD_DEVKITC_FEATURE ON CACHE BOOL "Board ESP32 DevKitC" FORCE)
  set(_GEN_ESP32_MCU_COUNT 1)
  set(_GEN_ESP32_SELECTED_TARGET "esp32")
  set(GEN_ESP32_MCU_DEFINE "HW_ESP32_MCU_ESP32")
  message(STATUS "[ GEN ESP32 ] No MCU FEATURE selected; defaulting to ESP32_MCU_ESP32_FEATURE")
endif()

if(_GEN_ESP32_MCU_COUNT GREATER 1)
  message(FATAL_ERROR "[ GEN ESP32 ] Select exactly one MCU FEATURE.")
endif()

if(GEN_ESP32_IDF_TARGET AND NOT "${GEN_ESP32_IDF_TARGET}" STREQUAL "${_GEN_ESP32_SELECTED_TARGET}")
  message(FATAL_ERROR "[ GEN ESP32 ] The selected MCU needs ${_GEN_ESP32_SELECTED_TARGET}, but ${GEN_ESP32_IDF_TARGET} is active. Delete ${CMAKE_BINARY_DIR}.")
endif()
set(GEN_ESP32_IDF_TARGET "${_GEN_ESP32_SELECTED_TARGET}" CACHE INTERNAL "ESP-IDF target of the selected MCU")

unset(_GEN_ESP32_MCU_COUNT)
unset(_GEN_ESP32_MCU_OPT)
unset(_GEN_ESP32_MCU_INDEX)
unset(_GEN_ESP32_MCU_LAST)
unset(_GEN_ESP32_MCU_FEATURE_COUNT)
unset(_GEN_ESP32_MCU_FEATURES)
unset(_GEN_ESP32_MCU_TARGETS)
unset(_GEN_ESP32_MCU_DEFINES)
unset(_GEN_ESP32_SELECTED_TARGET)

if(GEN_ESP32_MCU_SELECT_ONLY)
  return()
endif()

# --------------------------------------------------------------------
# Board

get_filename_component(GEN_DIRECTORY_SOURCES_PLATFORMS_MICROCONTROLLERS_ESP32
    "${GEN_DIRECTORY}/GEN/Platforms/Microcontrollers/ESP32" ABSOLUTE)

if(ESP32_MCU_ESP32S3_FEATURE AND NOT ESP32_BOARD_DEVKITC_FEATURE AND NOT ESP32_BOARD_S3_DEVKITC_FEATURE)
  set(ESP32_BOARD_S3_DEVKITC_FEATURE ON CACHE BOOL "Board ESP32-S3 DevKitC-1" FORCE)
endif()

set(_GEN_ESP32_BOARD_COUNT 0)
foreach(_GEN_ESP32_BOARD_OPT
    ESP32_BOARD_DEVKITC_FEATURE
    ESP32_BOARD_S3_DEVKITC_FEATURE)
  if(${_GEN_ESP32_BOARD_OPT})
    math(EXPR _GEN_ESP32_BOARD_COUNT "${_GEN_ESP32_BOARD_COUNT} + 1")
  endif()
endforeach()

# ESP32 and ESP32-S3 keep their GEN board ports. Every other ESP-IDF
# target has no GEN BSP, so the build compiles ESP-IDF and a minimal
# app_main. A board flag on those chips is rejected.
if(NOT ESP32_MCU_ESP32_FEATURE AND NOT ESP32_MCU_ESP32S3_FEATURE)
  if(_GEN_ESP32_BOARD_COUNT GREATER 0)
    message(FATAL_ERROR "[ GEN ESP32 ] ${GEN_ESP32_IDF_TARGET} has no GEN board. Leave the board FEATURE flags off.")
  endif()

  set(GEN_ESP32_HAL_ONLY TRUE CACHE INTERNAL "ESP32 HAL/IDF build without a GEN board")
  set(GEN_ESP32_BOARD_NAME "HAL")
  set(GEN_ESP32_BOARD_DEFINE "")

  set(_GEN_ESP32_HAL_DIR "${CMAKE_BINARY_DIR}/esp32-hal-only")
  file(MAKE_DIRECTORY "${_GEN_ESP32_HAL_DIR}")

  file(CONFIGURE OUTPUT "${_GEN_ESP32_HAL_DIR}/sdkconfig.defaults"
       CONTENT "# ESP-IDF defaults for an ESP32 family without a GEN board.\nCONFIG_PARTITION_TABLE_CUSTOM=y\nCONFIG_ESP_MAIN_TASK_STACK_SIZE=4096\nCONFIG_ESP_CONSOLE_NONE=y\nCONFIG_LOG_DEFAULT_LEVEL_NONE=y\nCONFIG_BOOTLOADER_LOG_LEVEL_NONE=y\nCONFIG_FREERTOS_HZ=100\nCONFIG_COMPILER_OPTIMIZATION_SIZE=y\nCONFIG_MBEDTLS_CERTIFICATE_BUNDLE=n\n"
       @ONLY)

  file(CONFIGURE OUTPUT "${_GEN_ESP32_HAL_DIR}/gen_esp32_hal_main.c"
       CONTENT "/* Minimal application used when the selected ESP32 family has no GEN board. */\nvoid app_main(void)\n{\n}\n"
       @ONLY)

  set(GEN_ESP32_BOARD_SDKCONFIG "${_GEN_ESP32_HAL_DIR}/sdkconfig.defaults")
  set(GEN_ESP32_BOARD_PARTITIONS "${IDF_PATH}/components/partition_table/partitions_singleapp.csv")
  if(NOT IDF_PATH)
    get_filename_component(GEN_ESP32_BOARD_PARTITIONS
        "${GEN_DIRECTORY}/ThirdPartyLibraries/esp-idf/components/partition_table/partitions_singleapp.csv" ABSOLUTE)
  endif()
  set(GEN_ESP32_HAL_MAIN "${_GEN_ESP32_HAL_DIR}/gen_esp32_hal_main.c")

  if(NOT EXISTS "${GEN_ESP32_BOARD_PARTITIONS}")
    message(FATAL_ERROR "[ GEN ESP32 ] Missing ESP-IDF partition table: ${GEN_ESP32_BOARD_PARTITIONS}")
  endif()

  add_definitions(-D${GEN_ESP32_MCU_DEFINE})
  if(GEN_MCU_ACTIVE_DEFINE)
    add_definitions(-D${GEN_MCU_ACTIVE_DEFINE})
  endif()
  message(STATUS "[ GEN ESP32 MCU: ${GEN_ESP32_IDF_TARGET} ]")
  message(STATUS "[ GEN ESP32 board: none, HAL/IDF only ]")

  unset(_GEN_ESP32_BOARD_COUNT)
  unset(_GEN_ESP32_BOARD_OPT)
  unset(_GEN_ESP32_HAL_DIR)
  return()
endif()

set(GEN_ESP32_HAL_ONLY FALSE CACHE INTERNAL "ESP32 HAL/IDF build without a GEN board")

if(NOT _GEN_ESP32_BOARD_COUNT EQUAL 1)
  message(FATAL_ERROR "[ GEN ESP32 ] Select exactly one board FEATURE (ESP32_BOARD_DEVKITC_FEATURE, ESP32_BOARD_S3_DEVKITC_FEATURE).")
endif()

if(ESP32_MCU_ESP32_FEATURE)
  if(NOT ESP32_BOARD_DEVKITC_FEATURE)
    message(FATAL_ERROR "[ GEN ESP32 ] ESP32 currently requires ESP32_BOARD_DEVKITC_FEATURE.")
  endif()

  set(GEN_ESP32_BOARD_NAME "ESP32-DevKitC")
  set(GEN_ESP32_BOARD_DEFINE "HW_ESP32_BOARD_DEVKITC")

  set(GEN_DIRECTORY_ESP32_BSP
      "${GEN_DIRECTORY_SOURCES_PLATFORMS_MICROCONTROLLERS_ESP32}/BSP/ESP32_DEVKITC")
  set(GEN_ESP32_BOARD_HEADER
      "${GEN_DIRECTORY_ESP32_BSP}/esp32_devkitc.h")
  set(GEN_ESP32_BOARD_SOURCE
      "${GEN_DIRECTORY_ESP32_BSP}/esp32_devkitc.c")

  # GPIO6-11 drive the SPI flash. GPIO0, 2, 5, 12 and 15 are strapping pins.
  set(GEN_ESP32_FLASH_PINS 6 7 8 9 10 11)
  set(GEN_ESP32_STRAPPING_PINS 0 2 5 12 15)
  set(GEN_ESP32_INPUT_ONLY_PINS 34 35 36 37 38 39)
  set(GEN_ESP32_GPIO_COUNT 40)
elseif(ESP32_MCU_ESP32S3_FEATURE)
  if(NOT ESP32_BOARD_S3_DEVKITC_FEATURE)
    message(FATAL_ERROR "[ GEN ESP32 ] ESP32-S3 requires ESP32_BOARD_S3_DEVKITC_FEATURE.")
  endif()

  set(GEN_ESP32_BOARD_NAME "ESP32-S3-DevKitC-1")
  set(GEN_ESP32_BOARD_DEFINE "HW_ESP32_BOARD_S3_DEVKITC")

  set(GEN_DIRECTORY_ESP32_BSP
      "${GEN_DIRECTORY_SOURCES_PLATFORMS_MICROCONTROLLERS_ESP32}/BSP/ESP32S3_DEVKITC")
  set(GEN_ESP32_BOARD_HEADER
      "${GEN_DIRECTORY_ESP32_BSP}/esp32s3_devkitc.h")
  set(GEN_ESP32_BOARD_SOURCE
      "${GEN_DIRECTORY_ESP32_BSP}/esp32s3_devkitc.c")

  # GPIO26-37 drive the SPI flash and PSRAM. GPIO0, 3, 45 and 46 are strapping pins.
  set(GEN_ESP32_FLASH_PINS 26 27 28 29 30 31 32 33 34 35 36 37)
  set(GEN_ESP32_STRAPPING_PINS 0 3 45 46)
  set(GEN_ESP32_INPUT_ONLY_PINS "")
  set(GEN_ESP32_USB_PINS 19 20)
  set(GEN_ESP32_GPIO_COUNT 49)
else()
  message(FATAL_ERROR
    "[ GEN ESP32 ] No BSP is available for ${GEN_ESP32_IDF_TARGET}. "
    "Enable ESP32_MCU_ESP32_FEATURE and ESP32_BOARD_DEVKITC_FEATURE.")
endif()

set(GEN_ESP32_BOARD_DISKIO "${GEN_DIRECTORY_ESP32_BSP}/diskio_esp32.c")
set(GEN_ESP32_BOARD_SDKCONFIG "${GEN_DIRECTORY_ESP32_BSP}/sdkconfig.defaults")
set(GEN_ESP32_BOARD_PARTITIONS "${GEN_DIRECTORY_ESP32_BSP}/partitions.csv")

foreach(_GEN_ESP32_REQUIRED
    "${GEN_ESP32_BOARD_HEADER}"
    "${GEN_ESP32_BOARD_SOURCE}"
    "${GEN_ESP32_BOARD_DISKIO}"
    "${GEN_ESP32_BOARD_SDKCONFIG}"
    "${GEN_ESP32_BOARD_PARTITIONS}"
    "${GEN_DIRECTORY_SOURCES_PLATFORMS_MICROCONTROLLERS_ESP32}/GEN_ESP32_Board.h"
    "${GEN_DIRECTORY_SOURCES_PLATFORMS_MICROCONTROLLERS_ESP32}/XESP32_HAL.h")
  if(NOT EXISTS "${_GEN_ESP32_REQUIRED}")
    message(FATAL_ERROR "[ GEN ESP32 ] Missing BSP file: ${_GEN_ESP32_REQUIRED}")
  endif()
endforeach()

# --------------------------------------------------------------------
# Validate the BSP pin map: every GEN_ESP32_BOARD_PIN_* define of the
# board header. -1 marks a pin that is not connected.

file(STRINGS "${GEN_ESP32_BOARD_HEADER}" _GEN_ESP32_PIN_LINES REGEX "^#define[ \t]+GEN_ESP32_BOARD_PIN_")
if(NOT _GEN_ESP32_PIN_LINES)
  message(FATAL_ERROR "[ GEN ESP32 ] No BSP pins found in ${GEN_ESP32_BOARD_HEADER}.")
endif()

set(_GEN_ESP32_USED_PINS "")
foreach(_GEN_ESP32_PIN_LINE IN LISTS _GEN_ESP32_PIN_LINES)
  if(NOT "${_GEN_ESP32_PIN_LINE}" MATCHES "^#define[ \t]+(GEN_ESP32_BOARD_PIN_[A-Z0-9_]+)[ \t]+(-?[0-9]+)")
    message(FATAL_ERROR "[ GEN ESP32 ] Invalid BSP pin definition: ${_GEN_ESP32_PIN_LINE}")
  endif()
  set(_GEN_ESP32_PIN_NAME "${CMAKE_MATCH_1}")
  set(_GEN_ESP32_PIN "${CMAKE_MATCH_2}")

  if(_GEN_ESP32_PIN EQUAL -1)
    continue()
  endif()
  if(_GEN_ESP32_PIN LESS 0 OR _GEN_ESP32_PIN GREATER_EQUAL GEN_ESP32_GPIO_COUNT)
    message(FATAL_ERROR "[ GEN ESP32 ] ${_GEN_ESP32_PIN_NAME} uses invalid GPIO${_GEN_ESP32_PIN}.")
  endif()
  if(_GEN_ESP32_PIN IN_LIST GEN_ESP32_FLASH_PINS)
    message(FATAL_ERROR "[ GEN ESP32 ] ${_GEN_ESP32_PIN_NAME} uses GPIO${_GEN_ESP32_PIN}, reserved for the SPI flash.")
  endif()
  if(_GEN_ESP32_PIN IN_LIST GEN_ESP32_USB_PINS)
    message(FATAL_ERROR "[ GEN ESP32 ] ${_GEN_ESP32_PIN_NAME} uses GPIO${_GEN_ESP32_PIN}, reserved for USB.")
  endif()
  if(_GEN_ESP32_PIN IN_LIST GEN_ESP32_STRAPPING_PINS)
    message(FATAL_ERROR "[ GEN ESP32 ] ${_GEN_ESP32_PIN_NAME} uses GPIO${_GEN_ESP32_PIN}, a strapping pin.")
  endif()
  if(_GEN_ESP32_PIN IN_LIST GEN_ESP32_INPUT_ONLY_PINS AND NOT "${_GEN_ESP32_PIN_NAME}" MATCHES "_(RX|MISO|BUSY|DETECT)$")
    message(FATAL_ERROR "[ GEN ESP32 ] ${_GEN_ESP32_PIN_NAME} uses GPIO${_GEN_ESP32_PIN}, which is input only.")
  endif()
  if(_GEN_ESP32_PIN IN_LIST _GEN_ESP32_USED_PINS)
    message(FATAL_ERROR "[ GEN ESP32 ] ${_GEN_ESP32_PIN_NAME} reuses GPIO${_GEN_ESP32_PIN}.")
  endif()
  list(APPEND _GEN_ESP32_USED_PINS ${_GEN_ESP32_PIN})
endforeach()

set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${GEN_ESP32_BOARD_HEADER}" "${GEN_ESP32_BOARD_PARTITIONS}")

add_definitions(-D${GEN_ESP32_MCU_DEFINE})
add_definitions(-D${GEN_ESP32_BOARD_DEFINE})
if(GEN_MCU_ACTIVE_DEFINE)
  add_definitions(-D${GEN_MCU_ACTIVE_DEFINE})
endif()

message(STATUS "[ GEN ESP32 MCU: ${GEN_ESP32_IDF_TARGET} ]")
message(STATUS "[ GEN ESP32 board: ${GEN_ESP32_BOARD_NAME} ]")

unset(_GEN_ESP32_BOARD_COUNT)
unset(_GEN_ESP32_BOARD_OPT)
unset(_GEN_ESP32_REQUIRED)
unset(_GEN_ESP32_PIN_LINES)
unset(_GEN_ESP32_PIN_LINE)
unset(_GEN_ESP32_PIN_NAME)
unset(_GEN_ESP32_PIN)
unset(_GEN_ESP32_USED_PINS)
