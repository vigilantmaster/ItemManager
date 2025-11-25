@echo off
REM ============================================
REM ItemManager - Portable Installer
REM Run this on the target computer
REM ============================================

cls
color 0A
echo.
echo ============================================
echo   ItemManager - Installation Wizard
echo ============================================
echo.

REM Check if running as Administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo This installer needs Administrator privileges.
    echo Please right-click and select "Run as Administrator"
    echo.
    pause
    exit /b 1
)

echo [1/5] Checking system requirements...
echo.

REM Check Windows version
ver | findstr /i "10\." >nul
if %errorlevel% equ 0 (
    echo [OK] Windows 10 detected
    goto :check_dotnet
)
ver | findstr /i "11\." >nul
if %errorlevel% equ 0 (
    echo [OK] Windows 11 detected
    goto :check_dotnet
)
echo [WARNING] Unsupported Windows version detected
echo This app requires Windows 10 or later

:check_dotnet
echo.
echo [2/5] Checking .NET Runtime...
echo.

REM Check if .NET 8 Desktop Runtime is installed
dotnet --list-runtimes 2>nul | findstr "Microsoft.WindowsDesktop.App 8.0" >nul
if %errorlevel% equ 0 (
    echo [OK] .NET 8 Desktop Runtime is installed
    goto :install_app
)

echo [ERROR] .NET 8 Desktop Runtime is NOT installed!
echo.
echo This application requires .NET 8 Desktop Runtime.
echo.
echo Option 1: Download and install automatically (RECOMMENDED)
echo Option 2: Download manually and install
echo Option 3: Continue without .NET (app will not work)
echo.
choice /c 123 /n /m "Select option (1, 2, or 3): "

if errorlevel 3 goto :install_app
if errorlevel 2 goto :manual_download
if errorlevel 1 goto :auto_download

:auto_download
echo.
echo Downloading .NET 8 Desktop Runtime...
echo.

REM Download .NET 8 installer
set "DOTNET_URL=https://download.visualstudio.microsoft.com/download/pr/907765b0-2bf8-494e-93aa-5ef9553c5d68/a9308dc010617e6716c0e6abd53b05ce/windowsdesktop-runtime-8.0.11-win-x64.exe"
set "INSTALLER=%TEMP%\dotnet-desktop-runtime.exe"

powershell -Command "& {[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%DOTNET_URL%' -OutFile '%INSTALLER%'}"

if exist "%INSTALLER%" (
    echo.
    echo Installing .NET 8 Desktop Runtime...
    echo This may take a few minutes...
    echo.
    "%INSTALLER%" /install /quiet /norestart
    
    if %errorlevel% equ 0 (
        echo [OK] .NET Runtime installed successfully
        del "%INSTALLER%"
    ) else (
        echo [ERROR] Installation failed
        echo Please install manually from: https://dotnet.microsoft.com/download/dotnet/8.0
        pause
        exit /b 1
    )
) else (
    echo [ERROR] Download failed
    echo Please install manually from: https://dotnet.microsoft.com/download/dotnet/8.0
    pause
    exit /b 1
)

goto :install_app

:manual_download
echo.
echo Please download .NET 8 Desktop Runtime from:
echo https://dotnet.microsoft.com/download/dotnet/8.0
echo.
echo Click: ".NET Desktop Runtime 8.0.x - Windows x64"
echo Run the installer, then run this script again.
echo.
pause
exit /b 0

:install_app
echo.
echo [3/5] Installing ItemManager application...
echo.

REM Determine installation path
set "INSTALL_PATH=%ProgramFiles%\ItemManager"
set "DATA_PATH=%USERPROFILE%\Pictures\Item manager"

echo Application will be installed to:
echo %INSTALL_PATH%
echo.
echo Data will be stored in:
echo %DATA_PATH%
echo.

