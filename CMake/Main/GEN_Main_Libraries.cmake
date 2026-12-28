# --------------------------------------------------------------------
# GEN_Libraries.cmake
# Libraries of GEN 
# --------------------------------------------------------------------



# set_target_properties(${CMAKE_PROJECT_NAME} PROPERTIES ${DEFAULT_TARGET_PROPS})


# --------------------------------------------------------------------
# Windows

if(COMPILE_FOR_WINDOWS)  
 
  if(APPFLOW_CONSOLE_FEATURE AND (NOT APPFLOW_GRAPHICS_NOTCONSOLE_FEATURE))

    # Console CRT entry (wmain). Clear WIN32_EXECUTABLE so CMake/Ninja do not keep a
    # conflicting default /subsystem:console alongside an explicit WINDOWS flag.
    # UNICODE builds use wmain; MSVC defaults to mainCRTStartup unless ENTRY is set.
    set_target_properties(${CMAKE_PROJECT_NAME} PROPERTIES WIN32_EXECUTABLE FALSE)
    target_link_options(${CMAKE_PROJECT_NAME} PRIVATE "/SUBSYSTEM:CONSOLE" "/ENTRY:wmainCRTStartup")

  else()

    if(GRP_FEATURE)

      # GUI CRT entry (WinMain). WIN32_EXECUTABLE is what stops the Ninja generator from
      # also emitting /subsystem:console (last flag wins with lld-link → undefined main).
      set_target_properties(${CMAKE_PROJECT_NAME} PROPERTIES WIN32_EXECUTABLE TRUE)
      target_link_options(${CMAKE_PROJECT_NAME} PRIVATE "/SUBSYSTEM:WINDOWS")

    endif()

  endif()

  list(APPEND GEN_SO_THIRDPARTY_LIBRARYS wlanapi)
  list(APPEND GEN_SO_THIRDPARTY_LIBRARYS bcrypt)

  if(XTRACE_FEATURE OR XTRACE_SERVER_FEATURE OR DIO_FEATURE)    

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS ws2_32) 
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS iphlpapi)           

  endif()


  if(XSYSTEM_FEATURE)          

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS secur32)      
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS powrprof)

  endif()


  if(DIO_STREAMUSB_FEATURE)      

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS setupapi)    
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS winusb)    

  endif()  

  
  if(DIO_STREAMBLUETOOTH_FEATURE OR DIO_STREAMBLUETOOTHLE_FEATURE)      

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS bthprops)
    
  endif()

  if(DIO_STREAMBLUETOOTHLE_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS windowsapp)
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS ole32)

  endif()  


  if(DIO_STREAMTWIFI_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS wlanapi)
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS ole32.lib)

  endif()


  if(DIO_PCAP_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS wpcap)

  endif()


  if(DIO_WINDOWSWFP_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS fwpuclnt)

  endif()


  if(DIO_CAMERA_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS mfplat)
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS mfreadwrite)
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS mfuuid)
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS mf)
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS ole32)

  endif()


  if(DIO_MIC_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS ole32)
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS uuid)

  endif()


  if(DATABASES_SQL_MYSQL_FEATURE)    

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS libmysql.lib)

  endif()


  if(DATABASES_SQL_POSTGRESQL_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS libpq.lib)

  endif() 


  if(DIO_PCAP_FEATURE)

    if(COMPILE_FOR_WINDOWS_INTEL_32)
    
      target_link_directories(${CMAKE_PROJECT_NAME} PUBLIC ${GEN_DIRECTORY_THIRDPARTYLIBRARIES_NPCAP_WINX32_LIB})

    endif()  

   
    if(COMPILE_FOR_WINDOWS_INTEL_64)
    
      target_link_directories(${CMAKE_PROJECT_NAME} PUBLIC ${GEN_DIRECTORY_THIRDPARTYLIBRARIES_NPCAP_WINX64_LIB})

    endif()  

  endif()  

  
  if(SND_FEATURE)      

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS winmm.lib)
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS avrt.lib)

  endif()


  if(THIRDPARTYLIBRARIES_FFMPEG_FEATURE)

    # FFmpeg is compiled as GEN_TPL sources (no import libs). OS deps only.
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS bcrypt secur32 ws2_32)

  endif()


  if(GRP_FEATURE AND GEN_GRP_USE_OPENGL_ES)

    # GLES/ANGLE present path libs (not needed for Windows GDI / direct-buffer builds).
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS synchronization dxgi)

  endif()


endif()


# --------------------------------------------------------------------
# Linux

