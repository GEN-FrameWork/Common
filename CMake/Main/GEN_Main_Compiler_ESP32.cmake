# --------------------------------------------------------------------
# GEN_Main_Compiler_ESP32.cmake
# Main: ESP32 Compiler
#
# The ESP-IDF toolchain is selected before project() by
# Common/CMake/Toolchains/esp32.toolchain.cmake. This file records
# the embedded compiler options used after GEN has detected TARGET=ESP32
# and prepares the ESP-IDF environment. ESP-IDF itself is processed in
# GEN_Main_CreateProject.cmake, once the GEN features are resolved.
# --------------------------------------------------------------------

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(NOT GEN_ESP32_TOOLCHAIN_PREFIX OR NOT CMAKE_C_COMPILER MATCHES "${GEN_ESP32_TOOLCHAIN_PREFIX}gcc")
  message(FATAL_ERROR
    "[ GEN ESP32 ] Expected the ESP-IDF cross compiler, active compiler is ${CMAKE_C_COMPILER}. "
    "Include GEN_PreProject.cmake before project() so the host ESP-IDF compiler is selected.")
endif()

# --------------------------------------------------------------------
# ESP-IDF root

get_filename_component(_GEN_ESP32_IDF_PATH "${GEN_DIRECTORY}/ThirdPartyLibraries/esp-idf" ABSOLUTE)
set(IDF_PATH "${_GEN_ESP32_IDF_PATH}" CACHE INTERNAL "ESP-IDF root")

if(NOT IS_ABSOLUTE "${IDF_PATH}" OR NOT EXISTS "${IDF_PATH}/tools/cmake/idf.cmake")
  message(FATAL_ERROR "[ GEN ESP32 ] ESP-IDF not found: ${IDF_PATH}")
endif()

set(ENV{IDF_PATH} "${IDF_PATH}")

# --------------------------------------------------------------------
# Check that every ESP-IDF submodule is present

function(GEN_ESP32_CheckSubmodules ROOT_DIR)
  if(NOT EXISTS "${ROOT_DIR}/.gitmodules")
    return()
  endif()
  file(STRINGS "${ROOT_DIR}/.gitmodules" _GEN_ESP32_SUBMODULE_LINES REGEX "^[ \t]*path[ \t]*=")
  foreach(_GEN_ESP32_LINE IN LISTS _GEN_ESP32_SUBMODULE_LINES)
    string(REGEX REPLACE "^[ \t]*path[ \t]*=[ \t]*([^ \t]+).*$" "\\1" _GEN_ESP32_SUBMODULE "${_GEN_ESP32_LINE}")
    file(GLOB _GEN_ESP32_SUBMODULE_FILES "${ROOT_DIR}/${_GEN_ESP32_SUBMODULE}/*")
    if(NOT _GEN_ESP32_SUBMODULE_FILES)
      message(FATAL_ERROR "[ GEN ESP32 ] Missing ESP-IDF submodule: ${ROOT_DIR}/${_GEN_ESP32_SUBMODULE}")
    endif()
    GEN_ESP32_CheckSubmodules("${ROOT_DIR}/${_GEN_ESP32_SUBMODULE}")
  endforeach()
endfunction()

GEN_ESP32_CheckSubmodules("${IDF_PATH}")

# --------------------------------------------------------------------
# Chip and board

include("${GEN_DIRECTORY}/Common/CMake/Main/ESP32/GEN_Main_ESP32_MCU.cmake")

set(IDF_TARGET "${GEN_ESP32_IDF_TARGET}" CACHE STRING "IDF Build Target")
if(NOT "${IDF_TARGET}" STREQUAL "${GEN_ESP32_IDF_TARGET}")
  message(FATAL_ERROR "[ GEN ESP32 ] IDF_TARGET ${IDF_TARGET} does not match ${GEN_ESP32_IDF_TARGET}. Delete ${CMAKE_BINARY_DIR}.")
endif()
set(ENV{IDF_TARGET} "${IDF_TARGET}")

# --------------------------------------------------------------------
# ESP-IDF Python environment

include("${IDF_PATH}/tools/cmake/version.cmake")
set(_GEN_ESP32_IDF_SERIES "${IDF_VERSION_MAJOR}.${IDF_VERSION_MINOR}")

if(CMAKE_HOST_WIN32)
  set(_GEN_ESP32_PYTHON_REL "Scripts/python.exe")
  set(_GEN_ESP32_PATH_SEPARATOR ";")
else()
  set(_GEN_ESP32_PYTHON_REL "bin/python")
  set(_GEN_ESP32_PATH_SEPARATOR ":")
endif()

if(DEFINED ENV{IDF_PYTHON_ENV_PATH} AND EXISTS "$ENV{IDF_PYTHON_ENV_PATH}/${_GEN_ESP32_PYTHON_REL}")
  file(TO_CMAKE_PATH "$ENV{IDF_PYTHON_ENV_PATH}" GEN_ESP32_PYTHON_ENV)
else()
  file(GLOB _GEN_ESP32_PYTHON_ENVS LIST_DIRECTORIES true "${GEN_ESP32_TOOLS_PATH}/python_env/idf${_GEN_ESP32_IDF_SERIES}_py*_env")
  list(SORT _GEN_ESP32_PYTHON_ENVS COMPARE NATURAL ORDER DESCENDING)
  set(GEN_ESP32_PYTHON_ENV "")
  foreach(_GEN_ESP32_ENV IN LISTS _GEN_ESP32_PYTHON_ENVS)
    if(EXISTS "${_GEN_ESP32_ENV}/${_GEN_ESP32_PYTHON_REL}")
      set(GEN_ESP32_PYTHON_ENV "${_GEN_ESP32_ENV}")
      break()
    endif()
  endforeach()
