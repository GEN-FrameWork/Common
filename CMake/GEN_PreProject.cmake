# --------------------------------------------------------------------
# GEN_PreProject.cmake
#
# Include this BEFORE project() in application CMakeLists.txt:
#
#   cmake_minimum_required(VERSION 3.16.0)
#   set(GEN_DIRECTORY "../..")   # relative to that app's CMake/ folder
#   option(USE_CLANG_COMPILER_FEATURE "Use Clang Compiler" ON)   # optional but recommended here
#   # MCU options: declare them, or include GEN_MCU_ProjectOptions.cmake, before this file.
#   include("${GEN_DIRECTORY}/Common/CMake/GEN_PreProject.cmake")
#   project(myapp)
#   ...
#   include("${GEN_DIRECTORY}/Common/CMake/GEN_Main.cmake")
#
# Purpose: seed CMAKE_C_COMPILER / CMAKE_CXX_COMPILER (and INTEL32/64 arch
# INIT flags on Windows) before project() locks the toolchain.
#
# GEN_Main must NOT FORCE the compiler after project() on Windows (INTEL32
# try_compile / mainCRTStartup). This file is the supported replacement.
#
# Priority (highest first):
#   1. Already set CMAKE_C_COMPILER / CMAKE_CXX_COMPILER (preset, -D, compile.py)
#   2. USE_CLANG_EXTCFG=NOTCLANG  → do not seed Clang
#   3. USE_CLANG_EXTCFG=CLANG    → seed Clang
#   4. USE_CLANG_COMPILER_FEATURE (option/cache) if already defined
#   5. Default: seed Clang on Windows/Linux host targets (matches typical app ON)
#
# Android / STM32 / ESP32: do not replace the NDK/embedded toolchain; seed the
# Android NDK, STM32 Arm GNU or ESP32 ESP-IDF toolchain file when GEN_DIRECTORY is set.
#
# Not wired into apps yet — include manually when ready.
# --------------------------------------------------------------------

if(GEN_PREPROJECT_INCLUDED)
  return()
endif()
set(GEN_PREPROJECT_INCLUDED TRUE)


# --------------------------------------------------------------------
# Resolve TARGET early (preset / -D / env / binary dir layout)
# --------------------------------------------------------------------

if("${TARGET}" STREQUAL "")
  if(DEFINED ENV{TARGET} AND NOT "$ENV{TARGET}" STREQUAL "")
    set(TARGET "$ENV{TARGET}")
  elseif("${CMAKE_BINARY_DIR}" MATCHES "[/\\\\]intel64[/\\\\]")
    set(TARGET "INTEL64")
  elseif("${CMAKE_BINARY_DIR}" MATCHES "[/\\\\]intel32[/\\\\]")
    set(TARGET "INTEL32")
  elseif("${CMAKE_BINARY_DIR}" MATCHES "[/\\\\]android64[/\\\\]")
    set(TARGET "ANDROID64")
  elseif("${CMAKE_BINARY_DIR}" MATCHES "[/\\\\]android32[/\\\\]")
    set(TARGET "ANDROID32")
  elseif("${CMAKE_BINARY_DIR}" MATCHES "[/\\\\]arm64[/\\\\]")
    set(TARGET "ARM64")
  elseif("${CMAKE_BINARY_DIR}" MATCHES "[/\\\\]arm[/\\\\]")
    set(TARGET "ARM32")
  elseif("${CMAKE_BINARY_DIR}" MATCHES "[/\\\\]rpi64[/\\\\]")
    set(TARGET "RPI64")
  elseif("${CMAKE_BINARY_DIR}" MATCHES "[/\\\\]rpi32[/\\\\]")
    set(TARGET "RPI32")
  elseif("${CMAKE_BINARY_DIR}" MATCHES "[/\\\\][Mm]icroprocessors[/\\\\][Ss][Tt][Mm]32([/\\\\]|$)")
    set(TARGET "STM32")
  elseif("${CMAKE_BINARY_DIR}" MATCHES "[/\\\\][Ss][Tt][Mm]32([/\\\\]|$)")
    set(TARGET "STM32")
  elseif("${CMAKE_BINARY_DIR}" MATCHES "[/\\\\][Mm]icroprocessors[/\\\\][Ee][Ss][Pp]32([/\\\\]|$)")
    set(TARGET "ESP32")
  elseif("${CMAKE_BINARY_DIR}" MATCHES "[/\\\\][Ee][Ss][Pp]32([/\\\\]|$)")
    set(TARGET "ESP32")
  endif()
