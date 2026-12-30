# --------------------------------------------------------------------
# GEN_Main_STM32_Features.cmake
# Main: STM32 feature defaults for smoke builds
#
# Included at the start of GEN_Main_Dependencies.cmake, before option()
# calls. Cache FORCE keeps desktop internet, zip and TLS off on STM32.
# UART, SPI, I2C, GPIO and USB stay under application control.
# --------------------------------------------------------------------

if(COMPILE_FOR_STM32)

  set(XFILE_FEATURE                         ON  CACHE BOOL "XFile" FORCE)
  set(XSYSTEM_FEATURE                       ON  CACHE BOOL "System functions" FORCE)
  set(XSLEEP_FEATURE                        ON  CACHE BOOL "Sleep functions" FORCE)
  set(XTRACE_NOINTERNET_FEATURE             ON  CACHE BOOL "No need for trace dependencies with Internet" FORCE)

  set(XFILE_ZIP_FEATURE                     OFF CACHE BOOL "XFile Zip format" FORCE)
  set(DIO_PUBLICINTERNETIP_FEATURE          OFF CACHE BOOL "Public Internet IP" FORCE)
  set(DIO_STREAMTCPIP_FEATURE               OFF CACHE BOOL "Stream TCPIP" FORCE)
  set(DIO_STREAMUDP_FEATURE                 OFF CACHE BOOL "Stream UDP" FORCE)
  set(DIO_STREAMICMP_FEATURE                OFF CACHE BOOL "Stream ICMP" FORCE)
  set(DIO_STREAMTLS_FEATURE                 OFF CACHE BOOL "Data Input/Output Stream TLS" FORCE)
  set(DIO_STREAMTLS12_FEATURE               OFF CACHE BOOL "TLS 1.2 (RFC 5246)" FORCE)
  set(DIO_WEBCLIENT_FEATURE                 OFF CACHE BOOL "Web Client" FORCE)
  set(DIO_WEBSERVER_FEATURE                 OFF CACHE BOOL "Web Server" FORCE)
  set(DIO_PING_FEATURE                      OFF CACHE BOOL "Ping" FORCE)
  set(DIO_DNSPROTOCOL_FEATURE               OFF CACHE BOOL "DNS Protocol" FORCE)
  set(DIO_DNSRESOLVER_FEATURE               OFF CACHE BOOL "DNS Resolver" FORCE)
  set(DIO_NOTIFICATIONS_MANAGER_FEATURE     OFF CACHE BOOL "Notifications Manager" FORCE)
endif()
