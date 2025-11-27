@echo off
REM ========================================
REM  Installer Builder - Quick Check
REM  Checks what installer tools are available
REM ========================================

title ItemManager - Installer Builder Check
color 0B

echo.
echo ===============================================
echo    ItemManager Installer Builder Check
echo ===============================================
echo.

REM Check for 7-Zip
echo Checking for 7-Zip...
if exist "C:\Program Files\7-Zip\7z.exe" (
    echo [32m  ? 7-Zip FOUND[0m
    echo     Location: C:\Program Files\7-Zip\7z.exe
    set SEVENZIP_FOUND=1
) else if exist "C:\Program Files (x86)\7-Zip\7z.exe" (
    echo [32m  ? 7-Zip FOUND[0m
    echo     Location: C:\Program Files (x86)\7-Zip\7z.exe
    set SEVENZIP_FOUND=1
) else (
    echo [31m  ? 7-Zip NOT FOUND[0m
    set SEVENZIP_FOUND=0
)
echo.

REM Check for NSIS
echo Checking for NSIS...
if exist "C:\Program Files (x86)\NSIS\makensis.exe" (
    echo [32m  ? NSIS FOUND[0m
    echo     Location: C:\Program Files (x86)\NSIS\makensis.exe
    set NSIS_FOUND=1
) else if exist "C:\Program Files\NSIS\makensis.exe" (
    echo [32m  ? NSIS FOUND[0m
    echo     Location: C:\Program Files\NSIS\makensis.exe
    set NSIS_FOUND=1
) else (
    echo [31m  ? NSIS NOT FOUND[0m
    set NSIS_FOUND=0
)
echo.

echo ===============================================
echo    Recommendation
echo ===============================================
echo.

if %NSIS_FOUND%==1 (
    echo [32m? BEST OPTION: Use NSIS Installer[0m
    echo.
    echo Run this command:
    echo   [36mpowershell -ExecutionPolicy Bypass -File CreateNSISInstaller.ps1[0m
    echo.
    echo Creates:
    echo   • Single .exe file
    echo   • Professional wizard UI
    echo   • Built-in uninstaller
    echo   • Add/Remove Programs integration
    echo.
) else if %SEVENZIP_FOUND%==1 (
    echo [33m? AVAILABLE: Use 7-Zip Installer[0m
    echo.
    echo Run this command:
    echo   [36mpowershell -ExecutionPolicy Bypass -File CreateSingleFileInstaller_Clean.ps1[0m
    echo.
    echo Creates:
    echo   • Single .exe file
    echo   • Automatic installation
    echo   • [33mNo uninstaller (manual removal)[0m
    echo.
    echo [33mTo get professional installer:[0m
    echo   1. Install NSIS: https://nsis.sourceforge.io/Download
    echo   2. Run CreateNSISInstaller.ps1
    echo.
) else (
    echo [31m? NO INSTALLER TOOLS FOUND[0m
    echo.
    echo You need to install one of these:
    echo.
    echo [36m1. 7-Zip (Quick, Basic Installer)[0m
    echo    Download: https://www.7-zip.org/
    echo    Then run: CreateSingleFileInstaller_Clean.ps1
    echo.
    echo [36m2. NSIS (Professional Installer)[0m
    echo    Download: https://nsis.sourceforge.io/Download
    echo    Then run: CreateNSISInstaller.ps1
    echo.
    echo [32mRecommended: Install NSIS for best results[0m
    echo.
)

echo ===============================================
echo.
pause