endif()

if(NOT "${TARGET}" STREQUAL "")
  set(TARGET "${TARGET}" CACHE STRING "GEN compile target architecture" FORCE)
endif()

# Project MCU options are declared in the application CMakeLists before this file.
# Apply them before the ESP32 chip and toolchain are chosen.
if(DEFINED GEN_DIRECTORY AND NOT "${GEN_DIRECTORY}" STREQUAL "")
  include("${GEN_DIRECTORY}/Common/CMake/GEN_MCU_Select.cmake")
endif()


# --------------------------------------------------------------------
# Decide whether to seed a Clang driver
# --------------------------------------------------------------------

set(_GEN_PRE_USE_CLANG_EXTCFG "")
if(DEFINED USE_CLANG_EXTCFG)
  set(_GEN_PRE_USE_CLANG_EXTCFG "${USE_CLANG_EXTCFG}")
elseif(DEFINED ENV{USE_CLANG_EXTCFG})
  set(_GEN_PRE_USE_CLANG_EXTCFG "$ENV{USE_CLANG_EXTCFG}")
endif()
string(TOUPPER "${_GEN_PRE_USE_CLANG_EXTCFG}" _GEN_PRE_USE_CLANG_EXTCFG)

set(_GEN_PRE_WANT_CLANG FALSE)

if("${_GEN_PRE_USE_CLANG_EXTCFG}" STREQUAL "NOTCLANG")
  set(_GEN_PRE_WANT_CLANG FALSE)
elseif("${_GEN_PRE_USE_CLANG_EXTCFG}" STREQUAL "CLANG")
  set(_GEN_PRE_WANT_CLANG TRUE)
elseif(DEFINED USE_CLANG_COMPILER_FEATURE)
  if(USE_CLANG_COMPILER_FEATURE)
    set(_GEN_PRE_WANT_CLANG TRUE)
  endif()
else()
  # Option not declared yet: default ON for desktop hosts (same as most apps).
  set(_GEN_PRE_WANT_CLANG TRUE)
endif()


# Compilers already chosen by the caller → never override.
set(_GEN_PRE_COMPILER_ALREADY_SET FALSE)
if(CMAKE_C_COMPILER OR CMAKE_CXX_COMPILER)
  set(_GEN_PRE_COMPILER_ALREADY_SET TRUE)
endif()


# --------------------------------------------------------------------
# Android: NDK toolchain before project(); do not seed host clang/cl
# --------------------------------------------------------------------

set(_GEN_PRE_IS_ANDROID FALSE)
if("${TARGET}" STREQUAL "ANDROID32" OR "${TARGET}" STREQUAL "ANDROID64")
  set(_GEN_PRE_IS_ANDROID TRUE)
endif()

