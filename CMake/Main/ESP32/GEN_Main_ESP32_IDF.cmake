# --------------------------------------------------------------------
# GEN_Main_ESP32_IDF.cmake
# Main: external ESP-IDF build for ESP32
#
# Included by GEN_Main_CreateProject.cmake. ESP-IDF is configured in a
# separate CMake project under <build>/esp-idf-build, so its components
# and utility targets stay out of the GEN project. The GEN executable
# receives the compile interface of the selected components, and its
# link step is run by that ESP-IDF project.
# --------------------------------------------------------------------

set(GEN_ESP32_IDF_BUILD_DIR "${CMAKE_BINARY_DIR}/esp-idf-build")
set(_GEN_ESP32_IDF_SOURCE_DIR "${GEN_ESP32_IDF_BUILD_DIR}/gen_project")
set(_GEN_ESP32_IDF_SETTINGS "${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_idf.cmake")
set(_GEN_ESP32_IDF_PROJECT "${GEN_DIRECTORY}/Common/CMake/Main/ESP32/GEN_Main_ESP32_IDFProject.cmake")
set(_GEN_ESP32_IDF_RUN "${GEN_DIRECTORY}/Common/CMake/Main/ESP32/GEN_Main_ESP32_IDFRun.cmake")

set(GEN_ESP32_LINK_FLAGS     "${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_link_flags.rsp")
set(GEN_ESP32_LINK_OBJECTS   "${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_link_objects.rsp")
set(GEN_ESP32_LINK_LIBRARIES "${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_link_libraries.rsp")
set(GEN_ESP32_LINK_STAMP     "${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_link.stamp")

# A family without a GEN board links only the generated HAL main.
# Application and FatFs sources need a board port.
if(GEN_ESP32_HAL_ONLY)
  set(GEN_SOURCES_MODULES_LIST "${GEN_ESP32_HAL_MAIN}")
endif()

# --------------------------------------------------------------------
# Linker language of the GEN sources

set(_GEN_ESP32_LINKER_LANGUAGE C)
foreach(_GEN_ESP32_SOURCE IN LISTS GEN_SOURCES_MODULES_LIST)
  if(_GEN_ESP32_SOURCE MATCHES "\\.(cpp|cc|cxx|CPP|C)$")
    set(_GEN_ESP32_LINKER_LANGUAGE CXX)
    break()
  endif()
endforeach()

# --------------------------------------------------------------------
# Settings shared with the ESP-IDF project

string(CONCAT _GEN_ESP32_SETTINGS_TEXT
  "set(GEN_ESP32_PROJECT_NAME [==[${CMAKE_PROJECT_NAME}]==])\n"
  "set(GEN_ESP32_PROJECT_DIR [==[${CMAKE_SOURCE_DIR}]==])\n"
  "set(GEN_ESP32_OUTPUT_DIR [==[${CMAKE_CURRENT_BINARY_DIR}]==])\n"
  "set(GEN_ESP32_IDF_BUILD_DIR [==[${GEN_ESP32_IDF_BUILD_DIR}]==])\n"
  "set(GEN_ESP32_SUBPROJECT_ENV [==[${GEN_ESP32_SUBPROJECT_ENV}]==])\n"
  "set(GEN_ESP32_TOOLS_PATH [==[${GEN_ESP32_TOOLS_PATH}]==])\n"
  "set(GEN_ESP32_SDKCONFIG [==[${GEN_ESP32_SDKCONFIG}]==])\n"
  "set(GEN_ESP32_SDKCONFIG_DEFAULTS [==[${GEN_ESP32_SDKCONFIG_DEFAULTS}]==])\n"
  "set(GEN_ESP32_COMPONENTS [==[${GEN_ESP32_COMPONENTS}]==])\n"
  "set(GEN_ESP32_LINKER_LANGUAGE [==[${_GEN_ESP32_LINKER_LANGUAGE}]==])\n"
  "set(GEN_ESP32_LINK_FLAGS [==[${GEN_ESP32_LINK_FLAGS}]==])\n"
  "set(GEN_ESP32_LINK_OBJECTS [==[${GEN_ESP32_LINK_OBJECTS}]==])\n"
  "set(GEN_ESP32_LINK_LIBRARIES [==[${GEN_ESP32_LINK_LIBRARIES}]==])\n"
  "set(GEN_ESP32_LINK_STAMP [==[${GEN_ESP32_LINK_STAMP}]==])\n")
