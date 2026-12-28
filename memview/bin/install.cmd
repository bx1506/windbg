@echo off
setlocal EnableExtensions
rem Install WinDbgMemViewer.dll (WinDbgX "Memory Viewer" UI extension).
rem Usage: install.cmd [target-dir]
rem Without arguments, detects existing WinDbgX UI extensions folders:
rem   Store version:    %LOCALAPPDATA%\Packages\Microsoft.WinDbg_8wekyb3d8bbwe\LocalCache\Local\DBG\UIExtensions
rem   Unpacked version: %LOCALAPPDATA%\dbg\UIExtensions

set "SRC=%~dp0WinDbgMemViewer.dll"
if not exist "%SRC%" (
  echo Extension DLL not found: "%SRC%"
  echo Build it first: powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\build.ps1"
  exit /b 1
)

if not "%~1"=="" (
  call :install "%~1" || exit /b 1
  goto :done
)

set "STORE_ROOT=%LOCALAPPDATA%\Packages\Microsoft.WinDbg_8wekyb3d8bbwe\LocalCache\Local\DBG"
set "XCOPY_ROOT=%LOCALAPPDATA%\dbg"
set "INSTALLED=0"

if exist "%STORE_ROOT%\" (
  call :install "%STORE_ROOT%\UIExtensions" || exit /b 1
  set "INSTALLED=1"
)
if exist "%XCOPY_ROOT%\" (
  call :install "%XCOPY_ROOT%\UIExtensions" || exit /b 1
  set "INSTALLED=1"
)

if "%INSTALLED%"=="0" (
  if exist "%LOCALAPPDATA%\Packages\Microsoft.WinDbg_8wekyb3d8bbwe\" (
    call :install "%STORE_ROOT%\UIExtensions" || exit /b 1
  ) else (
    call :install "%XCOPY_ROOT%\UIExtensions" || exit /b 1
  )
)

:done
echo.
echo Fully restart WinDbgX to load the extension.
exit /b 0

:install
set "DEST=%~1"
if not exist "%DEST%\" mkdir "%DEST%" || (
  echo Failed to create directory: "%DEST%"
  exit /b 1
)
copy /Y "%SRC%" "%DEST%\WinDbgMemViewer.dll" >nul || (
  echo Failed to copy to "%DEST%". Fully close WinDbgX and try again.
  exit /b 1
)
echo Installed: %DEST%\WinDbgMemViewer.dll
exit /b 0