if(_GEN_PRE_IS_ANDROID)

  if(NOT CMAKE_TOOLCHAIN_FILE OR "${CMAKE_TOOLCHAIN_FILE}" STREQUAL "")
    if(DEFINED GEN_DIRECTORY AND NOT "${GEN_DIRECTORY}" STREQUAL "")
      get_filename_component(_GEN_PRE_NDK_TOOLCHAIN
        "${GEN_DIRECTORY}/ThirdPartyLibraries/android-ndk/build/CMake/android.toolchain.cmake"
        ABSOLUTE)
      if(NOT EXISTS "${_GEN_PRE_NDK_TOOLCHAIN}")
        # Official NDK on Linux uses build/cmake (lowercase); InstallAndroidNDK-SDK.bash may symlink CMake.
        get_filename_component(_GEN_PRE_NDK_TOOLCHAIN
          "${GEN_DIRECTORY}/ThirdPartyLibraries/android-ndk/build/cmake/android.toolchain.cmake"
          ABSOLUTE)
      endif()
      if(EXISTS "${_GEN_PRE_NDK_TOOLCHAIN}")
        set(CMAKE_TOOLCHAIN_FILE "${_GEN_PRE_NDK_TOOLCHAIN}" CACHE FILEPATH "Android NDK toolchain" FORCE)
        message(STATUS "[ GEN PreProject ] Android CMAKE_TOOLCHAIN_FILE → ${CMAKE_TOOLCHAIN_FILE}")
      else()
        message(STATUS "[ GEN PreProject ] Android: NDK toolchain not found under android-ndk/build/CMake or build/cmake (pass CMAKE_TOOLCHAIN_FILE before project()).")
      endif()
    endif()
  endif()

  if("${TARGET}" STREQUAL "ANDROID32" AND NOT ANDROID_ABI)
    set(ANDROID_ABI "armeabi-v7a" CACHE STRING "" FORCE)
  endif()
  if("${TARGET}" STREQUAL "ANDROID64" AND NOT ANDROID_ABI)
    set(ANDROID_ABI "arm64-v8a" CACHE STRING "" FORCE)
  endif()
  # AAudio (DIOANDROIDMic) requires API 26; keep minSdk aligned so NDK does not
  # mark those symbols unavailable at compile time. Force-bump stale cache values.
  set(_GEN_ANDROID_PLATFORM_NEED "android-26")
  if(NOT ANDROID_PLATFORM)
    set(ANDROID_PLATFORM "${_GEN_ANDROID_PLATFORM_NEED}" CACHE STRING "" FORCE)
  else()
    string(REGEX REPLACE "^android-" "" _GEN_ANDROID_PLATFORM_API "${ANDROID_PLATFORM}")
    if(_GEN_ANDROID_PLATFORM_API MATCHES "^[0-9]+$" AND _GEN_ANDROID_PLATFORM_API LESS 26)
      set(ANDROID_PLATFORM "${_GEN_ANDROID_PLATFORM_NEED}" CACHE STRING "" FORCE)
      message(STATUS "[ GEN PreProject ] Raised ANDROID_PLATFORM to ${ANDROID_PLATFORM} (AAudio / DIOANDROIDMic)")
    endif()
  endif()
  unset(_GEN_ANDROID_PLATFORM_NEED)
  unset(_GEN_ANDROID_PLATFORM_API)

  message(STATUS "[ GEN PreProject ] Android target ${TARGET} — host compiler seeding skipped (NDK toolchain).")
  unset(_GEN_PRE_USE_CLANG_EXTCFG)
  unset(_GEN_PRE_WANT_CLANG)
  unset(_GEN_PRE_COMPILER_ALREADY_SET)
  unset(_GEN_PRE_IS_ANDROID)
  return()

endif()


# --------------------------------------------------------------------
# STM32: seed Arm GNU toolchain file before project(); do not seed host Clang.
# One build dir is used: CMake/Build/Microprocessors/STM32. Compile on the
# host where INSTALL ARM_GNU_TOOLCHAIN ran. Switching Windows <-> Linux/WSL
# requires deleting that directory so CMake can write a new cache.
# --------------------------------------------------------------------

