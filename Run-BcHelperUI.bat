@echo off
REM BC Container Helper UI Launcher Batch Script
REM Run this file as Administrator to launch the BC Helper UI

setlocal enabledelayedexpansion

echo ================================
echo BC Container Helper UI Launcher
echo ================================
echo.

REM Check if running as Administrator
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: This script must be run as Administrator
    echo Please right-click and select "Run as Administrator"
    pause
    exit /b 1
)

REM Set the path to the PowerShell script
set SCRIPT_DIR=%~dp0
set SCRIPT_PATH=%SCRIPT_DIR%Launch-BcHelperUI.ps1

REM Check if the script exists
if not exist "%SCRIPT_PATH%" (
    echo ERROR: Script not found at %SCRIPT_PATH%
    pause
    exit /b 1
)

REM Launch PowerShell with the script
echo Launching BC Helper UI...
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command "& '%SCRIPT_PATH%'"

if %errorlevel% neq 0 (
    echo.
    echo ERROR: Failed to launch the UI
    echo Error Code: %errorlevel%
    pause
)

endlocal
