# --------------------------------------------------------------------
# GEN_Main_STM32_Series.cmake
# Main: STM32 HAL1 series table and Cube package paths
#
# Included from GEN_Main_STM32_MCU.cmake. A series without a GEN board
# compiles the Cube HAL, the CMSIS system file, the Cube GCC startup
# and the Cube GCC linker. GEN board ports are STM32F072, STM32WB55
# and STM32F407 on STM32F4-Discovery.
# --------------------------------------------------------------------

set(GEN_STM32_HAL_ONLY OFF)

# FEATURE|series|package|hal dir|device dir|hal prefix|device define|cpu flags|cmsis core
set(_GEN_STM32_SERIES_ROWS
  "STM32C0_FEATURE|C0|STM32CubeC0|STM32C0xx_HAL_Driver|STM32C0xx|stm32c0xx|STM32C031xx|-mcpu=cortex-m0plus -mthumb -mfloat-abi=soft|core_cm0plus.h"
  "STM32F1_FEATURE|F1|STM32CubeF1|STM32F1xx_HAL_Driver|STM32F1xx|stm32f1xx|STM32F103xB|-mcpu=cortex-m3 -mthumb -mfloat-abi=soft|core_cm3.h"
  "STM32F2_FEATURE|F2|STM32CubeF2|STM32F2xx_HAL_Driver|STM32F2xx|stm32f2xx|STM32F217xx|-mcpu=cortex-m3 -mthumb -mfloat-abi=soft|core_cm3.h"
  "STM32F3_FEATURE|F3|STM32CubeF3|STM32F3xx_HAL_Driver|STM32F3xx|stm32f3xx|STM32F303xC|-mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=hard|core_cm4.h"
  "STM32F4_FEATURE|F4|STM32CubeF4|STM32F4xx_HAL_Driver|STM32F4xx|stm32f4xx|STM32F407xx|-mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=hard|core_cm4.h"
  "STM32F7_FEATURE|F7|STM32CubeF7|STM32F7xx_HAL_Driver|STM32F7xx|stm32f7xx|STM32F746xx|-mcpu=cortex-m7 -mthumb -mfpu=fpv5-d16 -mfloat-abi=hard|core_cm7.h"
  "STM32G0_FEATURE|G0|STM32CubeG0|STM32G0xx_HAL_Driver|STM32G0xx|stm32g0xx|STM32G071xx|-mcpu=cortex-m0plus -mthumb -mfloat-abi=soft|core_cm0plus.h"
  "STM32G4_FEATURE|G4|STM32CubeG4|STM32G4xx_HAL_Driver|STM32G4xx|stm32g4xx|STM32G431xx|-mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=hard|core_cm4.h"
  "STM32H5_FEATURE|H5|STM32CubeH5|STM32H5xx_HAL_Driver|STM32H5xx|stm32h5xx|STM32H563xx|-mcpu=cortex-m33 -mthumb -mfpu=fpv5-sp-d16 -mfloat-abi=hard|core_cm33.h"
  "STM32H7_FEATURE|H7|STM32CubeH7|STM32H7xx_HAL_Driver|STM32H7xx|stm32h7xx|STM32H743xx|-mcpu=cortex-m7 -mthumb -mfpu=fpv5-d16 -mfloat-abi=hard|core_cm7.h"
  "STM32H7RS_FEATURE|H7RS|STM32CubeH7RS|STM32H7RSxx_HAL_Driver|STM32H7RSxx|stm32h7rsxx|STM32H7S3xx|-mcpu=cortex-m7 -mthumb -mfpu=fpv5-d16 -mfloat-abi=hard|core_cm7.h"
  "STM32L0_FEATURE|L0|STM32CubeL0|STM32L0xx_HAL_Driver|STM32L0xx|stm32l0xx|STM32L053xx|-mcpu=cortex-m0plus -mthumb -mfloat-abi=soft|core_cm0plus.h"
  "STM32L1_FEATURE|L1|STM32CubeL1|STM32L1xx_HAL_Driver|STM32L1xx|stm32l1xx|STM32L152xB|-mcpu=cortex-m3 -mthumb -mfloat-abi=soft|core_cm3.h"
  "STM32L4_FEATURE|L4|STM32CubeL4|STM32L4xx_HAL_Driver|STM32L4xx|stm32l4xx|STM32L476xx|-mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=hard|core_cm4.h"
  "STM32L5_FEATURE|L5|STM32CubeL5|STM32L5xx_HAL_Driver|STM32L5xx|stm32l5xx|STM32L552xx|-mcpu=cortex-m33 -mthumb -mfpu=fpv5-sp-d16 -mfloat-abi=hard|core_cm33.h"
  "STM32N6_FEATURE|N6|STM32CubeN6|STM32N6xx_HAL_Driver|STM32N6xx|stm32n6xx|STM32N657xx|-mcpu=cortex-m55 -mthumb -mfpu=fpv5-d16 -mfloat-abi=hard|core_cm55.h"
  "STM32U0_FEATURE|U0|STM32CubeU0|STM32U0xx_HAL_Driver|STM32U0xx|stm32u0xx|STM32U083xx|-mcpu=cortex-m0plus -mthumb -mfloat-abi=soft|core_cm0plus.h"
  "STM32U3_FEATURE|U3|STM32CubeU3|STM32U3xx_HAL_Driver|STM32U3xx|stm32u3xx|STM32U385xx|-mcpu=cortex-m33 -mthumb -mfpu=fpv5-sp-d16 -mfloat-abi=hard|core_cm33.h"
  "STM32U5_FEATURE|U5|STM32CubeU5|STM32U5xx_HAL_Driver|STM32U5xx|stm32u5xx|STM32U575xx|-mcpu=cortex-m33 -mthumb -mfpu=fpv5-sp-d16 -mfloat-abi=hard|core_cm33.h"
  "STM32WB0_FEATURE|WB0|STM32CubeWB0|STM32WB0x_HAL_Driver|STM32WB0X|stm32wb0x|STM32WB05|-mcpu=cortex-m0plus -mthumb -mfloat-abi=soft|core_cm0plus.h"
  "STM32WBA_FEATURE|WBA|STM32CubeWBA|STM32WBAxx_HAL_Driver|STM32WBAxx|stm32wbaxx|STM32WBA55xx|-mcpu=cortex-m33 -mthumb -mfpu=fpv5-sp-d16 -mfloat-abi=hard|core_cm33.h"
  "STM32WL_FEATURE|WL|STM32CubeWL|STM32WLxx_HAL_Driver|STM32WLxx|stm32wlxx|STM32WL55xx|-mcpu=cortex-m4 -mthumb -mfloat-abi=soft|core_cm4.h"
  "STM32WL3_FEATURE|WL3|STM32CubeWL3|STM32WL3x_HAL_Driver|STM32WL3X|stm32wl3x|STM32WL33|-mcpu=cortex-m0plus -mthumb -mfloat-abi=soft|core_cm0plus.h"
)