REM Check if data already exists
set "DATA_EXISTS=0"
if exist "%DATA_PATH%\Inventory.xlsx" (
    set "DATA_EXISTS=1"
    echo.
    echo ??????????????????????????????????????????????????????????
    echo ?  EXISTING DATA DETECTED!                               ?
    echo ??????????????????????????????????????????????????????????
    echo.
    echo Found existing inventory data at:
    echo %DATA_PATH%\Inventory.xlsx
    echo.
    echo Your existing data will be PRESERVED.
    echo The installer will NOT overwrite your inventory.
    echo.
)

choice /c YN /n /m "Continue with installation? (Y/N): "
if errorlevel 2 goto :cancel_install

REM Create installation directory
if not exist "%INSTALL_PATH%" mkdir "%INSTALL_PATH%"

REM Copy application files
echo.
echo Copying application files...
xcopy /E /I /Y /Q "%~dp0App\*" "%INSTALL_PATH%" >nul 2>&1

if %errorlevel% neq 0 (
    echo [ERROR] Failed to copy application files
    pause
    exit /b 1
)

echo [OK] Application files installed

REM Create data directory
echo.
echo [4/5] Setting up data directories...
echo.

if not exist "%DATA_PATH%" mkdir "%DATA_PATH%"
if not exist "%DATA_PATH%\Images" mkdir "%DATA_PATH%\Images"
if not exist "%DATA_PATH%\tessdata" mkdir "%DATA_PATH%\tessdata"

REM Copy data files ONLY if they don't already exist
if "%DATA_EXISTS%"=="0" (
    echo No existing data found. Copying sample/template files...
    
    if exist "%~dp0Data\Inventory.xlsx" (
        copy /Y "%~dp0Data\Inventory.xlsx" "%DATA_PATH%\" >nul 2>&1
        echo [OK] Inventory template copied
    )
) else (
    echo [SKIPPED] Inventory.xlsx already exists - preserving your data
)

REM Always update images if they exist in the package (user might have new images)
if exist "%~dp0Data\Images\*.*" (
    echo Updating images...
    xcopy /E /I /Y /Q "%~dp0Data\Images\*" "%DATA_PATH%\Images\" >nul 2>&1
    echo [OK] Images updated
)

REM Always copy tessdata (OCR language data)
if exist "%~dp0Data\tessdata" (
    xcopy /E /I /Y /Q "%~dp0Data\tessdata\*" "%DATA_PATH%\tessdata\" >nul 2>&1
    echo [OK] OCR language data copied
)

echo [OK] Data directories configured

REM Create desktop shortcut
echo.
echo [5/5] Creating shortcuts...
echo.

powershell -Command "$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut('%USERPROFILE%\Desktop\ItemManager.lnk'); $s.TargetPath = '%INSTALL_PATH%\ItemManager.exe'; $s.WorkingDirectory = '%INSTALL_PATH%'; $s.IconLocation = '%INSTALL_PATH%\ItemManager.exe'; $s.Description = 'ItemManager - Inventory Management'; $s.Save()"

if %errorlevel% equ 0 (
    echo [OK] Desktop shortcut created
)

REM Create Start Menu shortcut
powershell -Command "$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut('%APPDATA%\Microsoft\Windows\Start Menu\Programs\ItemManager.lnk'); $s.TargetPath = '%INSTALL_PATH%\ItemManager.exe'; $s.WorkingDirectory = '%INSTALL_PATH%'; $s.IconLocation = '%INSTALL_PATH%\ItemManager.exe'; $s.Description = 'ItemManager - Inventory Management'; $s.Save()"

if %errorlevel% equ 0 (
    echo [OK] Start Menu shortcut created
)

