# --------------------------------------------------------------------
# esp32.toolchain.cmake
# Cross toolchain for GEN TARGET=ESP32. Must be loaded before project().
# The compiler is a host tool, like arm-none-eabi-gcc: optional
# GEN_ESP32_TOOLCHAIN_ROOT, PATH, or the ESP-IDF tools directory
# (IDF_TOOLS_PATH, by default ~/.espressif).
# INSTALL ESP_IDF_TOOLCHAIN installs the compiler for the host that runs it.
# ESP32 keeps one build dir: CMake/Build/Microprocessors/ESP32.
# Switching host requires deleting that cache.
# --------------------------------------------------------------------

if(CMAKE_VERSION VERSION_LESS 3.22)
  message(FATAL_ERROR "[ GEN ESP32 ] ESP-IDF requires CMake 3.22 or newer, found ${CMAKE_VERSION}.")
endif()

# --------------------------------------------------------------------
# ESP-IDF root and chip

get_filename_component(GEN_ESP32_IDF_PATH "${CMAKE_CURRENT_LIST_DIR}/../../../ThirdPartyLibraries/esp-idf" ABSOLUTE)

if(NOT EXISTS "${GEN_ESP32_IDF_PATH}/tools/cmake/idf.cmake")
  message(FATAL_ERROR "[ GEN ESP32 ] ESP-IDF not found: ${GEN_ESP32_IDF_PATH}")
endif()