file(CONFIGURE OUTPUT "${_GEN_ESP32_IDF_SETTINGS}" CONTENT "${_GEN_ESP32_SETTINGS_TEXT}" @ONLY)

file(CONFIGURE OUTPUT "${_GEN_ESP32_IDF_SOURCE_DIR}/CMakeLists.txt"
     CONTENT "cmake_minimum_required(VERSION ${CMAKE_MINIMUM_REQUIRED_VERSION})\ninclude([==[${_GEN_ESP32_IDF_SETTINGS}]==])\ninclude([==[${GEN_ESP32_SUBPROJECT_ENV}]==])\nproject(${CMAKE_PROJECT_NAME})\ninclude([==[${_GEN_ESP32_IDF_PROJECT}]==])\n"
     @ONLY)

if(NOT EXISTS "${GEN_ESP32_LINK_STAMP}")
  file(TOUCH "${GEN_ESP32_LINK_STAMP}")
endif()

# --------------------------------------------------------------------
# Configure the ESP-IDF project

set(_GEN_ESP32_IDF_ARGS -G "${CMAKE_GENERATOR}"
                        -S "${_GEN_ESP32_IDF_SOURCE_DIR}"
                        -B "${GEN_ESP32_IDF_BUILD_DIR}"
                        "-DCMAKE_MAKE_PROGRAM=${CMAKE_MAKE_PROGRAM}"
                        "-DCMAKE_TOOLCHAIN_FILE=${CMAKE_TOOLCHAIN_FILE}"
                        "-DGEN_ESP32_IDF_TARGET=${GEN_ESP32_IDF_TARGET}"
                        "-DIDF_PATH=${IDF_PATH}"
                        "-DIDF_TARGET=${IDF_TARGET}"
                        "-DPYTHON=${PYTHON}")
if(GEN_ESP32_TOOLCHAIN_ROOT)
  list(APPEND _GEN_ESP32_IDF_ARGS "-DGEN_ESP32_TOOLCHAIN_ROOT=${GEN_ESP32_TOOLCHAIN_ROOT}")
endif()

message(STATUS "[ GEN ESP32 ] Configuring ESP-IDF in ${GEN_ESP32_IDF_BUILD_DIR}")

set(_GEN_ESP32_IDF_LOG "${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_configure.log")
execute_process(COMMAND "${CMAKE_COMMAND}" ${_GEN_ESP32_IDF_ARGS}
                OUTPUT_FILE "${_GEN_ESP32_IDF_LOG}"
                ERROR_FILE  "${_GEN_ESP32_IDF_LOG}"
                RESULT_VARIABLE _GEN_ESP32_IDF_RESULT)
if(NOT _GEN_ESP32_IDF_RESULT EQUAL 0)
  file(READ "${_GEN_ESP32_IDF_LOG}" _GEN_ESP32_IDF_LOG_TEXT)
  message("${_GEN_ESP32_IDF_LOG_TEXT}")
  message(FATAL_ERROR "[ GEN ESP32 ] ESP-IDF configuration failed. Log: ${_GEN_ESP32_IDF_LOG}")
endif()

include("${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_export.cmake")

# The GEN sources use the toolchain flags resolved by ESP-IDF.
foreach(_GEN_ESP32_FLAGS cflags cxxflags asmflags ldflags)
  file(COPY_FILE "${GEN_ESP32_IDF_BUILD_DIR}/toolchain/${_GEN_ESP32_FLAGS}" "${IDF_TOOLCHAIN_BUILD_DIR}/${_GEN_ESP32_FLAGS}" ONLY_IF_DIFFERENT)
endforeach()

set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS
             "${_GEN_ESP32_IDF_PROJECT}" "${GEN_ESP32_SDKCONFIG}" "${GEN_ESP32_BOARD_PARTITIONS}")

# --------------------------------------------------------------------
# Build-time commands

set(GEN_ESP32_IDF_RUN_SETTINGS "${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_idf_run.cmake")
file(CONFIGURE OUTPUT "${GEN_ESP32_IDF_RUN_SETTINGS}"
     CONTENT "include([==[${_GEN_ESP32_IDF_SETTINGS}]==])\nset(GEN_ESP32_PROJECT_BIN [==[${GEN_ESP32_PROJECT_BIN}]==])\n"
     @ONLY)

