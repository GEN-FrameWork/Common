@echo off
setlocal EnableExtensions EnableDelayedExpansion

rem -----------------------------------------------------------------------------
rem GEN Framework - Android SDK / NDK installer for Windows
rem
rem Installs the Android development environment expected by GEN into:
rem   ThirdPartyLibraries\android-sdk
rem   ThirdPartyLibraries\android-ndk
rem   ThirdPartyLibraries\jdk          (Microsoft OpenJDK if host JDK missing/too old)
rem
rem The package/version set is shared with InstallAndroidNDK-SDK.bash through
rem AndroidPackages.cfg.
rem -----------------------------------------------------------------------------

set "SCRIPT_DIR=%~dp0"
for %%I in ("%SCRIPT_DIR%..\..\..") do set "GEN_ROOT=%%~fI"
set "THIRDPARTY_DIR=%GEN_ROOT%\ThirdPartyLibraries"
set "CONFIG_FILE=%SCRIPT_DIR%AndroidPackages.cfg"
set "SDK_ROOT=%THIRDPARTY_DIR%\android-sdk"
set "NDK_ROOT=%THIRDPARTY_DIR%\android-ndk"
set "JDK_ROOT=%THIRDPARTY_DIR%\jdk"
rem Keep staging on the same volume as ThirdPartyLibraries. cmd.exe MOVE cannot
rem move directories across volumes (for example, from %TEMP% on C: to E:).
set "TMP_ROOT=%THIRDPARTY_DIR%\.gen-android-install-%RANDOM%-%RANDOM%"

set "FORCE=0"
set "CHECK_ONLY=0"
set "INSTALL_SDK=1"
set "INSTALL_NDK=1"

if not exist "%CONFIG_FILE%" (
  echo [GEN Android] ERROR: Configuration file not found: %CONFIG_FILE%
  exit /b 1
)

for /f "usebackq eol=# tokens=1,* delims==" %%A in ("%CONFIG_FILE%") do (
  if not "%%A"=="" set "%%A=%%B"
)

:parse_args
if "%~1"=="" goto args_done
if /I "%~1"=="--check"    set "CHECK_ONLY=1"& shift & goto parse_args
if /I "%~1"=="--force"    set "FORCE=1"& shift & goto parse_args
if /I "%~1"=="--sdk-only" set "INSTALL_NDK=0"& shift & goto parse_args
if /I "%~1"=="--ndk-only" set "INSTALL_SDK=0"& shift & goto parse_args
if /I "%~1"=="-h"         goto help
if /I "%~1"=="--help"     goto help
echo [GEN Android] ERROR: Unknown option: %~1
exit /b 1

:args_done
call :RequireConfig SDK_PLATFORM_TOOLS_MIN || exit /b 1
call :RequireConfig SDK_BUILD_TOOLS_1 || exit /b 1
call :RequireConfig SDK_BUILD_TOOLS_2 || exit /b 1
call :RequireConfig SDK_PLATFORM_1 || exit /b 1
call :RequireConfig SDK_PLATFORM_2 || exit /b 1
call :RequireConfig SDK_PLATFORM_3 || exit /b 1
call :RequireConfig NDK_REVISION || exit /b 1
call :RequireConfig NDK_RELEASE || exit /b 1
call :RequireConfig CMDLINE_TOOLS_WINDOWS_URL || exit /b 1
call :RequireConfig CMDLINE_TOOLS_WINDOWS_SHA256 || exit /b 1
call :RequireConfig NDK_WINDOWS_URL || exit /b 1
call :RequireConfig NDK_WINDOWS_SHA1 || exit /b 1
call :RequireConfig JDK_MIN_MAJOR || exit /b 1
call :RequireConfig JDK_VERSION || exit /b 1
call :RequireConfig JDK_WINDOWS_URL || exit /b 1
call :RequireConfig JDK_WINDOWS_SHA256 || exit /b 1

where powershell.exe >nul 2>&1 || (
  echo [GEN Android] ERROR: PowerShell is required.
  exit /b 1
)

mkdir "%TMP_ROOT%" >nul 2>&1

call :RunInstall
set "EXIT_CODE=%ERRORLEVEL%"
call :Cleanup
rem Use "exit" (not "exit /b") so the process ends even when this script is
rem invoked in ways where exit /b would fall through into the subroutine bodies.
exit %EXIT_CODE%

