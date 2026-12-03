@echo off
setlocal

set "TOOLS_DIR=%~dp0"
if "%TOOLS_DIR:~-1%"=="\" set "TOOLS_DIR=%TOOLS_DIR:~0,-1%"

echo ==============================================================
echo   Antigravity One-Click Chinese Localization and Proxy Fix
echo ==============================================================
echo.

echo [1/4] Stopping running Antigravity processes...
taskkill /F /T /IM Antigravity.exe >nul 2>&1
taskkill /F /T /IM language_server.exe >nul 2>&1
set "WAIT_TRIES=0"
:wait_stop
set "STILL_RUNNING=0"
tasklist /FI "IMAGENAME eq Antigravity.exe" /NH 2>nul | findstr /I /C:"Antigravity.exe" >nul 2>&1
if not errorlevel 1 set "STILL_RUNNING=1"
tasklist /FI "IMAGENAME eq language_server.exe" /NH 2>nul | findstr /I /C:"language_server.exe" >nul 2>&1
if not errorlevel 1 set "STILL_RUNNING=1"
if "%STILL_RUNNING%"=="0" goto :stopped_ok
set /a WAIT_TRIES+=1
if %WAIT_TRIES% GEQ 20 (
    echo [ERROR] Antigravity processes did not exit in time. Please close them manually and retry.
    pause
    exit /b 1
)
taskkill /F /T /IM Antigravity.exe >nul 2>&1
taskkill /F /T /IM language_server.exe >nul 2>&1
powershell -NoProfile -Command "Start-Sleep -Milliseconds 500" >nul 2>&1
goto :wait_stop
:stopped_ok
echo [OK] All Antigravity processes stopped.
echo.

echo [2/4] Checking shortcuts and startup self-heal...
powershell -NoProfile -ExecutionPolicy Bypass -File "%TOOLS_DIR%\repoint-shortcuts.ps1"
if errorlevel 1 (
    echo [ERROR] Shortcut verification failed.
    pause
    exit /b 1
)

set "PY_EXE="
where python >nul 2>&1
if not errorlevel 1 set "PY_EXE=python"
if not defined PY_EXE (
    if exist "%LOCALAPPDATA%\Programs\Python\Python313\python.exe" (
        set "PY_EXE=%LOCALAPPDATA%\Programs\Python\Python313\python.exe"
    )
)
if not defined PY_EXE (
    echo [ERROR] Python not found in PATH or %LOCALAPPDATA%\Programs\Python\Python313\python.exe
    pause
    exit /b 1
)

echo.
echo [3/4] Checking version and applying Chinese patch...
"%PY_EXE%" "%TOOLS_DIR%\patcher.py" --no-launch --no-kill
if errorlevel 1 (
    echo.
    echo [ERROR] Localization patch failed.
    pause
    exit /b 1
)

if exist "%USERPROFILE%\.agy-shim" (
    rmdir /s /q "%USERPROFILE%\.agy-shim" >nul 2>&1
)

echo.
echo [4/4] Launching Antigravity with proxy...
call "%TOOLS_DIR%\launch-proxy.cmd"
if errorlevel 1 (
    echo [ERROR] Launch failed.
    pause
    exit /b 1
)

endlocal
