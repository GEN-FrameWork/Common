# --------------------------------------------------------------------
# GEN_Main_ESP32_IDFRun.cmake
# Main: runs the external ESP-IDF build for ESP32
#
# Invoked at build time with cmake -P.
#   GEN_ESP32_IDF_STEP=LIBRARIES  builds the ESP-IDF components
#   GEN_ESP32_IDF_STEP=LINK       links the ELF and generates the image
#   GEN_ESP32_IDF_STEP=TOOL       runs a flash target of ESP-IDF
# The output of LIBRARIES and LINK is kept in a log and shown on failure.
# --------------------------------------------------------------------

cmake_minimum_required(VERSION 3.22)

include("${GEN_ESP32_IDF_SETTINGS}")
include("${GEN_ESP32_SUBPROJECT_ENV}")

set(_GEN_ESP32_CONFIG_ARGS "")
if(GEN_ESP32_CONFIG)
  set(_GEN_ESP32_CONFIG_ARGS --config "${GEN_ESP32_CONFIG}")
endif()

if(GEN_ESP32_IDF_STEP STREQUAL "TOOL")

  execute_process(COMMAND "${CMAKE_COMMAND}" --build "${GEN_ESP32_IDF_BUILD_DIR}" ${_GEN_ESP32_CONFIG_ARGS} --target ${GEN_ESP32_IDF_TARGET_NAME}
                  RESULT_VARIABLE _GEN_ESP32_RESULT)
  if(NOT _GEN_ESP32_RESULT EQUAL 0)
    message(FATAL_ERROR "[ GEN ESP32 ] ${GEN_ESP32_IDF_TARGET_NAME} failed.")
  endif()
  return()

endif()

if(GEN_ESP32_IDF_STEP STREQUAL "LIBRARIES")
  set(_GEN_ESP32_TARGET_ARGS --target gen_esp32_idf_libraries)
  set(_GEN_ESP32_LOG "${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_build.log")
elseif(GEN_ESP32_IDF_STEP STREQUAL "LINK")
  set(_GEN_ESP32_TARGET_ARGS "")
  set(_GEN_ESP32_LOG "${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_link.log")
  file(TOUCH "${GEN_ESP32_LINK_STAMP}")
else()
  message(FATAL_ERROR "[ GEN ESP32 ] Unknown ESP-IDF step ${GEN_ESP32_IDF_STEP}.")
endif()

execute_process(COMMAND "${CMAKE_COMMAND}" --build "${GEN_ESP32_IDF_BUILD_DIR}" ${_GEN_ESP32_CONFIG_ARGS} ${_GEN_ESP32_TARGET_ARGS}
                OUTPUT_FILE "${_GEN_ESP32_LOG}"
                ERROR_FILE  "${_GEN_ESP32_LOG}"
                RESULT_VARIABLE _GEN_ESP32_RESULT)

if(NOT _GEN_ESP32_RESULT EQUAL 0)
  file(READ "${_GEN_ESP32_LOG}" _GEN_ESP32_LOG_TEXT)
  message("${_GEN_ESP32_LOG_TEXT}")
  message(FATAL_ERROR "[ GEN ESP32 ] ESP-IDF build failed. Log: ${_GEN_ESP32_LOG}")
endif()

if(GEN_ESP32_IDF_STEP STREQUAL "LINK" AND GEN_ESP32_PROJECT_BIN)
  file(COPY_FILE "${GEN_ESP32_IDF_BUILD_DIR}/${GEN_ESP32_PROJECT_BIN}" "${GEN_ESP32_OUTPUT_DIR}/${GEN_ESP32_PROJECT_BIN}" ONLY_IF_DIFFERENT)
endif()