if(COMPILE_FOR_LINUX)
  
  if((COMPILE_FOR_LINUX_ARM_RPI) OR (COMPILE_FOR_LINUX_ARM_RPI_64))   

    target_link_directories(${CMAKE_PROJECT_NAME} PUBLIC "${RPI_SYSROOT}/lib/arm-linux-gnueabihf"  "${RPI_SYSROOT}/usr/lib/arm-linux-gnueabihf")     

  endif() 
  
  list(APPEND GEN_SO_THIRDPARTY_LIBRARYS stdc++)  
  list(APPEND GEN_SO_THIRDPARTY_LIBRARYS pthread)  
  list(APPEND GEN_SO_THIRDPARTY_LIBRARYS rt)  
  list(APPEND GEN_SO_THIRDPARTY_LIBRARYS dl) 
  list(APPEND GEN_SO_THIRDPARTY_LIBRARYS m)   
  list(APPEND GEN_SO_THIRDPARTY_LIBRARYS atomic)
  
  if(XSYSTEM_FEATURE)  

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS asound)    

  endif()


  if(DIO_MIC_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS asound)

  endif()


  if(DIO_STREAMUSB_FEATURE)

   list(APPEND GEN_SO_THIRDPARTY_LIBRARYS udev)  

  endif()


  if(DIO_STREAMBLUETOOTH_FEATURE OR DIO_STREAMBLUETOOTHLE_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS bluetooth)

  endif()  




  if(DIO_PCAP_FEATURE)   
 
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS pcap)

  endif()


  if(DATABASES_SQL_MYSQL_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS mysqlclient)

  endif()


  if(DATABASES_SQL_POSTGRESQL_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS pq)

  endif() 

  # Xlib is required whenever LINUX_X11 is active (console/process-manager window APIs),
  # not only for GRP apps — otherwise XLINUXConsole / XLINUXProcessManager fail to link.
  if(LINUX_X11_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS X11)

    if(GRP_FEATURE)

      list(APPEND GEN_SO_THIRDPARTY_LIBRARYS Xrandr)

      find_library(GEN_XTST_LIB Xtst)
      if(GEN_XTST_LIB)
        list(APPEND GEN_SO_THIRDPARTY_LIBRARYS Xtst)
        add_definitions(-DLINUX_XTEST_ACTIVE)
      endif()

    endif()

  endif()

  if(GRP_FEATURE)

    if(GEN_LINUX_WAYLAND_ACTIVE)

      list(APPEND GEN_SO_THIRDPARTY_LIBRARYS wayland-client)
      list(APPEND GEN_SO_THIRDPARTY_LIBRARYS xkbcommon)

      if(GEN_GRP_USE_OPENGL_ES)

        list(APPEND GEN_SO_THIRDPARTY_LIBRARYS wayland-egl)

      endif()

    endif()

    if(GEN_GRP_USE_OPENGL_ES)

      list(APPEND GEN_SO_THIRDPARTY_LIBRARYS GLESv2)
      list(APPEND GEN_SO_THIRDPARTY_LIBRARYS EGL)

    endif()

  endif()


  if(LINUX_DIO_DBUS_FEATURE OR DIO_STREAMBLUETOOTHLE_FEATURE OR DIO_STREAMBLUETOOTH_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS dbus-1)

  endif()


  if(DIO_NOTIFICATIONS_MANAGER_FEATURE AND NOT LINUX_DIO_DBUS_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS dbus-1)

  endif()


  if(THIRDPARTYLIBRARIES_FFMPEG_FEATURE)

    # FFmpeg is compiled as GEN_TPL sources (no .a packages).
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS m)

  endif()


endif()


# ----------------------------------------
# Android
  
if(COMPILE_FOR_ANDROID32 OR COMPILE_FOR_ANDROID64)   

  list(APPEND GEN_SO_THIRDPARTY_LIBRARYS android)
  list(APPEND GEN_SO_THIRDPARTY_LIBRARYS log)

  if(SND_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS OpenSLES)

  endif()

   
  if(GEN_GRP_USE_OPENGL_ES)
    
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS GLESv3)
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS EGL)

  endif()


  if(DIO_CAMERA_FEATURE AND DIO_CAMERA_ANDROID_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS camera2ndk)
    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS mediandk)

  endif()


  if(DIO_MIC_FEATURE AND DIO_MIC_ANDROID_FEATURE)

    list(APPEND GEN_SO_THIRDPARTY_LIBRARYS aaudio)

  endif()


endif()



# ----------------------------------------
# Google Tests

if(GOOGLETEST_FEATURE)

  include(GoogleTest)

  if(GOOGLETEST_EXECFORDISCOVER_FEATURE)

    gtest_discover_tests(${CMAKE_PROJECT_NAME})

  endif()

endif()


include("${GEN_DIRECTORY}/Common/CMake/Main/GEN_Main_LibraryProvisioning.cmake")   


target_link_libraries(${CMAKE_PROJECT_NAME} PUBLIC ${GEN_SO_THIRDPARTY_LIBRARYS})

string(REPLACE ";" ", " _GEN_THIRDPARTY_LIBRARYS "${GEN_THIRDPARTY_LIBRARYS}")
string(REPLACE ";" ", " _GEN_SO_THIRDPARTY_LIBRARYS "${GEN_SO_THIRDPARTY_LIBRARYS}")

message(STATUS "[ GEN ThirdParty libraries in source : ${_GEN_THIRDPARTY_LIBRARYS} ]")    
message(STATUS "[ GEN ThirdParty libraries in binary : ${_GEN_SO_THIRDPARTY_LIBRARYS} ]")