REM Create uninstaller
echo @echo off > "%INSTALL_PATH%\Uninstall.bat"
echo REM Uninstaller for ItemManager >> "%INSTALL_PATH%\Uninstall.bat"
echo. >> "%INSTALL_PATH%\Uninstall.bat"
echo echo ============================================ >> "%INSTALL_PATH%\Uninstall.bat"
echo echo   ItemManager Uninstaller >> "%INSTALL_PATH%\Uninstall.bat"
echo echo ============================================ >> "%INSTALL_PATH%\Uninstall.bat"
echo echo. >> "%INSTALL_PATH%\Uninstall.bat"
echo echo This will remove ItemManager from your computer. >> "%INSTALL_PATH%\Uninstall.bat"
echo echo. >> "%INSTALL_PATH%\Uninstall.bat"
echo echo Your data in Pictures\Item manager will NOT be deleted. >> "%INSTALL_PATH%\Uninstall.bat"
echo echo You can manually remove it later if desired. >> "%INSTALL_PATH%\Uninstall.bat"
echo echo. >> "%INSTALL_PATH%\Uninstall.bat"
echo choice /c YN /n /m "Continue with uninstall? (Y/N): " >> "%INSTALL_PATH%\Uninstall.bat"
echo if errorlevel 2 goto :cancel >> "%INSTALL_PATH%\Uninstall.bat"
echo. >> "%INSTALL_PATH%\Uninstall.bat"
echo echo Removing shortcuts... >> "%INSTALL_PATH%\Uninstall.bat"
echo del "%%USERPROFILE%%\Desktop\ItemManager.lnk" 2^>nul >> "%INSTALL_PATH%\Uninstall.bat"
echo del "%%APPDATA%%\Microsoft\Windows\Start Menu\Programs\ItemManager.lnk" 2^>nul >> "%INSTALL_PATH%\Uninstall.bat"
echo. >> "%INSTALL_PATH%\Uninstall.bat"
echo echo Removing application files... >> "%INSTALL_PATH%\Uninstall.bat"
echo cd /d "%%ProgramFiles%%" >> "%INSTALL_PATH%\Uninstall.bat"
echo rmdir /s /q "ItemManager" >> "%INSTALL_PATH%\Uninstall.bat"
echo. >> "%INSTALL_PATH%\Uninstall.bat"
echo echo. >> "%INSTALL_PATH%\Uninstall.bat"
echo echo ItemManager has been uninstalled successfully. >> "%INSTALL_PATH%\Uninstall.bat"
echo echo. >> "%INSTALL_PATH%\Uninstall.bat"
echo echo Your data remains at: >> "%INSTALL_PATH%\Uninstall.bat"
echo echo %%USERPROFILE%%\Pictures\Item manager >> "%INSTALL_PATH%\Uninstall.bat"
echo echo. >> "%INSTALL_PATH%\Uninstall.bat"
echo pause >> "%INSTALL_PATH%\Uninstall.bat"
echo exit /b 0 >> "%INSTALL_PATH%\Uninstall.bat"
echo. >> "%INSTALL_PATH%\Uninstall.bat"
echo :cancel >> "%INSTALL_PATH%\Uninstall.bat"
echo echo Uninstall cancelled. >> "%INSTALL_PATH%\Uninstall.bat"
echo pause >> "%INSTALL_PATH%\Uninstall.bat"
echo exit /b 0 >> "%INSTALL_PATH%\Uninstall.bat"

echo.
echo ============================================
echo   Installation Complete!
echo ============================================
echo.
echo ItemManager has been installed successfully.
echo.
echo Installed to: %INSTALL_PATH%
echo Data folder: %DATA_PATH%
echo.
if "%DATA_EXISTS%"=="1" (
    echo ? YOUR EXISTING DATA WAS PRESERVED
    echo    Your inventory and images are safe!
    echo.
)
echo Shortcuts created:
echo  - Desktop: ItemManager.lnk
echo  - Start Menu: ItemManager
echo.
echo To uninstall: Run Uninstall.bat in installation folder
echo.
choice /c YN /n /m "Launch ItemManager now? (Y/N): "
if errorlevel 2 goto :end

start "" "%INSTALL_PATH%\ItemManager.exe"
goto :end

:cancel_install
echo.
echo Installation cancelled by user.
echo.
pause
exit /b 0

:end
echo.
echo Thank you for installing ItemManager!
echo.
pause
exit /b 0
