# --------------------------------------------------------------------
# GEN_Main_ESP32_Flash.cmake
# Main: ESP32 flash targets
#
# Included by GEN_Main_CreateProject.cmake after GEN_Main_ESP32_IDF.cmake.
# flash and erase_flash run the ESP-IDF esptool_py targets of the external
# ESP-IDF build. The serial port is chosen with the ESPPORT environment
# variable.
#   cmake --build <dir> --target flash
#   cmake --build <dir> --target erase_flash
#   cmake --build <dir> --target monitor
# --------------------------------------------------------------------

add_custom_target(flash
                  COMMAND ${GEN_ESP32_IDF_RUN_COMMAND} -DGEN_ESP32_IDF_STEP=TOOL -DGEN_ESP32_IDF_TARGET_NAME=flash -P "${GEN_ESP32_IDF_RUN_SCRIPT}"
                  DEPENDS ${CMAKE_PROJECT_NAME}
                  COMMENT "[ GEN ESP32 ] Flashing ${CMAKE_PROJECT_NAME}"
                  USES_TERMINAL
                  VERBATIM)

add_custom_target(erase_flash
                  COMMAND ${GEN_ESP32_IDF_RUN_COMMAND} -DGEN_ESP32_IDF_STEP=TOOL -DGEN_ESP32_IDF_TARGET_NAME=erase-flash -P "${GEN_ESP32_IDF_RUN_SCRIPT}"
                  COMMENT "[ GEN ESP32 ] Erasing flash"
                  USES_TERMINAL
                  VERBATIM)

# ESP-IDF 6.1 passes the monitor command as a single argument, so it
# never starts. Run the monitor through the same esptool_py runner.
set(_GEN_ESP32_ESPTOOL_DIR "${IDF_PATH}/components/esptool_py")

set(_GEN_ESP32_MONITOR_ARGS --toolchain-prefix ${GEN_ESP32_TOOLCHAIN_PREFIX}
                            --target ${IDF_TARGET}
                            --revision ${GEN_ESP32_REV_MIN_FULL}
                            ${CMAKE_CURRENT_BINARY_DIR}/${CMAKE_PROJECT_NAME}.elf)

# Restore the ESP-IDF environment before starting the monitor.
file(CONFIGURE OUTPUT "${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_monitor.cmake"
     CONTENT "include([==[${GEN_ESP32_SUBPROJECT_ENV}]==])\ninclude([==[${_GEN_ESP32_ESPTOOL_DIR}/run_serial_tool.cmake]==])\n"
     @ONLY)

add_custom_target(monitor
                  COMMAND ${CMAKE_COMMAND}
                          -D "IDF_PATH=${IDF_PATH}"
                          -D "SERIAL_TOOL=${PYTHON};-m;esp_idf_monitor"
                          -D "SERIAL_TOOL_ARGS=${_GEN_ESP32_MONITOR_ARGS}"
                          -D "WORKING_DIRECTORY=${GEN_ESP32_IDF_BUILD_DIR}"
                          -P "${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_monitor.cmake"
                  COMMENT "[ GEN ESP32 ] Starting monitor"
                  USES_TERMINAL
                  VERBATIM)

unset(_GEN_ESP32_ESPTOOL_DIR)
unset(_GEN_ESP32_MONITOR_ARGS)