set(GEN_ESP32_IDF_RUN_COMMAND "${CMAKE_COMMAND}" "-DGEN_ESP32_IDF_SETTINGS=${GEN_ESP32_IDF_RUN_SETTINGS}")
set(GEN_ESP32_IDF_RUN_SCRIPT "${_GEN_ESP32_IDF_RUN}")

# --------------------------------------------------------------------
# GEN executable

add_executable(${CMAKE_PROJECT_NAME} ${GEN_SOURCES_MODULES_LIST})

set_target_properties(${CMAKE_PROJECT_NAME} PROPERTIES
                      SUFFIX                ".elf"
                      C_STANDARD            ${GEN_ESP32_C_STANDARD}
                      C_STANDARD_REQUIRED   ON
                      CXX_STANDARD          ${GEN_ESP32_CXX_STANDARD}
                      CXX_STANDARD_REQUIRED ON)

target_compile_options(${CMAKE_PROJECT_NAME} PRIVATE
                       -ffunction-sections
                       -fdata-sections
                       -fno-jump-tables
                       -fno-tree-switch-conversion
                       $<$<COMPILE_LANGUAGE:CXX>:-fno-exceptions>)
if(NOT GEN_ESP32_CXX_RTTI)
  target_compile_options(${CMAKE_PROJECT_NAME} PRIVATE $<$<COMPILE_LANGUAGE:CXX>:-fno-rtti>)
endif()

# --------------------------------------------------------------------
# Compile interface of the ESP-IDF components

foreach(_GEN_ESP32_PROPERTY INCLUDE_DIRECTORIES COMPILE_DEFINITIONS COMPILE_OPTIONS)
  file(STRINGS "${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_${_GEN_ESP32_PROPERTY}.txt" _GEN_ESP32_VALUES)
  if(_GEN_ESP32_VALUES)
    list(REMOVE_DUPLICATES _GEN_ESP32_VALUES)
    set_property(TARGET ${CMAKE_PROJECT_NAME} APPEND PROPERTY ${_GEN_ESP32_PROPERTY} ${_GEN_ESP32_VALUES})
  endif()
endforeach()

# --------------------------------------------------------------------
# Build ESP-IDF before compiling the GEN sources

set(_GEN_ESP32_IDF_STEP "${GEN_ESP32_IDF_BUILD_DIR}/gen_esp32_libraries.step")
add_custom_command(OUTPUT "${_GEN_ESP32_IDF_STEP}"
                   COMMAND ${GEN_ESP32_IDF_RUN_COMMAND} -DGEN_ESP32_IDF_STEP=LIBRARIES -P "${GEN_ESP32_IDF_RUN_SCRIPT}"
                   COMMENT "[ GEN ESP32 ] Building ESP-IDF"
                   VERBATIM)
set_source_files_properties("${_GEN_ESP32_IDF_STEP}" PROPERTIES SYMBOLIC TRUE HEADER_ONLY TRUE)
target_sources(${CMAKE_PROJECT_NAME} PRIVATE "${_GEN_ESP32_IDF_STEP}")

# --------------------------------------------------------------------
# Link through the ESP-IDF project

file(GENERATE OUTPUT "${GEN_ESP32_LINK_OBJECTS}"
     CONTENT "\"$<JOIN:$<TARGET_OBJECTS:${CMAKE_PROJECT_NAME}>,\"\n\">\"\n")

string(TOUPPER "${CMAKE_BUILD_TYPE}" _GEN_ESP32_BUILD_TYPE)
set(_GEN_ESP32_GEN_FLAGS "${CMAKE_${_GEN_ESP32_LINKER_LANGUAGE}_FLAGS}")
string(REPLACE "$CACHE{CMAKE_${_GEN_ESP32_LINKER_LANGUAGE}_FLAGS}" "" _GEN_ESP32_GEN_FLAGS "${_GEN_ESP32_GEN_FLAGS}")
string(APPEND _GEN_ESP32_GEN_FLAGS " ${CMAKE_${_GEN_ESP32_LINKER_LANGUAGE}_FLAGS_${_GEN_ESP32_BUILD_TYPE}}")
set(_GEN_ESP32_GEN_LINK_FLAGS "${CMAKE_EXE_LINKER_FLAGS}")
string(REPLACE "$CACHE{CMAKE_EXE_LINKER_FLAGS}" "" _GEN_ESP32_GEN_LINK_FLAGS "${_GEN_ESP32_GEN_LINK_FLAGS}")
string(APPEND _GEN_ESP32_GEN_FLAGS " ${_GEN_ESP32_GEN_LINK_FLAGS} ${CMAKE_EXE_LINKER_FLAGS_${_GEN_ESP32_BUILD_TYPE}}")

