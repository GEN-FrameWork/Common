# --------------------------------------------------------------------
# GEN_Main_STM32_HALBuild.cmake
# Main: STM32 third-party build step
#
# Included by GEN_Main_CreateProject.cmake after the GEN executable
# exists. Compiles the STM32Cube and FatFs sources and links their
# objects into the executable.
# --------------------------------------------------------------------

set(_GEN_STM32_HAL_OBJECTS "")
set(_GEN_STM32_HAL_DEPENDS ${GEN_STM32_THIRDPARTY_SOURCES})

foreach(_GEN_STM32_SOURCE IN LISTS GEN_STM32_THIRDPARTY_SOURCES)
  get_filename_component(_GEN_STM32_SOURCE_ABS "${_GEN_STM32_SOURCE}" ABSOLUTE)
  file(RELATIVE_PATH _GEN_STM32_SOURCE_REL "${GEN_DIRECTORY}" "${_GEN_STM32_SOURCE_ABS}")
  string(REPLACE "\\" "/" _GEN_STM32_SOURCE_REL "${_GEN_STM32_SOURCE_REL}")
  set(_GEN_STM32_OBJECT "${GEN_STM32_HAL_DIR}/${_GEN_STM32_SOURCE_REL}.obj")
  list(APPEND _GEN_STM32_HAL_OBJECTS "${_GEN_STM32_OBJECT}")
endforeach()

file(GLOB_RECURSE _GEN_STM32_HAL_HEADERS
     "${GEN_DIRECTORY_STM32CUBE_HAL}/Inc/*.h"
     "${GEN_DIRECTORY_STM32CUBE_CMSIS}/Include/*.h"
     "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Include/*.h"
     "${GEN_DIRECTORY_STM32_BSP}/*.h")
if(NOT GEN_STM32_HAL_ONLY)
  file(GLOB_RECURSE _GEN_STM32_FATFS_HEADERS
       "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_FATFS}/*.h")
  list(APPEND _GEN_STM32_HAL_HEADERS ${_GEN_STM32_FATFS_HEADERS})
endif()
if(STM32WB55_FEATURE AND DIO_STREAMUSB_FEATURE)
  file(GLOB_RECURSE _GEN_STM32_USB_HEADERS
       "${GEN_DIRECTORY_STM32CUBE_USBDEV}/*.h"
       "${GEN_DIRECTORY_STM32_BSP_USB}/*.h")
  list(APPEND _GEN_STM32_HAL_HEADERS ${_GEN_STM32_USB_HEADERS})
endif()
list(APPEND _GEN_STM32_HAL_DEPENDS ${_GEN_STM32_HAL_HEADERS})

if(_GEN_STM32_HAL_OBJECTS)
  set_source_files_properties(${_GEN_STM32_HAL_OBJECTS} PROPERTIES EXTERNAL_OBJECT TRUE GENERATED TRUE)
  target_sources(${CMAKE_PROJECT_NAME} PRIVATE ${_GEN_STM32_HAL_OBJECTS})
endif()

string(TOUPPER "${CMAKE_BUILD_TYPE}" _GEN_STM32_BUILD_TYPE)

file(GENERATE OUTPUT "${GEN_STM32_HAL_DIR}/flags.txt"
     CONTENT "-std=gnu11\n$<JOIN:$<TARGET_PROPERTY:${CMAKE_PROJECT_NAME},COMPILE_OPTIONS>,\n>\n${CMAKE_C_FLAGS}\n${CMAKE_C_FLAGS_${_GEN_STM32_BUILD_TYPE}}\n"
     TARGET ${CMAKE_PROJECT_NAME})
file(GENERATE OUTPUT "${GEN_STM32_HAL_DIR}/defines.txt"
     CONTENT "$<$<BOOL:$<TARGET_PROPERTY:${CMAKE_PROJECT_NAME},COMPILE_DEFINITIONS>>:-D$<JOIN:$<TARGET_PROPERTY:${CMAKE_PROJECT_NAME},COMPILE_DEFINITIONS>,\n-D>>\n"
     TARGET ${CMAKE_PROJECT_NAME})
