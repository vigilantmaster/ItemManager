@echo off
REM ===================================================================
REM ItemManager - Quick OCR Fix Deployment
REM Rebuilds app with portable OCR and creates installer
REM ===================================================================

echo.
echo ===============================================
echo   ItemManager - OCR Fix Deployment
echo ===============================================
echo.

cd /d "%~dp0"

echo [1/4] Downloading Tesseract OCR data...
echo.
powershell -ExecutionPolicy Bypass -File "DownloadTessData.ps1"
if errorlevel 1 (
    echo.
    echo WARNING: Tesseract data download had issues
    echo IronOCR will be used as primary engine
    echo.
    pause
)

echo.
echo [2/4] Building Release version with IronOCR...
echo.
cd ItemManager
dotnet build -c Release
if errorlevel 1 (
    echo.
    echo ERROR: Build failed!
    echo.
    pause
    exit /b 1
)
cd ..

echo.
echo [3/4] Creating portable installer package...
echo.
powershell -ExecutionPolicy Bypass -File "CreatePortableInstaller.ps1"
if errorlevel 1 (
    echo.
    echo ERROR: Installer creation failed!
    echo.
    pause
    exit /b 1
)

echo.
echo [4/4] Creating deployment ZIP...
echo.
powershell -Command "Compress-Archive -Path 'C:\Temp\ItemManager_Portable_Installer\*' -DestinationPath 'C:\Temp\ItemManager_OCR_Fix.zip' -Force"

echo.
echo ===============================================
echo   SUCCESS! OCR Fix Package Ready
echo ===============================================
echo.
echo Package location:
echo   C:\Temp\ItemManager_OCR_Fix.zip
echo.
echo What's included:
echo   - IronOCR (fully portable, no files needed)
echo   - Tesseract with eng.traineddata
echo   - Auto-selection of best OCR engine
echo   - Complete offline capability
echo.
echo To deploy to target computer:
echo   1. Copy ItemManager_OCR_Fix.zip
echo   2. Extract on target computer
echo   3. Run Install.bat
echo   4. OCR will work immediately!
echo.
echo Opening package location...
explorer /select,"C:\Temp\ItemManager_OCR_Fix.zip"

echo.
pause