foreach(_GEN_STM32_SERIES_ROW IN LISTS _GEN_STM32_SERIES_ROWS)
  string(REPLACE "|" ";" _GEN_STM32_SERIES_FIELDS "${_GEN_STM32_SERIES_ROW}")
  list(GET _GEN_STM32_SERIES_FIELDS 0 _GEN_STM32_SERIES_OPT)
  option(${_GEN_STM32_SERIES_OPT} "STM32 series ${_GEN_STM32_SERIES_OPT}" OFF)
endforeach()

# Existing MCU FEATURE names that do not yet have a GEN board select the series package.
if(STM32F303_FEATURE)
  set(STM32F3_FEATURE ON)
endif()
if(STM32F407_FEATURE OR STM32F411_FEATURE OR STM32F446_FEATURE)
  set(STM32F4_FEATURE ON)
endif()

# STM32_F4_FEATURE and STM32_F407_FEATURE select the STM32F407 Discovery board.
# STM32F411 and STM32F446 stay HAL-only until those parts have a GEN board.
set(GEN_STM32_F4_BOARD OFF)
if((STM32F4_FEATURE OR STM32F407_FEATURE) AND NOT STM32F411_FEATURE AND NOT STM32F446_FEATURE)
  set(GEN_STM32_F4_BOARD ON)
