# --------------------------------------------------------------------
# GEN_Main_ESP32_IDFProject.cmake
# Main: external ESP-IDF project for ESP32
#
# Body of the ESP-IDF project that GEN_Main_ESP32_IDF.cmake configures in
# <build>/esp-idf-build. It processes the ESP-IDF components selected by
# the GEN features and owns the executable that links the GEN objects.
# --------------------------------------------------------------------

set(IDF_TOOLS_PATH "${GEN_ESP32_TOOLS_PATH}")

include("${IDF_PATH}/tools/cmake/idf.cmake")

idf_build_set_property(IDF_COMPONENT_MANAGER 0)
# -C only runs on the first configure; the cached hook also covers later reconfigures.
idf_build_set_property(EXTRA_CMAKE_ARGS "-C${GEN_ESP32_SUBPROJECT_ENV};-DCMAKE_PROJECT_INCLUDE_BEFORE=${GEN_ESP32_SUBPROJECT_ENV}")

set(PROJECT_SOURCE_DIR "${GEN_ESP32_PROJECT_DIR}")

idf_build_process(${IDF_TARGET}
                  PROJECT_DIR        ${GEN_ESP32_PROJECT_DIR}
                  PROJECT_NAME       ${CMAKE_PROJECT_NAME}
                  BUILD_DIR          ${CMAKE_BINARY_DIR}
                  SDKCONFIG          ${GEN_ESP32_SDKCONFIG}
                  SDKCONFIG_DEFAULTS ${GEN_ESP32_SDKCONFIG_DEFAULTS}
                  COMPONENTS         ${GEN_ESP32_COMPONENTS})

idf_build_get_property(_GEN_ESP32_BUILD_COMPONENTS BUILD_COMPONENTS)
foreach(_GEN_ESP32_EXCLUDED fatfs spiffs)
  if(_GEN_ESP32_EXCLUDED IN_LIST _GEN_ESP32_BUILD_COMPONENTS)
    message(FATAL_ERROR "[ GEN ESP32 ] ESP-IDF component ${_GEN_ESP32_EXCLUDED} was pulled into the build. GEN keeps its own FatFs.")
  endif()
endforeach()

# --------------------------------------------------------------------
# Executable that links the GEN objects

if(GEN_ESP32_LINKER_LANGUAGE STREQUAL "C")
  set(_GEN_ESP32_PLACEHOLDER "${CMAKE_BINARY_DIR}/gen_esp32_placeholder.c")
else()
  set(_GEN_ESP32_PLACEHOLDER "${CMAKE_BINARY_DIR}/gen_esp32_placeholder.cpp")
endif()
file(CONFIGURE OUTPUT "${_GEN_ESP32_PLACEHOLDER}" CONTENT "/* The objects come from the GEN project. */\n" @ONLY)

add_executable(${CMAKE_PROJECT_NAME} "${_GEN_ESP32_PLACEHOLDER}")

set_target_properties(${CMAKE_PROJECT_NAME} PROPERTIES
                      SUFFIX                   ".elf"
                      LINKER_LANGUAGE          ${GEN_ESP32_LINKER_LANGUAGE}
                      RUNTIME_OUTPUT_DIRECTORY "${GEN_ESP32_OUTPUT_DIR}")

foreach(_GEN_ESP32_COMPONENT IN LISTS GEN_ESP32_COMPONENTS)
  target_link_libraries(${CMAKE_PROJECT_NAME} PUBLIC idf::${_GEN_ESP32_COMPONENT})
endforeach()

# Private dependencies of the components can carry linker scripts.
idf_build_get_property(_GEN_ESP32_BUILD_ALIASES BUILD_COMPONENT_ALIASES)
foreach(_GEN_ESP32_ALIAS IN LISTS _GEN_ESP32_BUILD_ALIASES)
  target_link_libraries(${CMAKE_PROJECT_NAME} PUBLIC $<LINK_ONLY:${_GEN_ESP32_ALIAS}>)
endforeach()

set_property(TARGET ${CMAKE_PROJECT_NAME} APPEND PROPERTY LINK_OPTIONS
             "@${GEN_ESP32_LINK_FLAGS}" "@${GEN_ESP32_LINK_OBJECTS}" "@${GEN_ESP32_LINK_LIBRARIES}")

idf_build_executable(${CMAKE_PROJECT_NAME})
set_property(TARGET ${CMAKE_PROJECT_NAME} APPEND PROPERTY LINK_DEPENDS "${GEN_ESP32_LINK_STAMP}")

# --------------------------------------------------------------------
# Everything ESP-IDF needs before the GEN sources are compiled

add_custom_target(gen_esp32_idf_libraries)

idf_build_get_property(_GEN_ESP32_COMPONENT_TARGETS __BUILD_COMPONENT_TARGETS)
foreach(_GEN_ESP32_TARGET IN LISTS _GEN_ESP32_COMPONENT_TARGETS)
  __component_get_property(_GEN_ESP32_LIB ${_GEN_ESP32_TARGET} COMPONENT_LIB)
  add_dependencies(gen_esp32_idf_libraries ${_GEN_ESP32_LIB})
endforeach()

foreach(_GEN_ESP32_OWNER ${CMAKE_PROJECT_NAME} __idf_build_target)
  get_target_property(_GEN_ESP32_DEPENDS ${_GEN_ESP32_OWNER} MANUALLY_ADDED_DEPENDENCIES)
  foreach(_GEN_ESP32_DEPEND IN LISTS _GEN_ESP32_DEPENDS)
    if(TARGET ${_GEN_ESP32_DEPEND} AND NOT _GEN_ESP32_DEPEND STREQUAL "__idf_build_target")
      add_dependencies(gen_esp32_idf_libraries ${_GEN_ESP32_DEPEND})
    endif()
  endforeach()
endforeach()

if(TARGET bootloader)
  add_dependencies(gen_esp32_idf_libraries bootloader)
endif()

# --------------------------------------------------------------------
# Export the compile interface used by the GEN executable

foreach(_GEN_ESP32_PROPERTY INCLUDE_DIRECTORIES COMPILE_DEFINITIONS COMPILE_OPTIONS)
  file(GENERATE OUTPUT "${CMAKE_BINARY_DIR}/gen_esp32_${_GEN_ESP32_PROPERTY}.txt"
       CONTENT "$<JOIN:$<TARGET_PROPERTY:${CMAKE_PROJECT_NAME},${_GEN_ESP32_PROPERTY}>,\n>"
       TARGET ${CMAKE_PROJECT_NAME})
endforeach()

idf_build_get_property(_GEN_ESP32_PROJECT_BIN PROJECT_BIN)
idf_build_get_config(_GEN_ESP32_REV_MIN_FULL CONFIG_ESP_REV_MIN_FULL)
file(GENERATE OUTPUT "${CMAKE_BINARY_DIR}/gen_esp32_export.cmake"
     CONTENT "set(GEN_ESP32_REV_MIN_FULL \"${_GEN_ESP32_REV_MIN_FULL}\")\nset(GEN_ESP32_PROJECT_BIN \"${_GEN_ESP32_PROJECT_BIN}\")\n")
