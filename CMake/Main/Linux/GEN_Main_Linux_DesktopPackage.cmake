# --------------------------------------------------------------------
# GEN_Main_Linux_DesktopPackage.cmake
# Shared Freedesktop .desktop + hicolor install for GEN apps.
#
# Call after GEN_End.cmake when COMPILE_FOR_LINUX:
#   gen_add_linux_desktop_package(
#     STEM   ui_console
#     PKGDIR "${CMAKE_CURRENT_SOURCE_DIR}/../Package/Linux"
#   )
#
# Expects under PKGDIR:
#   ${STEM}.desktop.in   (placeholders __GEN_BIN_DIR__ / __GEN_EXEC_PATH__ / __GEN_ICON_PATH__)
#   appicon.png
#   icons/hicolor/*/apps/${STEM}.png
#
# The same file is the cmake -P script run by POST_BUILD:
#   -DGEN_DESKTOP_IN= -DGEN_DESKTOP_OUT= -DGEN_BIN_DIR= -DGEN_EXEC_PATH=
#   -DGEN_ICON_PATH=  -DGEN_ICONS_SRC= (hicolor tree) -DGEN_DESKTOP_NAME=
# --------------------------------------------------------------------

if(CMAKE_SCRIPT_MODE_FILE)

  # Generate a Freedesktop .desktop with absolute Exec=/Icon= for the build dir.
  # Also installs into $HOME/.local/share so KDE can resolve the icon when the build
  # lives on a Windows mount (/mnt/e) where chmod/xattrs and "trust" do not work.

  cmake_minimum_required(VERSION 3.16)
  cmake_policy(SET CMP0053 NEW)

  if(NOT GEN_DESKTOP_IN OR NOT GEN_DESKTOP_OUT OR NOT GEN_BIN_DIR OR NOT GEN_EXEC_PATH OR NOT GEN_ICON_PATH)
    message(FATAL_ERROR "GEN_Main_Linux_DesktopPackage.cmake: missing GEN_DESKTOP_IN/OUT, GEN_BIN_DIR, GEN_EXEC_PATH or GEN_ICON_PATH")
  endif()

  if(NOT GEN_DESKTOP_NAME)
    get_filename_component(GEN_DESKTOP_NAME "${GEN_DESKTOP_OUT}" NAME_WE)
  endif()

  function(gen_write_desktop out_path icon_value)
    file(READ "${GEN_DESKTOP_IN}" _content)
    string(REPLACE "__GEN_BIN_DIR__"   "${GEN_BIN_DIR}"   _content "${_content}")
    string(REPLACE "__GEN_EXEC_PATH__" "${GEN_EXEC_PATH}" _content "${_content}")
    string(REPLACE "__GEN_ICON_PATH__" "${icon_value}"    _content "${_content}")
    file(WRITE "${out_path}" "${_content}")
    if(UNIX)
      execute_process(COMMAND chmod +x "${out_path}" ERROR_QUIET)
      execute_process(
        COMMAND gio set "${out_path}" "metadata::trusted" true
        ERROR_QUIET OUTPUT_QUIET RESULT_VARIABLE _gio_rc
      )
    endif()
  endfunction()

  # 1) Build-dir copy (absolute Icon=).
  gen_write_desktop("${GEN_DESKTOP_OUT}" "${GEN_ICON_PATH}")

  # 2) User-local Freedesktop install.
  if(DEFINED ENV{HOME} AND NOT "$ENV{HOME}" STREQUAL "")
    set(_GEN_HOME "$ENV{HOME}")
    set(_GEN_APP_DIR   "${_GEN_HOME}/.local/share/applications")
    set(_GEN_ICONS_DIR "${_GEN_HOME}/.local/share/icons")

    file(MAKE_DIRECTORY "${_GEN_APP_DIR}")

    if(GEN_ICONS_SRC AND EXISTS "${GEN_ICONS_SRC}")
      file(MAKE_DIRECTORY "${_GEN_ICONS_DIR}")
      file(COPY "${GEN_ICONS_SRC}/" DESTINATION "${_GEN_ICONS_DIR}/hicolor")
    endif()

    gen_write_desktop("${_GEN_APP_DIR}/${GEN_DESKTOP_NAME}.desktop" "${GEN_DESKTOP_NAME}")

    message(STATUS "[ GEN Package/Linux ] installed launcher: ${_GEN_APP_DIR}/${GEN_DESKTOP_NAME}.desktop")
    message(STATUS "[ GEN Package/Linux ] installed icons:    ${_GEN_ICONS_DIR}/hicolor")
  endif()

  return()