endif()

set(_GEN_STM32_SERIES_SELECTED "")
foreach(_GEN_STM32_SERIES_ROW IN LISTS _GEN_STM32_SERIES_ROWS)
  string(REPLACE "|" ";" _GEN_STM32_SERIES_FIELDS "${_GEN_STM32_SERIES_ROW}")
  list(GET _GEN_STM32_SERIES_FIELDS 0 _GEN_STM32_SERIES_OPT)
  if(${_GEN_STM32_SERIES_OPT})
    if(_GEN_STM32_SERIES_SELECTED STREQUAL "")
      set(_GEN_STM32_SERIES_SELECTED "${_GEN_STM32_SERIES_ROW}")
    else()
      message(FATAL_ERROR "[ GEN STM32 ] Select exactly one STM32 series FEATURE.")
    endif()
  endif()
endforeach()

if(NOT _GEN_STM32_SERIES_SELECTED STREQUAL "" AND NOT STM32WB55_FEATURE AND NOT GEN_STM32_F4_BOARD)
  set(STM32F072_FEATURE OFF CACHE BOOL "MCU STM32F072" FORCE)
  set(STM32_BOARD_F072B_DISCO_FEATURE OFF CACHE BOOL "Board STM32F072B-DISCO" FORCE)
  set(GEN_STM32_HAL_ONLY ON)

  string(REPLACE "|" ";" _GEN_STM32_SERIES_FIELDS "${_GEN_STM32_SERIES_SELECTED}")
  list(GET _GEN_STM32_SERIES_FIELDS 1 GEN_STM32_SERIES_NAME)
  list(GET _GEN_STM32_SERIES_FIELDS 2 _GEN_STM32_PACKAGE)
  list(GET _GEN_STM32_SERIES_FIELDS 3 _GEN_STM32_HAL_DIR)
  list(GET _GEN_STM32_SERIES_FIELDS 4 _GEN_STM32_DEVICE_DIR)
  list(GET _GEN_STM32_SERIES_FIELDS 5 GEN_STM32_HAL_PREFIX)
  list(GET _GEN_STM32_SERIES_FIELDS 6 GEN_STM32_MCU_DEFINE)
  list(GET _GEN_STM32_SERIES_FIELDS 7 GEN_STM32_CPU_FLAGS)
  list(GET _GEN_STM32_SERIES_FIELDS 8 _GEN_STM32_CORE_HEADER)

  set(GEN_STM32_BOARD_NAME "HAL-CMSIS")
  set(GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE
      "${GEN_DIRECTORY}/ThirdPartyLibraries/STM32/${_GEN_STM32_PACKAGE}")
  set(GEN_DIRECTORY_STM32CUBE_HAL
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE}/Drivers/${_GEN_STM32_HAL_DIR}")
  set(GEN_DIRECTORY_STM32CUBE_CMSIS
      "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE}/Drivers/CMSIS")
  set(GEN_DIRECTORY_STM32CUBE_DEVICE
      "${GEN_DIRECTORY_STM32CUBE_CMSIS}/Device/ST/${_GEN_STM32_DEVICE_DIR}")
  set(GEN_DIRECTORY_STM32CUBE_USBDEV "")

  set(_GEN_STM32_HAL_ONLY_DIR "${CMAKE_BINARY_DIR}/stm32-hal-only")
  file(MAKE_DIRECTORY "${_GEN_STM32_HAL_ONLY_DIR}")
  set(GEN_DIRECTORY_STM32_BSP "${_GEN_STM32_HAL_ONLY_DIR}")
  set(GEN_DIRECTORY_STM32_BSP_USB "${_GEN_STM32_HAL_ONLY_DIR}")

  set(GEN_STM32_HAL_HEADER "${GEN_DIRECTORY_STM32CUBE_HAL}/Inc/${GEN_STM32_HAL_PREFIX}_hal.h")
  set(GEN_STM32_CMSIS_CORE "${GEN_DIRECTORY_STM32CUBE_CMSIS}/Include/${_GEN_STM32_CORE_HEADER}")
  set(GEN_STM32_DEVICE_HEADER "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Include/${GEN_STM32_HAL_PREFIX}.h")
  set(GEN_STM32_HAL_CONF "${_GEN_STM32_HAL_ONLY_DIR}/${GEN_STM32_HAL_PREFIX}_hal_conf.h")
  set(GEN_STM32_SYSTEM_FILE "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Source/Templates/system_${GEN_STM32_HAL_PREFIX}.c")
  if(NOT EXISTS "${GEN_STM32_SYSTEM_FILE}")
    if(EXISTS "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Source/Templates/system_${GEN_STM32_HAL_PREFIX}_ns.c")
      set(GEN_STM32_SYSTEM_FILE "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Source/Templates/system_${GEN_STM32_HAL_PREFIX}_ns.c")
    elseif(EXISTS "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Source/Templates/system_${GEN_STM32_HAL_PREFIX}_fsbl.c")
      set(GEN_STM32_SYSTEM_FILE "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Source/Templates/system_${GEN_STM32_HAL_PREFIX}_fsbl.c")
    elseif(EXISTS "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Source/Templates/system_${GEN_STM32_HAL_PREFIX}_s.c")
      set(GEN_STM32_SYSTEM_FILE "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Source/Templates/system_${GEN_STM32_HAL_PREFIX}_s.c")
    endif()
  endif()

  string(TOLOWER "${GEN_STM32_MCU_DEFINE}" _GEN_STM32_DEVICE_TOKEN)
  set(_GEN_STM32_DEVICE_TOKENS "${_GEN_STM32_DEVICE_TOKEN}")
  if(_GEN_STM32_DEVICE_TOKEN MATCHES "xx$")
    string(REGEX REPLACE "xx$" "" _GEN_STM32_DEVICE_TOKEN_SHORT "${_GEN_STM32_DEVICE_TOKEN}")
    list(APPEND _GEN_STM32_DEVICE_TOKENS "${_GEN_STM32_DEVICE_TOKEN_SHORT}")
  elseif(_GEN_STM32_DEVICE_TOKEN MATCHES "x[a-z]$")
    string(REGEX REPLACE "x[a-z]$" "" _GEN_STM32_DEVICE_TOKEN_SHORT "${_GEN_STM32_DEVICE_TOKEN}")
    list(APPEND _GEN_STM32_DEVICE_TOKENS "${_GEN_STM32_DEVICE_TOKEN_SHORT}")
  endif()
  if(GEN_STM32_SERIES_NAME STREQUAL "WL3")
    list(APPEND _GEN_STM32_DEVICE_TOKENS "stm32wl3xx")
  endif()

  file(GLOB _GEN_STM32_STARTUPS "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Source/Templates/gcc/startup_*.s")
  file(GLOB _GEN_STM32_LINKERS
    "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Source/Templates/gcc/linker/*.ld"
    "${GEN_DIRECTORY_STM32CUBE_DEVICE}/Source/Templates/gcc/*.ld"
    "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE}/Projects/*/Templates/STM32CubeIDE/*.ld"
    "${GEN_DIRECTORY_THIRDPARTYLIBRARIES_STM32CUBE}/Projects/*/Templates/SW4STM32/*/*.ld")
  set(GEN_STM32_STARTUP_FILE "")
  set(GEN_STM32_LINKER_SCRIPT "")
  foreach(_GEN_STM32_TOKEN IN LISTS _GEN_STM32_DEVICE_TOKENS)
    foreach(_GEN_STM32_STARTUP IN LISTS _GEN_STM32_STARTUPS)
      string(TOLOWER "${_GEN_STM32_STARTUP}" _GEN_STM32_STARTUP_LOWER)
      if(_GEN_STM32_STARTUP_LOWER MATCHES "${_GEN_STM32_TOKEN}" AND
         NOT _GEN_STM32_STARTUP_LOWER MATCHES "_fsbl" AND
         NOT _GEN_STM32_STARTUP_LOWER MATCHES "cm0plus")
        if(GEN_STM32_STARTUP_FILE STREQUAL "")
          set(GEN_STM32_STARTUP_FILE "${_GEN_STM32_STARTUP}")
        endif()
      endif()
    endforeach()
  endforeach()
  foreach(_GEN_STM32_TOKEN IN LISTS _GEN_STM32_DEVICE_TOKENS)
    foreach(_GEN_STM32_LINKER IN LISTS _GEN_STM32_LINKERS)
      string(TOLOWER "${_GEN_STM32_LINKER}" _GEN_STM32_LINKER_LOWER)
      if(GEN_STM32_LINKER_SCRIPT STREQUAL "" AND
         _GEN_STM32_LINKER_LOWER MATCHES "${_GEN_STM32_TOKEN}" AND
         _GEN_STM32_LINKER_LOWER MATCHES "flash" AND
         NOT _GEN_STM32_LINKER_LOWER MATCHES "itcm" AND
         NOT _GEN_STM32_LINKER_LOWER MATCHES "cm0plus")
        set(GEN_STM32_LINKER_SCRIPT "${_GEN_STM32_LINKER}")
      endif()
    endforeach()
  endforeach()
  if(GEN_STM32_LINKER_SCRIPT STREQUAL "")
    foreach(_GEN_STM32_TOKEN IN LISTS _GEN_STM32_DEVICE_TOKENS)
      foreach(_GEN_STM32_LINKER IN LISTS _GEN_STM32_LINKERS)
        string(TOLOWER "${_GEN_STM32_LINKER}" _GEN_STM32_LINKER_LOWER)
        if(GEN_STM32_LINKER_SCRIPT STREQUAL "" AND
           _GEN_STM32_LINKER_LOWER MATCHES "${_GEN_STM32_TOKEN}" AND
           _GEN_STM32_LINKER_LOWER MATCHES "_lrun\\.ld$")
          set(GEN_STM32_LINKER_SCRIPT "${_GEN_STM32_LINKER}")
        endif()
      endforeach()
    endforeach()
  endif()
  if(GEN_STM32_LINKER_SCRIPT STREQUAL "")
    foreach(_GEN_STM32_TOKEN IN LISTS _GEN_STM32_DEVICE_TOKENS)
      foreach(_GEN_STM32_LINKER IN LISTS _GEN_STM32_LINKERS)
        string(TOLOWER "${_GEN_STM32_LINKER}" _GEN_STM32_LINKER_LOWER)
        if(GEN_STM32_LINKER_SCRIPT STREQUAL "" AND
           _GEN_STM32_LINKER_LOWER MATCHES "${_GEN_STM32_TOKEN}" AND
           _GEN_STM32_LINKER_LOWER MATCHES "lrun" AND
           NOT _GEN_STM32_LINKER_LOWER MATCHES "_fsbl")
          set(GEN_STM32_LINKER_SCRIPT "${_GEN_STM32_LINKER}")
        endif()
      endforeach()
    endforeach()
  endif()
  if(GEN_STM32_LINKER_SCRIPT STREQUAL "")
    foreach(_GEN_STM32_TOKEN IN LISTS _GEN_STM32_DEVICE_TOKENS)
      foreach(_GEN_STM32_LINKER IN LISTS _GEN_STM32_LINKERS)
        string(TOLOWER "${_GEN_STM32_LINKER}" _GEN_STM32_LINKER_LOWER)
        if(GEN_STM32_LINKER_SCRIPT STREQUAL "" AND
           _GEN_STM32_LINKER_LOWER MATCHES "${_GEN_STM32_TOKEN}" AND
           NOT _GEN_STM32_LINKER_LOWER MATCHES "cm0plus")
          set(GEN_STM32_LINKER_SCRIPT "${_GEN_STM32_LINKER}")
        endif()
      endforeach()
    endforeach()
  endif()
  if(GEN_STM32_STARTUP_FILE STREQUAL "")
    foreach(_GEN_STM32_TOKEN IN LISTS _GEN_STM32_DEVICE_TOKENS)
      foreach(_GEN_STM32_STARTUP IN LISTS _GEN_STM32_STARTUPS)
        string(TOLOWER "${_GEN_STM32_STARTUP}" _GEN_STM32_STARTUP_LOWER)
        if(GEN_STM32_STARTUP_FILE STREQUAL "" AND
           _GEN_STM32_STARTUP_LOWER MATCHES "${_GEN_STM32_TOKEN}" AND
           NOT _GEN_STM32_STARTUP_LOWER MATCHES "_fsbl")
          set(GEN_STM32_STARTUP_FILE "${_GEN_STM32_STARTUP}")
        endif()
      endforeach()
    endforeach()
  endif()
  if(GEN_STM32_STARTUP_FILE STREQUAL "" AND _GEN_STM32_STARTUPS)
    list(GET _GEN_STM32_STARTUPS 0 GEN_STM32_STARTUP_FILE)
  endif()
  if(GEN_STM32_LINKER_SCRIPT STREQUAL "" AND _GEN_STM32_LINKERS)
    list(GET _GEN_STM32_LINKERS 0 GEN_STM32_LINKER_SCRIPT)
  endif()

  file(WRITE "${GEN_STM32_HAL_CONF}"
       "#include \"${GEN_STM32_HAL_PREFIX}_hal_conf_template.h\"\n")
  file(WRITE "${_GEN_STM32_HAL_ONLY_DIR}/gen_stm32_hal_main.c"
       "int main(void)\n{\n  return 0;\n}\n")
  file(WRITE "${_GEN_STM32_HAL_ONLY_DIR}/syscalls.c"
       "#include <errno.h>\n#include <stddef.h>\n#include <sys/stat.h>\n#undef errno\nextern int errno;\nextern char _end;\nint _close(int fd) { (void)fd; return -1; }\nint _fstat(int fd, struct stat* st) { (void)fd; st->st_mode = S_IFCHR; return 0; }\nint _isatty(int fd) { (void)fd; return 1; }\nint _lseek(int fd, int ptr, int dir) { (void)fd; (void)ptr; (void)dir; return 0; }\nint _read(int fd, char* ptr, int len) { (void)fd; (void)ptr; (void)len; return 0; }\nint _write(int fd, char* ptr, int len) { (void)fd; (void)ptr; return len; }\nvoid* _sbrk(ptrdiff_t incr) { static char* heap_end = 0; char* prev; if(heap_end == 0) { heap_end = &_end; } prev = heap_end; heap_end += incr; return prev; }\nvoid _exit(int status) { (void)status; while(1) {} }\nint _kill(int pid, int sig) { (void)pid; (void)sig; errno = EINVAL; return -1; }\nint _getpid(void) { return 1; }\n")

  set(GEN_STM32_BOARD_SOURCE "${_GEN_STM32_HAL_ONLY_DIR}/gen_stm32_hal_main.c")
  set(GEN_STM32_IT_SOURCE "")
  set(GEN_STM32_SYSCALLS_SOURCE "${_GEN_STM32_HAL_ONLY_DIR}/syscalls.c")

  foreach(_GEN_STM32_REQUIRED
      "${GEN_STM32_HAL_HEADER}"
      "${GEN_STM32_CMSIS_CORE}"
      "${GEN_STM32_DEVICE_HEADER}"
      "${GEN_STM32_STARTUP_FILE}"
      "${GEN_STM32_SYSTEM_FILE}"
      "${GEN_STM32_LINKER_SCRIPT}"
      "${GEN_DIRECTORY_STM32CUBE_HAL}/Inc/${GEN_STM32_HAL_PREFIX}_hal_conf_template.h")
    if(NOT EXISTS "${_GEN_STM32_REQUIRED}")
      message(FATAL_ERROR
        "[ GEN STM32 ] Missing Cube file for ${GEN_STM32_SERIES_NAME}: ${_GEN_STM32_REQUIRED}. "
        "Install the package with INSTALL STM32_${GEN_STM32_SERIES_NAME}.")
    endif()
  endforeach()
endif()