endif()

if(NOT GEN_ESP32_PYTHON_ENV)
  message(FATAL_ERROR
    "[ GEN ESP32 ] ESP-IDF ${_GEN_ESP32_IDF_SERIES} Python environment not found in ${GEN_ESP32_TOOLS_PATH}/python_env. "
    "Run INSTALL ESP_IDF_TOOLCHAIN from Common/Scripts/install.")
endif()

set(PYTHON "${GEN_ESP32_PYTHON_ENV}/${_GEN_ESP32_PYTHON_REL}" CACHE FILEPATH "ESP-IDF Python interpreter" FORCE)
set(IDF_TOOLS_PATH "${GEN_ESP32_TOOLS_PATH}")
set(ENV{IDF_PYTHON_ENV_PATH} "${GEN_ESP32_PYTHON_ENV}")
set(ENV{ESP_IDF_VERSION} "${_GEN_ESP32_IDF_SERIES}")
set(ENV{IDF_COMPONENT_MANAGER} "0")
set(ENV{PYTHONDONTWRITEBYTECODE} "1")

get_filename_component(_GEN_ESP32_PYTHON_BIN "${PYTHON}" DIRECTORY)
file(TO_NATIVE_PATH "${_GEN_ESP32_PYTHON_BIN}" _GEN_ESP32_PYTHON_BIN)
file(TO_NATIVE_PATH "${GEN_ESP32_TOOLCHAIN_BIN}" _GEN_ESP32_NATIVE_BIN)
set(GEN_ESP32_PATH_PREFIX "${_GEN_ESP32_NATIVE_BIN}${_GEN_ESP32_PATH_SEPARATOR}${_GEN_ESP32_PYTHON_BIN}")
set(ENV{PATH} "${GEN_ESP32_PATH_PREFIX}${_GEN_ESP32_PATH_SEPARATOR}$ENV{PATH}")

if(NOT DEFINED ENV{ESP_ROM_ELF_DIR})
  file(GLOB _GEN_ESP32_ROM_DIRS LIST_DIRECTORIES true "${GEN_ESP32_TOOLS_PATH}/tools/esp-rom-elfs/*")
  if(_GEN_ESP32_ROM_DIRS)
    list(SORT _GEN_ESP32_ROM_DIRS ORDER DESCENDING)
    list(GET _GEN_ESP32_ROM_DIRS 0 _GEN_ESP32_ROM_DIR)
    set(ENV{ESP_ROM_ELF_DIR} "${_GEN_ESP32_ROM_DIR}/")
  endif()
endif()

# --------------------------------------------------------------------
# Forward the same environment to the ESP-IDF subprojects (bootloader),
# which are configured later during the build.

set(GEN_ESP32_SUBPROJECT_ENV "${CMAKE_BINARY_DIR}/gen_esp32_subproject_env.cmake")
string(CONCAT _GEN_ESP32_SUBPROJECT_TEXT
  "set(ENV{IDF_PATH} [==[${IDF_PATH}]==])\n"
  "set(ENV{IDF_TARGET} [==[${IDF_TARGET}]==])\n"
  "set(ENV{IDF_TOOLS_PATH} [==[${GEN_ESP32_TOOLS_PATH}]==])\n"
  "set(ENV{IDF_PYTHON_ENV_PATH} [==[${GEN_ESP32_PYTHON_ENV}]==])\n"
  "set(ENV{ESP_IDF_VERSION} [==[${_GEN_ESP32_IDF_SERIES}]==])\n"
  "set(ENV{ESP_ROM_ELF_DIR} [==[$ENV{ESP_ROM_ELF_DIR}]==])\n"
  "set(ENV{IDF_COMPONENT_MANAGER} 0)\n"
  "set(ENV{PYTHONDONTWRITEBYTECODE} 1)\n"
  "set(_GEN_ESP32_PATH_PREFIX [==[${GEN_ESP32_PATH_PREFIX}${_GEN_ESP32_PATH_SEPARATOR}]==])\n"
  "set(ENV{PATH} \"\${_GEN_ESP32_PATH_PREFIX}\$ENV{PATH}\")\n"
  "unset(_GEN_ESP32_PATH_PREFIX)\n"
  "if(COMMAND idf_build_set_property)\n"
  "  idf_build_set_property(IDF_COMPONENT_MANAGER 0)\n"
  "endif()\n")
file(CONFIGURE OUTPUT "${GEN_ESP32_SUBPROJECT_ENV}" CONTENT "${_GEN_ESP32_SUBPROJECT_TEXT}" @ONLY)

# --------------------------------------------------------------------
# Compiler options for the GEN executable only

set(GEN_ESP32_C_STANDARD   11)
set(GEN_ESP32_CXX_STANDARD 17)

message(STATUS "[ GEN ESP32 compiler: ${CMAKE_C_COMPILER} ]")
message(STATUS "[ GEN ESP32 ESP-IDF: ${IDF_PATH} (${IDF_TARGET}) ]")
message(STATUS "[ GEN ESP32 Python: ${PYTHON} ]")

unset(_GEN_ESP32_IDF_PATH)
unset(_GEN_ESP32_IDF_SERIES)
unset(_GEN_ESP32_PYTHON_REL)
unset(_GEN_ESP32_PATH_SEPARATOR)
unset(_GEN_ESP32_PYTHON_ENVS)
unset(_GEN_ESP32_PYTHON_BIN)
unset(_GEN_ESP32_NATIVE_BIN)
unset(_GEN_ESP32_ROM_DIRS)
unset(_GEN_ESP32_ROM_DIR)
unset(_GEN_ESP32_SUBPROJECT_TEXT)