:RunInstall
echo [GEN Android] ThirdPartyLibraries root: %THIRDPARTY_DIR%
echo [GEN Android] Android SDK target    : %SDK_ROOT%
echo [GEN Android] Android NDK target    : %NDK_ROOT%
echo [GEN Android] Bundled JDK target    : %JDK_ROOT% ^(min major %JDK_MIN_MAJOR%^)

call :EnsureJDK || exit /b 1

if "%INSTALL_SDK%"=="1" (
  if "%CHECK_ONLY%"=="0" (
    call :InstallCommandLineTools || exit /b 1
    call :InstallSDKPackages || exit /b 1
  )
  call :ValidateSDK || exit /b 1
)
if "%INSTALL_NDK%"=="1" (
  if "%CHECK_ONLY%"=="0" (
    call :InstallNDK || exit /b 1
  )
  call :ValidateNDK || exit /b 1
)

echo [GEN Android] Android environment is ready for GEN Framework.
exit /b 0

:RequireConfig
if not defined %~1 (
  echo [GEN Android] ERROR: Missing %~1 in AndroidPackages.cfg
  exit /b 1
)
exit /b 0

:GetJavaMajor
rem Usage: call :GetJavaMajor "C:\path\java.exe"  -> sets JAVA_MAJOR
set "JAVA_MAJOR="
set "JAVA_VER_RAW="
set "JAVA_BIN=%~1"
if not exist "%JAVA_BIN%" exit /b 1
set "JAVA_VER_FILE=%TMP_ROOT%\java_version.txt"
"%JAVA_BIN%" -version >"%JAVA_VER_FILE%" 2>&1
if not exist "%JAVA_VER_FILE%" exit /b 1
for /f "tokens=3 delims= " %%V in ('findstr /I /C:"version" "%JAVA_VER_FILE%"') do (
  if not defined JAVA_VER_RAW set "JAVA_VER_RAW=%%~V"
)
if not defined JAVA_VER_RAW exit /b 1
for /f "tokens=1 delims=." %%M in ("%JAVA_VER_RAW%") do set "JAVA_MAJOR=%%M"
if not defined JAVA_MAJOR exit /b 1
exit /b 0

:UseJdkHome
set "JAVA_HOME=%~1"
if not exist "%JAVA_HOME%\bin\java.exe" (
  echo [GEN Android] ERROR: Invalid JDK home ^(java.exe missing^): %JAVA_HOME%
  exit /b 1
)
set "PATH=%JAVA_HOME%\bin;%PATH%"
call :GetJavaMajor "%JAVA_HOME%\bin\java.exe" || exit /b 1
echo [GEN Android] Using JDK: %JAVA_HOME% ^(major %JAVA_MAJOR%^)
exit /b 0

:InstallBundledJDK
echo [GEN Android] Downloading Microsoft OpenJDK %JDK_VERSION% ...
set "JDK_ARCHIVE=%TMP_ROOT%\microsoft-jdk-windows.zip"
set "JDK_EXTRACT=%TMP_ROOT%\jdk-extract"
call :Download "%JDK_WINDOWS_URL%" "%JDK_ARCHIVE%" || exit /b 1
echo [GEN Android] Verifying Microsoft OpenJDK SHA-256...
call :VerifySHA256 "%JDK_ARCHIVE%" "%JDK_WINDOWS_SHA256%" || exit /b 1

if exist "%JDK_EXTRACT%" rmdir /s /q "%JDK_EXTRACT%"
mkdir "%JDK_EXTRACT%" >nul 2>&1
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
  "Expand-Archive -LiteralPath '%JDK_ARCHIVE%' -DestinationPath '%JDK_EXTRACT%' -Force"
if errorlevel 1 exit /b 1

set "FOUND_JAVA="
for /f "usebackq delims=" %%J in (`powershell.exe -NoProfile -Command "Get-ChildItem -LiteralPath '%JDK_EXTRACT%' -Recurse -Filter java.exe | Select-Object -First 1 -ExpandProperty FullName"`) do set "FOUND_JAVA=%%J"
if not defined FOUND_JAVA (
  echo [GEN Android] ERROR: Unexpected JDK archive layout ^(java.exe not found^).
  exit /b 1
)
for %%I in ("%FOUND_JAVA%\..") do set "JDK_HOME_SRC=%%~fI"
for %%I in ("%JDK_HOME_SRC%\..") do set "JDK_HOME_SRC=%%~fI"

