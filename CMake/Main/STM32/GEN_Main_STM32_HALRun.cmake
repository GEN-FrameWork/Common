# --------------------------------------------------------------------
# GEN_Main_STM32_HALRun.cmake
# Main: compiles the STM32 third-party sources
#
# Invoked at build time with cmake -P. The compiler output is kept in a
# log and shown only when a source fails to compile.
# --------------------------------------------------------------------

cmake_minimum_required(VERSION 3.16)

include("${GEN_STM32_HAL_SETTINGS}")

file(STRINGS "${GEN_STM32_HAL_SOURCES}" _GEN_STM32_SOURCES)
file(STRINGS "${GEN_STM32_HAL_OBJECTS}" _GEN_STM32_OBJECTS)
file(STRINGS "${GEN_STM32_HAL_FLAGS}" _GEN_STM32_FLAG_LINES)
file(STRINGS "${GEN_STM32_HAL_DEFINES}" _GEN_STM32_DEFINES)
file(STRINGS "${GEN_STM32_HAL_INCLUDES}" _GEN_STM32_INCLUDES)

set(_GEN_STM32_FLAGS "")
foreach(_GEN_STM32_FLAG_LINE IN LISTS _GEN_STM32_FLAG_LINES)
  separate_arguments(_GEN_STM32_FLAG_PARTS UNIX_COMMAND "${_GEN_STM32_FLAG_LINE}")
  list(APPEND _GEN_STM32_FLAGS ${_GEN_STM32_FLAG_PARTS})
endforeach()

list(LENGTH _GEN_STM32_SOURCES _GEN_STM32_COUNT)
if(_GEN_STM32_COUNT EQUAL 0)
  return()
endif()

set(_GEN_STM32_LOG "")
set(_GEN_STM32_FAILED FALSE)
math(EXPR _GEN_STM32_LAST "${_GEN_STM32_COUNT} - 1")

foreach(_GEN_STM32_INDEX RANGE ${_GEN_STM32_LAST})
  list(GET _GEN_STM32_SOURCES ${_GEN_STM32_INDEX} _GEN_STM32_SOURCE)
  list(GET _GEN_STM32_OBJECTS ${_GEN_STM32_INDEX} _GEN_STM32_OBJECT)

  get_filename_component(_GEN_STM32_OBJECT_DIR "${_GEN_STM32_OBJECT}" DIRECTORY)
  file(MAKE_DIRECTORY "${_GEN_STM32_OBJECT_DIR}")

  set(_GEN_STM32_DEPEND "${_GEN_STM32_OBJECT}.d")
  execute_process(COMMAND "${GEN_STM32_HAL_COMPILER}"
                          ${_GEN_STM32_FLAGS}
                          ${_GEN_STM32_DEFINES}
                          ${_GEN_STM32_INCLUDES}
                          -MD -MT "${_GEN_STM32_OBJECT}" -MF "${_GEN_STM32_DEPEND}"
                          -c "${_GEN_STM32_SOURCE}"
                          -o "${_GEN_STM32_OBJECT}"
                  OUTPUT_VARIABLE _GEN_STM32_OUT
                  ERROR_VARIABLE _GEN_STM32_ERR
                  RESULT_VARIABLE _GEN_STM32_RESULT)

  if(NOT _GEN_STM32_RESULT EQUAL 0)
    set(_GEN_STM32_FAILED TRUE)
    string(APPEND _GEN_STM32_LOG "${_GEN_STM32_SOURCE}\n${_GEN_STM32_OUT}${_GEN_STM32_ERR}\n")
  endif()
endforeach()

file(WRITE "${GEN_STM32_HAL_LOG}" "${_GEN_STM32_LOG}")

if(_GEN_STM32_FAILED)
  message("${_GEN_STM32_LOG}")
  message(FATAL_ERROR "[ GEN STM32 ] HAL build failed. Log: ${GEN_STM32_HAL_LOG}")
endif()
