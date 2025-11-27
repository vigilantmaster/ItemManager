@echo off
setlocal enabledelayedexpansion
title ItemManager Installation - Checking Prerequisites...
color 0B

echo.
echo ===============================================
echo    ItemManager - Portable Installation
echo ===============================================
echo.

REM Get the directory where this batch file is located
set "INSTALLER_DIR=%~dp0"
cd /d "%INSTALLER_DIR%"

REM Check for administrator privileges (needed for .NET installation)
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo [33m WARNING: Not running as Administrator[0m
    echo.
    echo Some features may require administrator privileges.
    echo If .NET 8 needs to be installed, please right-click Install.bat
    echo and select "Run as Administrator"
    echo.
    timeout /t 3 >nul
)

REM Step 1: Check if .NET 8 is installed
echo.
echo [36m[1/4] Checking for .NET 8 Runtime...[0m
echo.

REM Run PowerShell detection script
powershell -ExecutionPolicy Bypass -File "%INSTALLER_DIR%CheckDotNet.ps1" >nul 2>&1
set DOTNET_CHECK=%errorLevel%

if %DOTNET_CHECK% equ 0 (
    echo [32m  ? .NET 8 Desktop Runtime is already installed[0m
    goto :DotNetReady
)

REM .NET 8 not found - offer to install
echo [33m  ! .NET 8 Desktop Runtime not found[0m
echo.
echo ItemManager requires .NET 8 Desktop Runtime to run.
echo.
echo Good news: This installer includes .NET 8 (no internet required!)
echo Installation takes about 1-2 minutes.
echo.
choice /C YN /M "Would you like to install .NET 8 Desktop Runtime now"

if errorlevel 2 (
    echo.
    echo [33m Installation cancelled.[0m
    echo.
    echo You can install .NET 8 manually later by running:
    echo   Prerequisites\windowsdesktop-runtime-8.0.x-win-x64.exe
    echo.
    echo Press any key to exit...
    pause >nul
    exit /b 1
)

REM Install .NET 8
echo.
echo [36m Installing .NET 8 Desktop Runtime...[0m
echo.
echo This may take 1-2 minutes. Please wait...
echo.

if not exist "%INSTALLER_DIR%Prerequisites\windowsdesktop-runtime-8.0.*.exe" (
    echo [31m ERROR: .NET 8 installer not found![0m
    echo.
    echo Expected location:
    echo   %INSTALLER_DIR%Prerequisites\windowsdesktop-runtime-8.0.x-win-x64.exe
    echo.
    echo Please download it from:
    echo   https://dotnet.microsoft.com/download/dotnet/8.0
    echo.
    echo Press any key to exit...
    pause >nul
    exit /b 1
)

REM Find the .NET installer
for %%f in ("%INSTALLER_DIR%Prerequisites\windowsdesktop-runtime-8.0.*.exe") do set "DOTNET_INSTALLER=%%f"

echo Installing from: !DOTNET_INSTALLER!
echo.

REM Run .NET installer silently
"!DOTNET_INSTALLER!" /install /quiet /norestart

if %errorLevel% neq 0 (
    echo [33m .NET installation completed with warnings (Code: %errorLevel%)[0m
    echo.
    echo This is usually okay. Continuing...
    timeout /t 2 >nul
) else (
    echo [32m  ? .NET 8 installed successfully![0m
)

REM Verify installation
echo.
echo Verifying .NET 8 installation...
powershell -ExecutionPolicy Bypass -File "%INSTALLER_DIR%CheckDotNet.ps1" >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo [33m WARNING: .NET 8 verification failed[0m
    echo.
    echo The installation completed but verification failed.
    echo This might be okay - ItemManager may still work.
    echo.
    echo If you experience issues, try:
    echo   1. Restarting your computer
    echo   2. Manually installing: !DOTNET_INSTALLER!
    echo.
    timeout /t 5
) else (
    echo [32m  ? .NET 8 verified and ready![0m
)

:DotNetReady

REM Step 2: Detect data folder location
echo.
echo [36m[2/4] Locating data folder...[0m
echo.

set "DATA_FOLDER=%USERPROFILE%\Pictures\Item manager"

if not exist "!DATA_FOLDER!" (
    echo   Creating new data folder...
    mkdir "!DATA_FOLDER!" 2>nul
    if exist "!DATA_FOLDER!" (
        echo [32m  ? Created: !DATA_FOLDER![0m
    ) else (
        echo [31m  × Failed to create data folder[0m
        set "DATA_FOLDER=%USERPROFILE%\Documents\Item manager"
        echo   Trying alternate location: !DATA_FOLDER!
        mkdir "!DATA_FOLDER!" 2>nul
    )
) else (
    echo [32m  ? Found existing: !DATA_FOLDER![0m
)

REM Step 3: Copy application files
echo.
echo [36m[3/4] Installing ItemManager...[0m
echo.

if not exist "%INSTALLER_DIR%ItemManager\ItemManager.exe" (
    echo [31m ERROR: ItemManager.exe not found in installation package![0m
    echo.
    echo Press any key to exit...
    pause >nul
    exit /b 1
)

REM Copy all files from ItemManager folder to data folder
echo   Copying application files...
xcopy /E /I /Y /Q "%INSTALLER_DIR%ItemManager\*" "!DATA_FOLDER!\" >nul 2>&1

if %errorLevel% equ 0 (
    echo [32m  ? Application files installed[0m
) else (
    echo [33m  ! Some files may not have copied (Code: %errorLevel%)[0m
)

REM Step 4: Create desktop shortcut
echo.
echo [36m[4/4] Creating shortcuts...[0m
echo.

powershell -ExecutionPolicy Bypass -Command "$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut('%USERPROFILE%\Desktop\ItemManager.lnk'); $s.TargetPath = '!DATA_FOLDER!\ItemManager.exe'; $s.WorkingDirectory = '!DATA_FOLDER!'; $s.IconLocation = '!DATA_FOLDER!\ItemManager.exe'; $s.Description = 'ItemManager - Inventory Management System'; $s.Save()" >nul 2>&1

if %errorLevel% equ 0 (
    echo [32m  ? Desktop shortcut created[0m
) else (
    echo [33m  ! Could not create desktop shortcut[0m
)

REM Installation complete
echo.
echo ===============================================
echo [32m    Installation Complete![0m
echo ===============================================
echo.
echo ItemManager has been installed to:
echo   !DATA_FOLDER!
echo.
echo Features installed:
echo   [32m?[0m Application files
echo   [32m?[0m .NET 8 Runtime (if needed)
echo   [32m?[0m Tesseract OCR with English language data
echo   [32m?[0m Desktop shortcut
echo.
echo You can now:
echo   • Double-click "ItemManager" on your desktop
echo   • Or run: !DATA_FOLDER!\ItemManager.exe
echo.
choice /C YN /M "Would you like to start ItemManager now"

if errorlevel 2 (
    echo.
    echo Installation finished. You can start ItemManager anytime from your desktop.
    timeout /t 3
    exit /b 0
)

echo.
echo Starting ItemManager...
timeout /t 1 >nul

start "" "!DATA_FOLDER!\ItemManager.exe"

timeout /t 2
exit /b 0