endif()

if(NOT DEFINED _GEN_LINUX_DESKTOP_PACKAGE_DEFINED)
  set(_GEN_LINUX_DESKTOP_PACKAGE_DEFINED TRUE)

  function(gen_add_linux_desktop_package)
    set(options)
    set(oneValueArgs STEM PKGDIR)
    set(multiValueArgs)
    cmake_parse_arguments(GENLDP "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

    if(NOT GENLDP_STEM)
      message(FATAL_ERROR "gen_add_linux_desktop_package: STEM is required")
    endif()
    if(NOT GENLDP_PKGDIR)
      message(FATAL_ERROR "gen_add_linux_desktop_package: PKGDIR is required")
    endif()

    if(NOT GEN_DIRECTORY)
      message(FATAL_ERROR "gen_add_linux_desktop_package: GEN_DIRECTORY is not set")
    endif()
    get_filename_component(_GEN_LDP_SCRIPT
      "${GEN_DIRECTORY}/Common/CMake/Main/Linux/GEN_Main_Linux_DesktopPackage.cmake" ABSOLUTE)
    if(NOT EXISTS "${_GEN_LDP_SCRIPT}")
      message(FATAL_ERROR "gen_add_linux_desktop_package: missing ${_GEN_LDP_SCRIPT}")
    endif()

    set(_GEN_LDP_DESK_IN  "${GENLDP_PKGDIR}/${GENLDP_STEM}.desktop.in")
    set(_GEN_LDP_APPICON  "${GENLDP_PKGDIR}/appicon.png")
    set(_GEN_LDP_ICONS    "${GENLDP_PKGDIR}/icons")

    if(NOT EXISTS "${_GEN_LDP_DESK_IN}")
      message(WARNING "[ GEN Linux package ] missing ${_GEN_LDP_DESK_IN}")
      return()
    endif()
    if(NOT EXISTS "${_GEN_LDP_APPICON}")
      message(WARNING "[ GEN Linux package ] missing ${_GEN_LDP_APPICON}")
      return()
    endif()

    add_custom_command(TARGET ${CMAKE_PROJECT_NAME} POST_BUILD
      COMMAND ${CMAKE_COMMAND} -E copy_if_different
              "${_GEN_LDP_APPICON}"
              "$<TARGET_FILE_DIR:${CMAKE_PROJECT_NAME}>/appicon.png"
      COMMAND ${CMAKE_COMMAND} -E copy_directory
              "${_GEN_LDP_ICONS}"
              "$<TARGET_FILE_DIR:${CMAKE_PROJECT_NAME}>/icons"
      COMMAND ${CMAKE_COMMAND}
              "-DGEN_DESKTOP_IN=${_GEN_LDP_DESK_IN}"
              "-DGEN_DESKTOP_OUT=$<TARGET_FILE_DIR:${CMAKE_PROJECT_NAME}>/${GENLDP_STEM}.desktop"
              "-DGEN_BIN_DIR=$<TARGET_FILE_DIR:${CMAKE_PROJECT_NAME}>"
              "-DGEN_EXEC_PATH=$<TARGET_FILE:${CMAKE_PROJECT_NAME}>"
              "-DGEN_ICON_PATH=$<TARGET_FILE_DIR:${CMAKE_PROJECT_NAME}>/appicon.png"
              "-DGEN_ICONS_SRC=${_GEN_LDP_ICONS}/hicolor"
              "-DGEN_DESKTOP_NAME=${GENLDP_STEM}"
              -P "${_GEN_LDP_SCRIPT}"
      COMMENT "[ GEN Package/Linux: desktop + icons → build dir and ~/.local/share ]"
      VERBATIM
    )
  endfunction()

endif()