if("${TARGET}" STREQUAL "STM32")

  if(DEFINED GEN_DIRECTORY AND NOT "${GEN_DIRECTORY}" STREQUAL "")
    get_filename_component(_GEN_PRE_STM32_GEN_DIRECTORY "${GEN_DIRECTORY}" ABSOLUTE)
    set(GEN_DIRECTORY "${_GEN_PRE_STM32_GEN_DIRECTORY}" CACHE PATH "GEN framework root" FORCE)
  endif()

  if(NOT CMAKE_TOOLCHAIN_FILE OR "${CMAKE_TOOLCHAIN_FILE}" STREQUAL "")
    if(DEFINED GEN_DIRECTORY AND NOT "${GEN_DIRECTORY}" STREQUAL "")
      get_filename_component(_GEN_PRE_STM32_TOOLCHAIN
        "${GEN_DIRECTORY}/Common/CMake/Toolchains/stm32.toolchain.cmake"
        ABSOLUTE)
      if(EXISTS "${_GEN_PRE_STM32_TOOLCHAIN}")
        set(CMAKE_TOOLCHAIN_FILE "${_GEN_PRE_STM32_TOOLCHAIN}" CACHE FILEPATH "STM32 Arm GNU toolchain" FORCE)
      else()
        message(FATAL_ERROR "[ GEN PreProject ] STM32 toolchain file not found: ${_GEN_PRE_STM32_TOOLCHAIN}")
      endif()
    else()
      message(FATAL_ERROR "[ GEN PreProject ] STM32 requires GEN_DIRECTORY so the Arm GNU toolchain file can be located before project().")
    endif()
  endif()

  unset(_GEN_PRE_STM32_TOOLCHAIN)
  unset(_GEN_PRE_USE_CLANG_EXTCFG)
  unset(_GEN_PRE_WANT_CLANG)
  unset(_GEN_PRE_COMPILER_ALREADY_SET)
  unset(_GEN_PRE_IS_ANDROID)
  return()

endif()


# --------------------------------------------------------------------
# ESP32: seed ESP-IDF toolchain file before project(); do not seed host Clang.
# One build dir is used: CMake/Build/Microprocessors/ESP32. Compile on the
# host where INSTALL ESP_IDF_TOOLCHAIN ran. Switching Windows <-> Linux/WSL
# requires deleting that directory so CMake can write a new cache.
# --------------------------------------------------------------------

if("${TARGET}" STREQUAL "ESP32")

  if(DEFINED GEN_DIRECTORY AND NOT "${GEN_DIRECTORY}" STREQUAL "")
    get_filename_component(_GEN_PRE_ESP32_GEN_DIRECTORY "${GEN_DIRECTORY}" ABSOLUTE)
    set(GEN_DIRECTORY "${_GEN_PRE_ESP32_GEN_DIRECTORY}" CACHE PATH "GEN framework root" FORCE)
  endif()

  if(NOT CMAKE_TOOLCHAIN_FILE OR "${CMAKE_TOOLCHAIN_FILE}" STREQUAL "")
    if(DEFINED GEN_DIRECTORY AND NOT "${GEN_DIRECTORY}" STREQUAL "")
      get_filename_component(_GEN_PRE_ESP32_TOOLCHAIN
        "${GEN_DIRECTORY}/Common/CMake/Toolchains/esp32.toolchain.cmake"
        ABSOLUTE)
      if(EXISTS "${_GEN_PRE_ESP32_TOOLCHAIN}")
        set(CMAKE_TOOLCHAIN_FILE "${_GEN_PRE_ESP32_TOOLCHAIN}" CACHE FILEPATH "ESP32 ESP-IDF toolchain" FORCE)
        message(STATUS "[ GEN PreProject ] ESP32 CMAKE_TOOLCHAIN_FILE → ${CMAKE_TOOLCHAIN_FILE}")
      else()
        message(FATAL_ERROR "[ GEN PreProject ] ESP32 toolchain file not found: ${_GEN_PRE_ESP32_TOOLCHAIN}")
      endif()
    else()
      message(FATAL_ERROR "[ GEN PreProject ] ESP32 requires GEN_DIRECTORY so the ESP-IDF toolchain file can be located before project().")
    endif()
  endif()

  # The chip flag decides the ESP-IDF toolchain, so resolve it before project().
  if(DEFINED GEN_DIRECTORY AND NOT "${GEN_DIRECTORY}" STREQUAL "")
    set(GEN_ESP32_MCU_SELECT_ONLY TRUE)
    include("${GEN_DIRECTORY}/Common/CMake/Main/ESP32/GEN_Main_ESP32_MCU.cmake")
    unset(GEN_ESP32_MCU_SELECT_ONLY)
  endif()

  message(STATUS "[ GEN PreProject ] ESP32 target — host compiler seeding skipped (ESP-IDF toolchain).")
  unset(_GEN_PRE_ESP32_TOOLCHAIN)
  unset(_GEN_PRE_USE_CLANG_EXTCFG)
  unset(_GEN_PRE_WANT_CLANG)
  unset(_GEN_PRE_COMPILER_ALREADY_SET)
  unset(_GEN_PRE_IS_ANDROID)
  return()