if exist "%JDK_ROOT%" rmdir /s /q "%JDK_ROOT%"
move /Y "%JDK_HOME_SRC%" "%JDK_ROOT%" >nul
if errorlevel 1 (
  echo [GEN Android] ERROR: Could not install bundled JDK to %JDK_ROOT%
  exit /b 1
)
if not exist "%JDK_ROOT%\bin\java.exe" (
  echo [GEN Android] ERROR: Bundled JDK was not installed correctly: %JDK_ROOT%
  exit /b 1
)
echo [GEN Android] Installed bundled JDK at %JDK_ROOT%
exit /b 0

:EnsureJDK
set "JAVA_MAJOR="
set "JDK_READY=0"
where java.exe >nul 2>&1
if errorlevel 1 goto EnsureJDK_TryBundled
for /f "delims=" %%J in ('where java.exe') do (
  if "!JDK_READY!"=="0" (
    call :GetJavaMajor "%%J"
    if defined JAVA_MAJOR if !JAVA_MAJOR! GEQ %JDK_MIN_MAJOR% (
      for %%I in ("%%J\..") do set "JAVA_HOME_CAND=%%~fI"
      for %%I in ("!JAVA_HOME_CAND!\..") do set "JAVA_HOME_CAND=%%~fI"
      call :UseJdkHome "!JAVA_HOME_CAND!"
      if not errorlevel 1 set "JDK_READY=1"
    )
    if defined JAVA_MAJOR if !JAVA_MAJOR! LSS %JDK_MIN_MAJOR% (
      echo [GEN Android] WARNING: Host JDK major !JAVA_MAJOR! at %%J is older than required minimum %JDK_MIN_MAJOR%.
    )
  )
)
if "%JDK_READY%"=="1" goto EnsureJDK_Done

:EnsureJDK_TryBundled
if not exist "%JDK_ROOT%\bin\java.exe" goto EnsureJDK_Install
if not "%FORCE%"=="0" goto EnsureJDK_Install
call :GetJavaMajor "%JDK_ROOT%\bin\java.exe"
if defined JAVA_MAJOR if !JAVA_MAJOR! GEQ %JDK_MIN_MAJOR% (
  call :UseJdkHome "%JDK_ROOT%"
  if not errorlevel 1 set "JDK_READY=1"
)
if "%JDK_READY%"=="1" goto EnsureJDK_Done

:EnsureJDK_Install
if "%CHECK_ONLY%"=="1" (
  echo [GEN Android] ERROR: No suitable JDK ^>= %JDK_MIN_MAJOR% found. Run without --check to install Microsoft OpenJDK %JDK_VERSION%.
  exit /b 1
)
call :InstallBundledJDK || exit /b 1
call :UseJdkHome "%JDK_ROOT%" || exit /b 1
set "JDK_READY=1"

:EnsureJDK_Done
if not "%JDK_READY%"=="1" exit /b 1
exit /b 0

:Download
set "DL_URL=%~1"
set "DL_FILE=%~2"
echo [GEN Android] Downloading %DL_URL%
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ProgressPreference='SilentlyContinue'; Invoke-WebRequest -UseBasicParsing -Uri '%DL_URL%' -OutFile '%DL_FILE%'"
if errorlevel 1 exit /b 1
exit /b 0

:VerifySHA256
set "HASH_FILE=%~1"
set "EXPECTED_HASH=%~2"
for /f "usebackq delims=" %%H in (`powershell.exe -NoProfile -Command "(Get-FileHash -Algorithm SHA256 -LiteralPath '%HASH_FILE%').Hash.ToLowerInvariant()"`) do set "ACTUAL_HASH=%%H"
if /I not "!ACTUAL_HASH!"=="%EXPECTED_HASH%" (
  echo [GEN Android] ERROR: SHA-256 mismatch for %HASH_FILE%
  echo [GEN Android]        Expected: %EXPECTED_HASH%
  echo [GEN Android]        Actual  : !ACTUAL_HASH!
  exit /b 1
)
exit /b 0

:VerifySHA1
set "HASH_FILE=%~1"
set "EXPECTED_HASH=%~2"
for /f "usebackq delims=" %%H in (`powershell.exe -NoProfile -Command "(Get-FileHash -Algorithm SHA1 -LiteralPath '%HASH_FILE%').Hash.ToLowerInvariant()"`) do set "ACTUAL_HASH=%%H"
if /I not "!ACTUAL_HASH!"=="%EXPECTED_HASH%" (
  echo [GEN Android] ERROR: SHA-1 mismatch for %HASH_FILE%
  echo [GEN Android]        Expected: %EXPECTED_HASH%
  echo [GEN Android]        Actual  : !ACTUAL_HASH!
  exit /b 1
)
exit /b 0

