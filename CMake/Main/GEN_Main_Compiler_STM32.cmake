# --------------------------------------------------------------------
# GEN_Main_Compiler_STM32.cmake
# Main: STM32 Compiler
#
# The Arm GNU toolchain is selected before project() by
# Common/CMake/Toolchains/stm32.toolchain.cmake. This file records
# the embedded compiler options used after GEN has detected TARGET=STM32.
# MCU FEATURE, CPU flags, Cube BSP and linker script are applied here.
# --------------------------------------------------------------------

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(NOT CMAKE_C_COMPILER MATCHES "arm-none-eabi-gcc")
  message(FATAL_ERROR
    "[ GEN STM32 ] Expected arm-none-eabi-gcc, active compiler is ${CMAKE_C_COMPILER}. "
    "Include GEN_PreProject.cmake before project() so the host Arm GNU compiler is selected.")
endif()

get_filename_component(_GEN_STM32_BIN_DIR "${CMAKE_C_COMPILER}" DIRECTORY)

if(NOT CMAKE_OBJCOPY)
  find_program(CMAKE_OBJCOPY NAMES arm-none-eabi-objcopy HINTS "${_GEN_STM32_BIN_DIR}")
endif()
if(NOT CMAKE_OBJDUMP)
  find_program(CMAKE_OBJDUMP NAMES arm-none-eabi-objdump HINTS "${_GEN_STM32_BIN_DIR}")
endif()
if(NOT CMAKE_SIZE)
  find_program(CMAKE_SIZE NAMES arm-none-eabi-size HINTS "${_GEN_STM32_BIN_DIR}")
endif()

add_definitions(-DUSE_HAL_DRIVER)

message(STATUS "[ GEN STM32 compiler: ${CMAKE_C_COMPILER} ]")
message(STATUS "[ GEN STM32 objcopy: ${CMAKE_OBJCOPY} ]")

include("${GEN_DIRECTORY}/Common/CMake/Main/GEN_Main_STM32_MCU.cmake")

unset(_GEN_STM32_BIN_DIR)