file(GENERATE OUTPUT "${GEN_STM32_HAL_DIR}/includes.txt"
     CONTENT "$<$<BOOL:$<TARGET_PROPERTY:${CMAKE_PROJECT_NAME},INCLUDE_DIRECTORIES>>:-I$<JOIN:$<TARGET_PROPERTY:${CMAKE_PROJECT_NAME},INCLUDE_DIRECTORIES>,\n-I>>\n"
     TARGET ${CMAKE_PROJECT_NAME})

file(WRITE "${GEN_STM32_HAL_DIR}/sources.txt" "")
file(WRITE "${GEN_STM32_HAL_DIR}/objects.txt" "")
foreach(_GEN_STM32_SOURCE IN LISTS GEN_STM32_THIRDPARTY_SOURCES)
  get_filename_component(_GEN_STM32_SOURCE_ABS "${_GEN_STM32_SOURCE}" ABSOLUTE)
  file(APPEND "${GEN_STM32_HAL_DIR}/sources.txt" "${_GEN_STM32_SOURCE_ABS}\n")
endforeach()
foreach(_GEN_STM32_OBJECT IN LISTS _GEN_STM32_HAL_OBJECTS)
  file(APPEND "${GEN_STM32_HAL_DIR}/objects.txt" "${_GEN_STM32_OBJECT}\n")
endforeach()

file(WRITE "${GEN_STM32_HAL_DIR}/settings.cmake"
     "set(GEN_STM32_HAL_COMPILER [==[${CMAKE_C_COMPILER}]==])\n"
     "set(GEN_STM32_HAL_SOURCES [==[${GEN_STM32_HAL_DIR}/sources.txt]==])\n"
     "set(GEN_STM32_HAL_OBJECTS [==[${GEN_STM32_HAL_DIR}/objects.txt]==])\n"
     "set(GEN_STM32_HAL_FLAGS [==[${GEN_STM32_HAL_DIR}/flags.txt]==])\n"
     "set(GEN_STM32_HAL_DEFINES [==[${GEN_STM32_HAL_DIR}/defines.txt]==])\n"
     "set(GEN_STM32_HAL_INCLUDES [==[${GEN_STM32_HAL_DIR}/includes.txt]==])\n"
     "set(GEN_STM32_HAL_LOG [==[${GEN_STM32_HAL_DIR}/build.log]==])\n")

if(_GEN_STM32_HAL_OBJECTS)
  add_custom_command(OUTPUT ${_GEN_STM32_HAL_OBJECTS}
                     COMMAND "${CMAKE_COMMAND}" "-DGEN_STM32_HAL_SETTINGS=${GEN_STM32_HAL_DIR}/settings.cmake" -P "${GEN_DIRECTORY}/Common/CMake/Main/STM32/GEN_Main_STM32_HALRun.cmake"
                     DEPENDS ${_GEN_STM32_HAL_DEPENDS}
                             "${GEN_STM32_HAL_DIR}/flags.txt"
                             "${GEN_STM32_HAL_DIR}/defines.txt"
                             "${GEN_STM32_HAL_DIR}/includes.txt"
                             "${GEN_DIRECTORY}/Common/CMake/Main/STM32/GEN_Main_STM32_HALRun.cmake"
                     COMMENT "[ GEN STM32 ] Building HAL"
                     VERBATIM)
endif()

unset(_GEN_STM32_HAL_OBJECTS)
unset(_GEN_STM32_HAL_DEPENDS)
unset(_GEN_STM32_HAL_HEADERS)
unset(_GEN_STM32_USB_HEADERS)
unset(_GEN_STM32_SOURCE)
unset(_GEN_STM32_SOURCE_ABS)
unset(_GEN_STM32_SOURCE_REL)
unset(_GEN_STM32_OBJECT)
unset(_GEN_STM32_DEP_LINES)
unset(_GEN_STM32_DEP_LINE)
unset(_GEN_STM32_DEP_TEXT)
unset(_GEN_STM32_DEP)
unset(_GEN_STM32_BUILD_TYPE)