:InstallCommandLineTools
set "SDKMANAGER=%SDK_ROOT%\cmdline-tools\latest\bin\sdkmanager.bat"
if exist "%SDKMANAGER%" if "%FORCE%"=="0" (
  echo [GEN Android] Android Command-line Tools already installed.
  exit /b 0
)

set "CMD_ARCHIVE=%TMP_ROOT%\commandlinetools-win.zip"
set "CMD_EXTRACT=%TMP_ROOT%\cmdline-tools-extract"
call :Download "%CMDLINE_TOOLS_WINDOWS_URL%" "%CMD_ARCHIVE%" || exit /b 1
echo [GEN Android] Verifying Android Command-line Tools SHA-256...
call :VerifySHA256 "%CMD_ARCHIVE%" "%CMDLINE_TOOLS_WINDOWS_SHA256%" || exit /b 1

if exist "%CMD_EXTRACT%" rmdir /s /q "%CMD_EXTRACT%"
mkdir "%CMD_EXTRACT%" >nul 2>&1
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath '%CMD_ARCHIVE%' -DestinationPath '%CMD_EXTRACT%' -Force"
if errorlevel 1 exit /b 1
if not exist "%CMD_EXTRACT%\cmdline-tools\bin\sdkmanager.bat" (
  echo [GEN Android] ERROR: Unexpected Command-line Tools archive layout.
  exit /b 1
)

if not exist "%SDK_ROOT%\cmdline-tools" mkdir "%SDK_ROOT%\cmdline-tools" >nul 2>&1
if exist "%SDK_ROOT%\cmdline-tools\latest" rmdir /s /q "%SDK_ROOT%\cmdline-tools\latest"
move "%CMD_EXTRACT%\cmdline-tools" "%SDK_ROOT%\cmdline-tools\latest" >nul
if errorlevel 1 exit /b 1
if not exist "%SDKMANAGER%" (
  echo [GEN Android] ERROR: sdkmanager was not installed correctly.
  exit /b 1
)
exit /b 0

:InstallSDKPackages
set "SDKMANAGER=%SDK_ROOT%\cmdline-tools\latest\bin\sdkmanager.bat"
if not exist "%SDKMANAGER%" (
  echo [GEN Android] ERROR: sdkmanager not found: %SDKMANAGER%
  exit /b 1
)

echo [GEN Android] Accepting Android SDK licenses ^(non-interactive^) ...
call :SeedAndroidLicenses || exit /b 1
rem Also feed 'y' through cmd (PowerShell pipes do not reach the Java process inside sdkmanager.bat).
set "YES_FILE=%TMP_ROOT%\yes.txt"
if not exist "%TMP_ROOT%" mkdir "%TMP_ROOT%" >nul 2>&1
(
  for /L %%Y in (1,1,120) do @echo y
) > "%YES_FILE%"
if exist "%YES_FILE%" (
  type "%YES_FILE%" | "%SDKMANAGER%" --sdk_root="%SDK_ROOT%" --licenses >nul 2>&1
)
rem sdkmanager --licenses may return non-zero after stdin closes; continue with seeded licenses.

echo [GEN Android] Installing required Android SDK packages...
if exist "%YES_FILE%" (
  type "%YES_FILE%" | "%SDKMANAGER%" --sdk_root="%SDK_ROOT%" "platform-tools" "build-tools;%SDK_BUILD_TOOLS_1%" "build-tools;%SDK_BUILD_TOOLS_2%" "platforms;android-%SDK_PLATFORM_1%" "platforms;android-%SDK_PLATFORM_2%" "platforms;android-%SDK_PLATFORM_3%"
) else (
  "%SDKMANAGER%" --sdk_root="%SDK_ROOT%" "platform-tools" "build-tools;%SDK_BUILD_TOOLS_1%" "build-tools;%SDK_BUILD_TOOLS_2%" "platforms;android-%SDK_PLATFORM_1%" "platforms;android-%SDK_PLATFORM_2%" "platforms;android-%SDK_PLATFORM_3%"
)
if errorlevel 1 (
  echo [GEN Android] ERROR: sdkmanager package install failed.
  exit /b 1
)
exit /b 0

