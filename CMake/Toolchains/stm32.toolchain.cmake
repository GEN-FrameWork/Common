# --------------------------------------------------------------------
# stm32.toolchain.cmake
# Cross toolchain for GEN TARGET=STM32. Must be loaded before project().
# The compiler is a host tool, like clang-cl / clang: PATH, optional
# GEN_STM32_TOOLCHAIN_ROOT, or a standard host install location.
# INSTALL ARM_GNU_TOOLCHAIN selects the Windows or Linux compiler from the
# host that runs the installer. STM32 keeps one build dir:
# CMake/Build/Microprocessors/STM32. Switching host requires deleting that cache.
# --------------------------------------------------------------------

set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR arm)

set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)
set(CMAKE_C_COMPILER_WORKS TRUE)
set(CMAKE_CXX_COMPILER_WORKS TRUE)

set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)

set(_GEN_STM32_HINTS "")

if(DEFINED GEN_STM32_TOOLCHAIN_ROOT AND NOT "${GEN_STM32_TOOLCHAIN_ROOT}" STREQUAL "")
  list(APPEND _GEN_STM32_HINTS "${GEN_STM32_TOOLCHAIN_ROOT}/bin" "${GEN_STM32_TOOLCHAIN_ROOT}")
endif()
if(DEFINED ENV{GEN_STM32_TOOLCHAIN_ROOT} AND NOT "$ENV{GEN_STM32_TOOLCHAIN_ROOT}" STREQUAL "")
  list(APPEND _GEN_STM32_HINTS "$ENV{GEN_STM32_TOOLCHAIN_ROOT}/bin" "$ENV{GEN_STM32_TOOLCHAIN_ROOT}")
endif()

if(CMAKE_HOST_WIN32)
  file(GLOB _GEN_STM32_ARM_DIRS
    "C:/Program Files/Arm/GNU Toolchain mingw-w64-x86_64-arm-none-eabi/*/bin"
    "C:/Program Files (x86)/Arm/GNU Toolchain mingw-w64-x86_64-arm-none-eabi/*/bin"
    "C:/Program Files (x86)/Arm GNU Toolchain arm-none-eabi/*/bin"
    "C:/Program Files/Arm GNU Toolchain arm-none-eabi/*/bin"
    "C:/Program Files (x86)/GNU Arm Embedded Toolchain/*/bin"
    "C:/Program Files/GNU Arm Embedded Toolchain/*/bin")
  file(GLOB _GEN_STM32_CUBECLT_DIRS
    "C:/ST/STM32CubeCLT*/GNU-tools-for-STM32/bin"
    "C:/ST/STM32CubeCLT/GNU-tools-for-STM32/bin")
  list(APPEND _GEN_STM32_HINTS ${_GEN_STM32_ARM_DIRS} ${_GEN_STM32_CUBECLT_DIRS})
endif()

find_program(_GEN_STM32_GCC NAMES arm-none-eabi-gcc HINTS ${_GEN_STM32_HINTS})
find_program(_GEN_STM32_GXX NAMES arm-none-eabi-g++ HINTS ${_GEN_STM32_HINTS})

if(NOT _GEN_STM32_GCC OR NOT _GEN_STM32_GXX)
  message(FATAL_ERROR
    "[ GEN STM32 ] arm-none-eabi-gcc / arm-none-eabi-g++ not found. "
    "Install the host Arm GNU Toolchain (Windows: winget Arm.GnuArmEmbeddedToolchain "
    "or STM32CubeCLT; Linux/Docker: gcc-arm-none-eabi) and put it on PATH, "
    "or set GEN_STM32_TOOLCHAIN_ROOT.")
endif()

get_filename_component(_GEN_STM32_BIN_DIR "${_GEN_STM32_GCC}" DIRECTORY)

set(CMAKE_C_COMPILER   "${_GEN_STM32_GCC}" CACHE FILEPATH "STM32 C compiler" FORCE)
set(CMAKE_CXX_COMPILER "${_GEN_STM32_GXX}" CACHE FILEPATH "STM32 C++ compiler" FORCE)
set(CMAKE_ASM_COMPILER "${_GEN_STM32_GCC}" CACHE FILEPATH "STM32 ASM compiler" FORCE)

find_program(CMAKE_AR      NAMES arm-none-eabi-ar      HINTS "${_GEN_STM32_BIN_DIR}" NO_DEFAULT_PATH)
find_program(CMAKE_OBJCOPY NAMES arm-none-eabi-objcopy HINTS "${_GEN_STM32_BIN_DIR}" NO_DEFAULT_PATH)
find_program(CMAKE_OBJDUMP NAMES arm-none-eabi-objdump HINTS "${_GEN_STM32_BIN_DIR}" NO_DEFAULT_PATH)
find_program(CMAKE_SIZE    NAMES arm-none-eabi-size    HINTS "${_GEN_STM32_BIN_DIR}" NO_DEFAULT_PATH)
find_program(CMAKE_RANLIB  NAMES arm-none-eabi-ranlib  HINTS "${_GEN_STM32_BIN_DIR}" NO_DEFAULT_PATH)

message(STATUS "[ GEN STM32 ] toolchain C=${CMAKE_C_COMPILER}")
message(STATUS "[ GEN STM32 ] toolchain CXX=${CMAKE_CXX_COMPILER}")

unset(_GEN_STM32_HINTS)
unset(_GEN_STM32_ARM_DIRS)
unset(_GEN_STM32_CUBECLT_DIRS)
unset(_GEN_STM32_GCC)
unset(_GEN_STM32_GXX)
unset(_GEN_STM32_BIN_DIR)