# GEN_PreProject.cmake resolves the chip with GEN_Main_ESP32_MCU.cmake.
# Read the same chip flags when the toolchain is used on its own.
if(NOT GEN_ESP32_IDF_TARGET)
  if(ESP32_CLASSIC_FEATURE)
    set(ESP32_MCU_ESP32_FEATURE ON)
  endif()
  if(ESP32_S2_FEATURE)
    set(ESP32_MCU_ESP32S2_FEATURE ON)
  endif()
  if(ESP32_S3_FEATURE)
    set(ESP32_MCU_ESP32S3_FEATURE ON)
  endif()
  if(ESP32_S31_FEATURE)
    set(ESP32_MCU_ESP32S31_FEATURE ON)
  endif()
  if(ESP32_C2_FEATURE)
    set(ESP32_MCU_ESP32C2_FEATURE ON)
  endif()
  if(ESP32_C3_FEATURE)
    set(ESP32_MCU_ESP32C3_FEATURE ON)
  endif()
  if(ESP32_C5_FEATURE)
    set(ESP32_MCU_ESP32C5_FEATURE ON)
  endif()
  if(ESP32_C6_FEATURE)
    set(ESP32_MCU_ESP32C6_FEATURE ON)
  endif()
  if(ESP32_C61_FEATURE)
    set(ESP32_MCU_ESP32C61_FEATURE ON)
  endif()
  if(ESP32_H2_FEATURE)
    set(ESP32_MCU_ESP32H2_FEATURE ON)
  endif()
  if(ESP32_H4_FEATURE)
    set(ESP32_MCU_ESP32H4_FEATURE ON)
  endif()
  if(ESP32_H21_FEATURE)
    set(ESP32_MCU_ESP32H21_FEATURE ON)
  endif()
  if(ESP32_P4_FEATURE)
    set(ESP32_MCU_ESP32P4_FEATURE ON)
  endif()
  set(_GEN_ESP32_CHIP_FLAGS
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
  set(_GEN_ESP32_CHIP_TARGETS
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
  set(_GEN_ESP32_CHIPS "")
  list(LENGTH _GEN_ESP32_CHIP_FLAGS _GEN_ESP32_CHIP_FLAG_COUNT)
  math(EXPR _GEN_ESP32_CHIP_LAST "${_GEN_ESP32_CHIP_FLAG_COUNT} - 1")
  foreach(_GEN_ESP32_CHIP_INDEX RANGE ${_GEN_ESP32_CHIP_LAST})
    list(GET _GEN_ESP32_CHIP_FLAGS ${_GEN_ESP32_CHIP_INDEX} _GEN_ESP32_CHIP_FLAG)
    if(${_GEN_ESP32_CHIP_FLAG})
      list(GET _GEN_ESP32_CHIP_TARGETS ${_GEN_ESP32_CHIP_INDEX} _GEN_ESP32_CHIP_TARGET)
      list(APPEND _GEN_ESP32_CHIPS "${_GEN_ESP32_CHIP_TARGET}")
    endif()
  endforeach()
  list(LENGTH _GEN_ESP32_CHIPS _GEN_ESP32_CHIP_COUNT)
  if(_GEN_ESP32_CHIP_COUNT GREATER 1)
    message(FATAL_ERROR "[ GEN ESP32 ] Select exactly one MCU FEATURE.")
  elseif(_GEN_ESP32_CHIP_COUNT EQUAL 1)
    set(GEN_ESP32_IDF_TARGET "${_GEN_ESP32_CHIPS}")
  else()
    set(GEN_ESP32_IDF_TARGET "esp32")
  endif()
  unset(_GEN_ESP32_CHIP_FLAGS)
  unset(_GEN_ESP32_CHIP_TARGETS)
  unset(_GEN_ESP32_CHIP_FLAG_COUNT)
  unset(_GEN_ESP32_CHIP_LAST)
  unset(_GEN_ESP32_CHIP_INDEX)
  unset(_GEN_ESP32_CHIP_FLAG)
  unset(_GEN_ESP32_CHIP_TARGET)
  unset(_GEN_ESP32_CHIPS)
  unset(_GEN_ESP32_CHIP_COUNT)
endif()

set(_GEN_ESP32_IDF_TOOLCHAIN "${GEN_ESP32_IDF_PATH}/tools/cmake/toolchain-${GEN_ESP32_IDF_TARGET}.cmake")
if(NOT EXISTS "${_GEN_ESP32_IDF_TOOLCHAIN}")
  message(FATAL_ERROR "[ GEN ESP32 ] ESP-IDF toolchain file not found: ${_GEN_ESP32_IDF_TOOLCHAIN}")
endif()

file(STRINGS "${_GEN_ESP32_IDF_TOOLCHAIN}" _GEN_ESP32_PREFIX_LINE REGEX "_CMAKE_TOOLCHAIN_PREFIX")
string(REGEX REPLACE ".*_CMAKE_TOOLCHAIN_PREFIX[ \t]+([^)]+)\\).*" "\\1" GEN_ESP32_TOOLCHAIN_PREFIX "${_GEN_ESP32_PREFIX_LINE}")

set(ENV{IDF_PATH} "${GEN_ESP32_IDF_PATH}")
set(ENV{IDF_TARGET} "${GEN_ESP32_IDF_TARGET}")

# --------------------------------------------------------------------
# Host ESP-IDF tools directory

if(DEFINED ENV{IDF_TOOLS_PATH} AND NOT "$ENV{IDF_TOOLS_PATH}" STREQUAL "")
  set(GEN_ESP32_TOOLS_PATH "$ENV{IDF_TOOLS_PATH}")
elseif(CMAKE_HOST_WIN32)
  set(GEN_ESP32_TOOLS_PATH "$ENV{USERPROFILE}/.espressif")
else()
  set(GEN_ESP32_TOOLS_PATH "$ENV{HOME}/.espressif")
endif()
file(TO_CMAKE_PATH "${GEN_ESP32_TOOLS_PATH}" GEN_ESP32_TOOLS_PATH)
set(ENV{IDF_TOOLS_PATH} "${GEN_ESP32_TOOLS_PATH}")

# --------------------------------------------------------------------
# Locate the cross compiler

if("${GEN_ESP32_TOOLCHAIN_PREFIX}" MATCHES "^xtensa")
  set(_GEN_ESP32_TOOL_NAME "xtensa-esp-elf")
else()
  set(_GEN_ESP32_TOOL_NAME "riscv32-esp-elf")
endif()

set(_GEN_ESP32_ROOT_HINTS "")
if(DEFINED GEN_ESP32_TOOLCHAIN_ROOT AND NOT "${GEN_ESP32_TOOLCHAIN_ROOT}" STREQUAL "")
  list(APPEND _GEN_ESP32_ROOT_HINTS "${GEN_ESP32_TOOLCHAIN_ROOT}/bin" "${GEN_ESP32_TOOLCHAIN_ROOT}")
endif()
if(DEFINED ENV{GEN_ESP32_TOOLCHAIN_ROOT} AND NOT "$ENV{GEN_ESP32_TOOLCHAIN_ROOT}" STREQUAL "")
  list(APPEND _GEN_ESP32_ROOT_HINTS "$ENV{GEN_ESP32_TOOLCHAIN_ROOT}/bin" "$ENV{GEN_ESP32_TOOLCHAIN_ROOT}")
endif()

unset(_GEN_ESP32_GCC)
if(_GEN_ESP32_ROOT_HINTS)
  find_program(_GEN_ESP32_GCC NAMES ${GEN_ESP32_TOOLCHAIN_PREFIX}gcc PATHS ${_GEN_ESP32_ROOT_HINTS} NO_DEFAULT_PATH NO_CACHE)
  if(NOT _GEN_ESP32_GCC)
    message(FATAL_ERROR "[ GEN ESP32 ] ${GEN_ESP32_TOOLCHAIN_PREFIX}gcc not found under GEN_ESP32_TOOLCHAIN_ROOT.")
  endif()
endif()

if(NOT _GEN_ESP32_GCC)
  find_program(_GEN_ESP32_GCC NAMES ${GEN_ESP32_TOOLCHAIN_PREFIX}gcc NO_CACHE)
endif()

if(NOT _GEN_ESP32_GCC)
  # Use the compiler version recommended by this ESP-IDF release.
  file(READ "${GEN_ESP32_IDF_PATH}/tools/tools.json" _GEN_ESP32_TOOLS_JSON)
  string(JSON _GEN_ESP32_TOOLS_COUNT LENGTH "${_GEN_ESP32_TOOLS_JSON}" tools)
  math(EXPR _GEN_ESP32_TOOLS_LAST "${_GEN_ESP32_TOOLS_COUNT} - 1")
  set(_GEN_ESP32_TOOL_VERSION "")
  foreach(_GEN_ESP32_TOOL_INDEX RANGE ${_GEN_ESP32_TOOLS_LAST})
    string(JSON _GEN_ESP32_NAME GET "${_GEN_ESP32_TOOLS_JSON}" tools ${_GEN_ESP32_TOOL_INDEX} name)
    if("${_GEN_ESP32_NAME}" STREQUAL "${_GEN_ESP32_TOOL_NAME}")
      string(JSON _GEN_ESP32_VERSIONS_COUNT LENGTH "${_GEN_ESP32_TOOLS_JSON}" tools ${_GEN_ESP32_TOOL_INDEX} versions)
      math(EXPR _GEN_ESP32_VERSIONS_LAST "${_GEN_ESP32_VERSIONS_COUNT} - 1")
      foreach(_GEN_ESP32_VERSION_INDEX RANGE ${_GEN_ESP32_VERSIONS_LAST})
        string(JSON _GEN_ESP32_STATUS GET "${_GEN_ESP32_TOOLS_JSON}" tools ${_GEN_ESP32_TOOL_INDEX} versions ${_GEN_ESP32_VERSION_INDEX} status)
        if("${_GEN_ESP32_STATUS}" STREQUAL "recommended")
          string(JSON _GEN_ESP32_TOOL_VERSION GET "${_GEN_ESP32_TOOLS_JSON}" tools ${_GEN_ESP32_TOOL_INDEX} versions ${_GEN_ESP32_VERSION_INDEX} name)
          break()
        endif()
      endforeach()
      break()
    endif()
  endforeach()

  find_program(_GEN_ESP32_GCC NAMES ${GEN_ESP32_TOOLCHAIN_PREFIX}gcc
    PATHS "${GEN_ESP32_TOOLS_PATH}/tools/${_GEN_ESP32_TOOL_NAME}/${_GEN_ESP32_TOOL_VERSION}/${_GEN_ESP32_TOOL_NAME}/bin"
    NO_DEFAULT_PATH NO_CACHE)
endif()

if(NOT _GEN_ESP32_GCC)
  message(FATAL_ERROR
    "[ GEN ESP32 ] ${GEN_ESP32_TOOLCHAIN_PREFIX}gcc not found. "
    "Run INSTALL ESP_IDF_TOOLCHAIN from Common/Scripts/install, put the compiler on PATH, "
    "or set GEN_ESP32_TOOLCHAIN_ROOT.")
endif()

get_filename_component(GEN_ESP32_TOOLCHAIN_BIN "${_GEN_ESP32_GCC}" DIRECTORY)

# ESP-IDF names the compiler without a path, so its folder must lead PATH.
file(TO_NATIVE_PATH "${GEN_ESP32_TOOLCHAIN_BIN}" _GEN_ESP32_NATIVE_BIN)
if(CMAKE_HOST_WIN32)
  set(_GEN_ESP32_PATH_SEPARATOR ";")
else()
  set(_GEN_ESP32_PATH_SEPARATOR ":")
endif()
string(FIND "$ENV{PATH}" "${_GEN_ESP32_NATIVE_BIN}" _GEN_ESP32_PATH_POSITION)
if(NOT _GEN_ESP32_PATH_POSITION EQUAL 0)
  set(ENV{PATH} "${_GEN_ESP32_NATIVE_BIN}${_GEN_ESP32_PATH_SEPARATOR}$ENV{PATH}")
endif()

# --------------------------------------------------------------------
# Load the ESP-IDF chip toolchain.
# ESP-IDF inspects CMAKE_TOOLCHAIN_FILE to decide where its response files
# live, so it is pointed at the ESP-IDF file only while that file is read.

set(_GEN_ESP32_GEN_TOOLCHAIN "${CMAKE_TOOLCHAIN_FILE}")
get_filename_component(_GEN_ESP32_IDF_TOOLCHAIN_NAME "${_GEN_ESP32_IDF_TOOLCHAIN}" NAME)

if(IDF_TOOLCHAIN_BUILD_DIR AND EXISTS "${IDF_TOOLCHAIN_BUILD_DIR}/${_GEN_ESP32_IDF_TOOLCHAIN_NAME}")
  set(CMAKE_TOOLCHAIN_FILE "${IDF_TOOLCHAIN_BUILD_DIR}/${_GEN_ESP32_IDF_TOOLCHAIN_NAME}")
else()
  set(CMAKE_TOOLCHAIN_FILE "${_GEN_ESP32_IDF_TOOLCHAIN}")
endif()

include("${_GEN_ESP32_IDF_TOOLCHAIN}")

set(CMAKE_TOOLCHAIN_FILE "${_GEN_ESP32_GEN_TOOLCHAIN}")

list(APPEND CMAKE_TRY_COMPILE_PLATFORM_VARIABLES GEN_ESP32_TOOLCHAIN_ROOT GEN_ESP32_IDF_TARGET IDF_TOOLCHAIN_BUILD_DIR)
list(REMOVE_DUPLICATES CMAKE_TRY_COMPILE_PLATFORM_VARIABLES)

unset(_GEN_ESP32_IDF_TOOLCHAIN)
unset(_GEN_ESP32_IDF_TOOLCHAIN_NAME)
unset(_GEN_ESP32_PREFIX_LINE)
unset(_GEN_ESP32_TOOL_NAME)
unset(_GEN_ESP32_ROOT_HINTS)
unset(_GEN_ESP32_GCC)
unset(_GEN_ESP32_TOOLS_JSON)
unset(_GEN_ESP32_NATIVE_BIN)
unset(_GEN_ESP32_PATH_SEPARATOR)
unset(_GEN_ESP32_PATH_POSITION)
unset(_GEN_ESP32_GEN_TOOLCHAIN)