:SeedAndroidLicenses
rem Pre-accept Android SDK licenses for non-interactive Windows installs.
rem Hashes must match current cmdline-tools (verified against sdkmanager --licenses).
set "LIC_DIR=%SDK_ROOT%\licenses"
if not exist "%LIC_DIR%" mkdir "%LIC_DIR%" >nul 2>&1
> "%LIC_DIR%\android-sdk-license" (
  echo.
  echo 24333f8a63b6825ea9c5514f83c2829b004d1fee
)
> "%LIC_DIR%\android-sdk-preview-license" (
  echo.
  echo 84831b9409646a918e30573bab4c9c91346d8abd
)
> "%LIC_DIR%\android-sdk-arm-dbt-license" (
  echo.
  echo 859f317696f67ef3d7f30a50a5560e7834b43903
)
> "%LIC_DIR%\android-googletv-license" (
  echo.
  echo 601085b94cd77f0b54ff86406957099ebe79c4d6
)
> "%LIC_DIR%\android-googlexr-license" (
  echo.
  echo ceff83576aac4f7f37cb98fe189e9fb3c49d3b81
)
> "%LIC_DIR%\google-gdk-license" (
  echo.
  echo 33b6a2b64607f11b759f320ef9dff4ae5c47d97a
)
> "%LIC_DIR%\intel-android-extra-license" (
  echo.
  echo d975f751698a77b662f1254ddbeed3901e976f5a
)
> "%LIC_DIR%\mips-android-sysimage-license" (
  echo.
  echo e9acab5b5fbb560a72cfaecce8946896ff6aab9d
)
> "%LIC_DIR%\microxr-sysimage-license" (
  echo.
  echo 3a7848b1d7366ca5cfa0be477627644ca73f47e3
)
exit /b 0

:ReadProperty
set "PROP_FILE=%~1"
set "PROP_KEY=%~2"
set "PROP_VALUE="
if not exist "%PROP_FILE%" exit /b 1
for /f "usebackq delims=" %%V in (`powershell.exe -NoProfile -Command "$k='%PROP_KEY%'; foreach ($line in Get-Content -LiteralPath '%PROP_FILE%') { if ($line -match ('^\s*' + [regex]::Escape($k) + '\s*=')) { ($line -split '=',2)[1].Trim(); break } }"`) do set "PROP_VALUE=%%V"
if not defined PROP_VALUE exit /b 1
exit /b 0

:ValidateSDK
set "SDKMANAGER=%SDK_ROOT%\cmdline-tools\latest\bin\sdkmanager.bat"
if not exist "%SDKMANAGER%" (
  echo [GEN Android] ERROR: sdkmanager not found: %SDKMANAGER%
  exit /b 1
)
call :ReadProperty "%SDK_ROOT%\platform-tools\source.properties" "Pkg.Revision" || (
  echo [GEN Android] ERROR: Could not read platform-tools version.
  exit /b 1
)
set "PLATFORM_TOOLS_VERSION=!PROP_VALUE!"
powershell.exe -NoProfile -Command "if ([version]'!PLATFORM_TOOLS_VERSION!' -lt [version]'%SDK_PLATFORM_TOOLS_MIN%') { exit 1 }"
if errorlevel 1 (
  echo [GEN Android] ERROR: platform-tools !PLATFORM_TOOLS_VERSION! is older than required minimum %SDK_PLATFORM_TOOLS_MIN%
  exit /b 1
)
if not exist "%SDK_ROOT%\build-tools\%SDK_BUILD_TOOLS_1%" (
  echo [GEN Android] ERROR: Missing Android build-tools %SDK_BUILD_TOOLS_1%
  exit /b 1
)
if not exist "%SDK_ROOT%\build-tools\%SDK_BUILD_TOOLS_2%" (
  echo [GEN Android] ERROR: Missing Android build-tools %SDK_BUILD_TOOLS_2%
  exit /b 1
)
for %%A in (%SDK_PLATFORM_1% %SDK_PLATFORM_2% %SDK_PLATFORM_3%) do (
  if not exist "%SDK_ROOT%\platforms\android-%%A" (
    echo [GEN Android] ERROR: Missing Android platform android-%%A
    exit /b 1
  )
)
echo [GEN Android] Android SDK validation OK ^(platform-tools !PLATFORM_TOOLS_VERSION!^).
exit /b 0