endif()


if(_GEN_PRE_COMPILER_ALREADY_SET)
  message(STATUS "[ GEN PreProject ] Compiler already set (C=${CMAKE_C_COMPILER}, CXX=${CMAKE_CXX_COMPILER}) — seeding skipped.")
  unset(_GEN_PRE_USE_CLANG_EXTCFG)
  unset(_GEN_PRE_WANT_CLANG)
  unset(_GEN_PRE_COMPILER_ALREADY_SET)
  unset(_GEN_PRE_IS_ANDROID)
  return()
endif()


if(NOT _GEN_PRE_WANT_CLANG)
  message(STATUS "[ GEN PreProject ] Clang seeding disabled (NOTCLANG or USE_CLANG_COMPILER_FEATURE OFF).")
  unset(_GEN_PRE_USE_CLANG_EXTCFG)
  unset(_GEN_PRE_WANT_CLANG)
  unset(_GEN_PRE_COMPILER_ALREADY_SET)
  unset(_GEN_PRE_IS_ANDROID)
  return()
endif()


# --------------------------------------------------------------------
# Windows host: clang-cl + INTEL32/64 INIT flags
# --------------------------------------------------------------------

if(WIN32)

  find_program(_GEN_PRE_CLANG_CL NAMES clang-cl)
  if(NOT _GEN_PRE_CLANG_CL)
    message(WARNING "[ GEN PreProject ] clang-cl not found in PATH — project() will keep the default MSVC toolchain.")
  else()
    set(CMAKE_C_COMPILER   "${_GEN_PRE_CLANG_CL}" CACHE FILEPATH "C compiler" FORCE)
    set(CMAKE_CXX_COMPILER "${_GEN_PRE_CLANG_CL}" CACHE FILEPATH "CXX compiler" FORCE)

    if("${TARGET}" STREQUAL "INTEL32")
      set(CMAKE_C_FLAGS_INIT               "/clang:-m32 /DNOMINMAX" CACHE STRING "" FORCE)
      set(CMAKE_CXX_FLAGS_INIT             "/clang:-m32 /DNOMINMAX" CACHE STRING "" FORCE)
      set(CMAKE_EXE_LINKER_FLAGS_INIT      "/MACHINE:X86"          CACHE STRING "" FORCE)
      set(CMAKE_SHARED_LINKER_FLAGS_INIT   "/MACHINE:X86"          CACHE STRING "" FORCE)
      set(CMAKE_MODULE_LINKER_FLAGS_INIT   "/MACHINE:X86"          CACHE STRING "" FORCE)
    elseif("${TARGET}" STREQUAL "INTEL64")
      set(CMAKE_C_FLAGS_INIT               "/clang:-m64 /DNOMINMAX" CACHE STRING "" FORCE)
      set(CMAKE_CXX_FLAGS_INIT             "/clang:-m64 /DNOMINMAX" CACHE STRING "" FORCE)
      set(CMAKE_EXE_LINKER_FLAGS_INIT      "/MACHINE:X64"          CACHE STRING "" FORCE)
      set(CMAKE_SHARED_LINKER_FLAGS_INIT   "/MACHINE:X64"          CACHE STRING "" FORCE)
      set(CMAKE_MODULE_LINKER_FLAGS_INIT   "/MACHINE:X64"          CACHE STRING "" FORCE)
    endif()

    message(STATUS "[ GEN PreProject ] Windows seeded clang-cl (${_GEN_PRE_CLANG_CL}) for TARGET=${TARGET}")
  endif()

  unset(_GEN_PRE_CLANG_CL CACHE)
  unset(_GEN_PRE_USE_CLANG_EXTCFG)
  unset(_GEN_PRE_WANT_CLANG)
  unset(_GEN_PRE_COMPILER_ALREADY_SET)
  unset(_GEN_PRE_IS_ANDROID)
  return()