set(GEN_ESP32_GEN_FLAGS "${_GEN_ESP32_GEN_FLAGS}")

function(GEN_ESP32_ExportLinkLibraries)
  set(_GEN_ESP32_FLAGS_TEXT "${GEN_ESP32_GEN_FLAGS}\n$<JOIN:$<TARGET_PROPERTY:${CMAKE_PROJECT_NAME},LINK_OPTIONS>,\n>\n")
  get_target_property(_GEN_ESP32_DIRS ${CMAKE_PROJECT_NAME} LINK_DIRECTORIES)
  if(_GEN_ESP32_DIRS)
    foreach(_GEN_ESP32_DIR IN LISTS _GEN_ESP32_DIRS)
      string(APPEND _GEN_ESP32_FLAGS_TEXT "\"-L${_GEN_ESP32_DIR}\"\n")
    endforeach()
  endif()
  file(GENERATE OUTPUT "${GEN_ESP32_LINK_FLAGS}" CONTENT "${_GEN_ESP32_FLAGS_TEXT}" TARGET ${CMAKE_PROJECT_NAME})

  get_target_property(_GEN_ESP32_LIBS ${CMAKE_PROJECT_NAME} LINK_LIBRARIES)
  set(_GEN_ESP32_LIBS_TEXT "")
  if(_GEN_ESP32_LIBS)
    foreach(_GEN_ESP32_LIB IN LISTS _GEN_ESP32_LIBS)
      if(TARGET ${_GEN_ESP32_LIB})
        string(APPEND _GEN_ESP32_LIBS_TEXT "\"$<TARGET_LINKER_FILE:${_GEN_ESP32_LIB}>\"\n")
      elseif(_GEN_ESP32_LIB MATCHES "^-" OR IS_ABSOLUTE "${_GEN_ESP32_LIB}")
        string(APPEND _GEN_ESP32_LIBS_TEXT "${_GEN_ESP32_LIB}\n")
      else()
        string(APPEND _GEN_ESP32_LIBS_TEXT "-l${_GEN_ESP32_LIB}\n")
      endif()
    endforeach()
  endif()
  file(GENERATE OUTPUT "${GEN_ESP32_LINK_LIBRARIES}" CONTENT "${_GEN_ESP32_LIBS_TEXT}\n")
endfunction()
cmake_language(DEFER CALL GEN_ESP32_ExportLinkLibraries)

foreach(_GEN_ESP32_LANG C CXX ASM)
  set(CMAKE_${_GEN_ESP32_LANG}_LINK_EXECUTABLE
      "\"${CMAKE_COMMAND}\" \"-DGEN_ESP32_IDF_SETTINGS=${GEN_ESP32_IDF_RUN_SETTINGS}\" -DGEN_ESP32_IDF_STEP=LINK -P \"${GEN_ESP32_IDF_RUN_SCRIPT}\"")
endforeach()

if(GEN_ESP32_PROJECT_BIN)
  set_property(DIRECTORY APPEND PROPERTY ADDITIONAL_CLEAN_FILES "${CMAKE_CURRENT_BINARY_DIR}/${GEN_ESP32_PROJECT_BIN}")
endif()

unset(_GEN_ESP32_IDF_SOURCE_DIR)
unset(_GEN_ESP32_IDF_SETTINGS)
unset(_GEN_ESP32_IDF_PROJECT)
unset(_GEN_ESP32_IDF_RUN)
unset(_GEN_ESP32_LINKER_LANGUAGE)
unset(_GEN_ESP32_SOURCE)
unset(_GEN_ESP32_SETTINGS_TEXT)
unset(_GEN_ESP32_IDF_ARGS)
unset(_GEN_ESP32_IDF_LOG)
unset(_GEN_ESP32_IDF_RESULT)
unset(_GEN_ESP32_FLAGS)
unset(_GEN_ESP32_PROPERTY)
unset(_GEN_ESP32_VALUES)
unset(_GEN_ESP32_IDF_STEP)
unset(_GEN_ESP32_BUILD_TYPE)
unset(_GEN_ESP32_GEN_FLAGS)
unset(_GEN_ESP32_GEN_LINK_FLAGS)
unset(_GEN_ESP32_LANG)