:InstallNDK
set "CURRENT_NDK="
if exist "%NDK_ROOT%\source.properties" (
  call :ReadProperty "%NDK_ROOT%\source.properties" "Pkg.Revision"
  if not errorlevel 1 set "CURRENT_NDK=!PROP_VALUE!"
  if "!CURRENT_NDK!"=="%NDK_REVISION%" if "%FORCE%"=="0" (
    echo [GEN Android] Android NDK %NDK_REVISION% ^(%NDK_RELEASE%^) already installed.
    exit /b 0
  )
  if "%FORCE%"=="0" (
    echo [GEN Android] ERROR: Android NDK already exists with revision '!CURRENT_NDK!'. Re-run with --force to replace it.
    exit /b 1
  )
) else if exist "%NDK_ROOT%" (
  if "%FORCE%"=="0" (
    echo [GEN Android] ERROR: Android NDK directory exists but source.properties is missing. Re-run with --force to replace it.
    exit /b 1
  )
)

set "NDK_ARCHIVE=%TMP_ROOT%\android-ndk-%NDK_RELEASE%-windows.zip"
set "NDK_EXTRACT=%TMP_ROOT%\ndk-extract"
call :Download "%NDK_WINDOWS_URL%" "%NDK_ARCHIVE%" || exit /b 1
echo [GEN Android] Verifying Android NDK SHA-1...
call :VerifySHA1 "%NDK_ARCHIVE%" "%NDK_WINDOWS_SHA1%" || exit /b 1

if exist "%NDK_EXTRACT%" rmdir /s /q "%NDK_EXTRACT%"
mkdir "%NDK_EXTRACT%" >nul 2>&1
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath '%NDK_ARCHIVE%' -DestinationPath '%NDK_EXTRACT%' -Force"
if errorlevel 1 exit /b 1
if not exist "%NDK_EXTRACT%\android-ndk-%NDK_RELEASE%\source.properties" (
  echo [GEN Android] ERROR: Unexpected Android NDK archive layout.
  exit /b 1
)
if exist "%NDK_ROOT%" rmdir /s /q "%NDK_ROOT%"
move "%NDK_EXTRACT%\android-ndk-%NDK_RELEASE%" "%NDK_ROOT%" >nul
if errorlevel 1 exit /b 1
exit /b 0

:ValidateNDK
if not exist "%NDK_ROOT%\source.properties" (
  echo [GEN Android] ERROR: Android NDK source.properties not found: %NDK_ROOT%
  exit /b 1
)
call :ReadProperty "%NDK_ROOT%\source.properties" "Pkg.Revision" || exit /b 1
if not "!PROP_VALUE!"=="%NDK_REVISION%" (
  echo [GEN Android] ERROR: Android NDK revision is '!PROP_VALUE!'; expected '%NDK_REVISION%'.
  exit /b 1
)
if not exist "%NDK_ROOT%\build\cmake\android.toolchain.cmake" (
  echo [GEN Android] ERROR: Android NDK CMake toolchain file is missing.
  exit /b 1
)
if not exist "%NDK_ROOT%\toolchains\llvm\prebuilt" (
  echo [GEN Android] ERROR: Android NDK LLVM prebuilt toolchain is missing.
  exit /b 1
)
echo [GEN Android] Android NDK validation OK ^(%NDK_REVISION% / %NDK_RELEASE%^).
exit /b 0

:Cleanup
if exist "%TMP_ROOT%" rmdir /s /q "%TMP_ROOT%"
exit /b 0

:failed
call :Cleanup
exit /b 1

:help
echo GEN Framework Android environment installer ^(Windows^)
echo.
echo Usage:
echo   InstallAndroidNDK-SDK.bat [options]
echo.
echo Options:
echo   --check       Validate the current SDK/NDK installation; do not download.
echo   --force       Replace an existing SDK bootstrap/NDK when required.
echo   --sdk-only    Install or validate only the Android SDK.
echo   --ndk-only    Install or validate only the Android NDK.
echo   -h, --help    Show this help.
echo.
echo Licenses:
echo   Android SDK licenses are accepted automatically ^(non-interactive^).
echo.
echo JDK:
echo   Ensures a JDK ^>= JDK_MIN_MAJOR from AndroidPackages.cfg. Uses the host
echo   JDK when suitable; otherwise installs Microsoft OpenJDK under
echo   ThirdPartyLibraries\jdk.
exit /b 0