endif()


# --------------------------------------------------------------------
# Linux (and other UNIX hosts): clang / clang++ (+ cross --target hints)
# Cross sysroot / -L paths remain in GEN_Main_Compiler_Linux.cmake after project().
# --------------------------------------------------------------------

if(UNIX AND NOT APPLE)

  find_program(_GEN_PRE_CLANG   NAMES clang)
  find_program(_GEN_PRE_CLANGXX NAMES clang++)
  if(NOT _GEN_PRE_CLANG OR NOT _GEN_PRE_CLANGXX)
    message(WARNING "[ GEN PreProject ] clang/clang++ not found in PATH — project() will keep the default host toolchain.")
  else()
    set(CMAKE_C_COMPILER   "${_GEN_PRE_CLANG}"   CACHE FILEPATH "C compiler" FORCE)
    set(CMAKE_CXX_COMPILER "${_GEN_PRE_CLANGXX}" CACHE FILEPATH "CXX compiler" FORCE)

    if("${TARGET}" STREQUAL "ARM32" OR "${TARGET}" STREQUAL "ARM" OR "${TARGET}" STREQUAL "RPI32")
      set(CMAKE_C_COMPILER_TARGET   "arm-linux-gnueabihf" CACHE STRING "" FORCE)
      set(CMAKE_CXX_COMPILER_TARGET "arm-linux-gnueabihf" CACHE STRING "" FORCE)
      set(CMAKE_C_FLAGS_INIT   "--target=arm-linux-gnueabihf -mfpu=neon" CACHE STRING "" FORCE)
      set(CMAKE_CXX_FLAGS_INIT "--target=arm-linux-gnueabihf -mfpu=neon" CACHE STRING "" FORCE)
    elseif("${TARGET}" STREQUAL "ARM64" OR "${TARGET}" STREQUAL "RPI64")
      set(CMAKE_C_COMPILER_TARGET   "aarch64-linux-gnu" CACHE STRING "" FORCE)
      set(CMAKE_CXX_COMPILER_TARGET "aarch64-linux-gnu" CACHE STRING "" FORCE)
      set(CMAKE_C_FLAGS_INIT   "--target=aarch64-linux-gnu" CACHE STRING "" FORCE)
      set(CMAKE_CXX_FLAGS_INIT "--target=aarch64-linux-gnu" CACHE STRING "" FORCE)
    endif()

    message(STATUS "[ GEN PreProject ] Linux seeded clang (${_GEN_PRE_CLANG}) for TARGET=${TARGET}")
  endif()

  unset(_GEN_PRE_CLANG CACHE)
  unset(_GEN_PRE_CLANGXX CACHE)
  unset(_GEN_PRE_USE_CLANG_EXTCFG)
  unset(_GEN_PRE_WANT_CLANG)
  unset(_GEN_PRE_COMPILER_ALREADY_SET)
  unset(_GEN_PRE_IS_ANDROID)
  return()

endif()


message(STATUS "[ GEN PreProject ] No host seeding for this platform (APPLE or unknown). TARGET=${TARGET}")
unset(_GEN_PRE_USE_CLANG_EXTCFG)
unset(_GEN_PRE_WANT_CLANG)
unset(_GEN_PRE_COMPILER_ALREADY_SET)
unset(_GEN_PRE_IS_ANDROID)
