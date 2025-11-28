# CreateCombinedLauncher.ps1
# Creates a launcher that can install app, model, or both

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Build Combined Launcher v1.1.0" -ForegroundColor Cyan
Write-Host "  Smart Installation Manager" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$outputPath = ".\Installers\Combined"

# Use absolute paths to avoid issues
$rootPath = Get-Location
$appInstaller = Join-Path $rootPath "Installers\App\ItemManager_App_v1.1.0.exe"
$modelInstaller = Join-Path $rootPath "Installers\Model\ItemManager_Model_v1.1.0.msi"

# Check installers exist
if (-not (Test-Path $appInstaller)) {
    Write-Host "? App installer not found!" -ForegroundColor Red
    Write-Host "  Run: .\Installers\App\CreateAppInstaller.ps1" -ForegroundColor Yellow
    pause
    exit 1
}

if (-not (Test-Path $modelInstaller)) {
    Write-Host "? Model installer not found!" -ForegroundColor Yellow
    Write-Host "  Run: .\Installers\Model\CreateModelInstaller.ps1" -ForegroundColor Yellow
    Write-Host "`nContinuing without model installer..." -ForegroundColor Gray
    $hasModel = $false
} else {
    $hasModel = $true
}

# Create launcher script
$launcherScript = @'
@echo off
title ItemManager Complete Setup v1.1.0
color 0B

echo ========================================
echo   ItemManager Complete Setup v1.1.0
echo ========================================
echo.

:MENU
echo What would you like to install?
echo.
echo   1. Complete Setup (App + Model)      [Recommended]
echo   2. App Only (75 MB)                   [Quick]
echo   3. Model Only (20 GB)                 [If app already installed]
echo   4. Exit
echo.
set /p choice="Enter choice (1-4): "

if "%choice%"=="1" goto COMPLETE
if "%choice%"=="2" goto APP
if "%choice%"=="3" goto MODEL
if "%choice%"=="4" goto END
goto MENU

:COMPLETE
echo.
echo ========================================
echo   Complete Installation
echo ========================================
echo.
echo This will install:
echo   - ItemManager application (75 MB)
echo   - Llama 11B Vision model (20 GB)
echo.
echo Total time: ~10-15 minutes
echo.
pause

echo.
echo Step 1/2: Installing application...
start /wait ItemManager_App_v1.1.0.exe
if errorlevel 1 (
    echo.
    echo ERROR: App installation failed!
    pause
    goto END
)

echo.
echo Step 2/2: Installing model...
echo This will take several minutes...
start /wait msiexec /i ItemManager_Model_v1.1.0.msi /qb

echo.
echo ========================================
echo   Installation Complete!
echo ========================================
echo.
echo ItemManager is ready to use!
echo Model installed to: %LOCALAPPDATA%\llama\LlamaModel
echo.
pause
goto END

:APP
echo.
echo ========================================
echo   App-Only Installation
echo ========================================
echo.
echo Installing ItemManager application...
echo Model can be installed later or copied manually.
echo.
pause

start /wait ItemManager_App_v1.1.0.exe

echo.
echo Application installed!
echo.
echo To add the model later:
echo   - Run: ItemManager_Model_v1.1.0.msi
echo   - Or copy to: C:\llama\LlamaModel
echo.
pause
goto END

:MODEL
echo.
echo ========================================
echo   Model-Only Installation
echo ========================================
echo.
echo Installing Llama 11B Vision model...
echo Size: ~20 GB
echo This will take several minutes...
echo.
pause

start /wait msiexec /i ItemManager_Model_v1.1.0.msi /qb

echo.
echo Model installed!
echo Location: %LOCALAPPDATA%\llama\LlamaModel
echo.
pause
goto END

:END
exit
'@

$launcherScript | Out-File -FilePath "$outputPath\Setup.bat" -Encoding ASCII

Write-Host "? Launcher script created" -ForegroundColor Green

# Copy installers to combined folder
Write-Host "`nCopying installers..." -ForegroundColor Yellow
Copy-Item $appInstaller -Destination "$outputPath\" -Force
if ($hasModel) {
    Copy-Item $modelInstaller -Destination "$outputPath\" -Force
}

# Create README
$readme = @"
# ItemManager Complete Setup v1.1.0

## Contents:

1. **Setup.bat** - Interactive installation launcher
2. **ItemManager_App_v1.1.0.exe** - Application installer (75 MB)
3. **ItemManager_Model_v1.1.0.msi** - Model installer (20 GB)

## Installation Options:

### Option 1: Complete Setup (Recommended)
- Double-click: **Setup.bat**
- Choose option 1
- Installs both app and model

### Option 2: App Only
- Double-click: **Setup.bat**
- Choose option 2
- Install model later or use network share

### Option 3: Model Only
- Double-click: **Setup.bat**
- Choose option 3
- For updating model or installing on additional machines

### Option 4: Manual
- Run installers directly:
  - ItemManager_App_v1.1.0.exe (application)
  - ItemManager_Model_v1.1.0.msi (model)

## Deployment Scenarios:

**Single Machine (Complete):**
- Run Setup.bat ? Choose 1
- Total: ~20 GB, ~10-15 minutes

**Multiple Machines (Network Share):**
- Install app on each machine
- Install model once on network share
- Set environment variable: LLAMA_MODEL_PATH=\\Server\Share\LlamaModel

**Quick App Update:**
- Run Setup.bat ? Choose 2
- Updates app without touching model

## System Requirements:

- Windows 10/11
- 25 GB free disk space (for complete install)
- .NET 8 Desktop Runtime (included in app installer)
- Python 3.10+ with torch, transformers, Pillow (for model usage)

## Model Locations:

The app checks these locations in order:
1. Environment variable: LLAMA_MODEL_PATH
2. C:\llama\LlamaModel\
3. %LOCALAPPDATA%\llama\LlamaModel\ (where MSI installs)
4. App Resources folder

## Support:

- Documentation: https://github.com/vigilantmaster/ItemManager
- Issues: https://github.com/vigilantmaster/ItemManager/issues

## Version: 1.1.0
## Created: $(Get-Date -Format "yyyy-MM-dd")
"@

$readme | Out-File -FilePath "$outputPath\README.txt" -Encoding UTF8

Write-Host "? README created" -ForegroundColor Green

# Summary
$appSize = [math]::Round((Get-Item $appInstaller).Length / 1MB, 2)
$totalSize = $appSize
if ($hasModel) {
    $modelSize = [math]::Round((Get-Item $modelInstaller).Length / 1GB, 2)
    $totalSize = [math]::Round($appSize / 1024 + $modelSize, 2)
}

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  ? Combined Launcher Created!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "`nLocation: $outputPath" -ForegroundColor Cyan
Write-Host "`nContents:" -ForegroundColor Yellow
Write-Host "  • Setup.bat (interactive launcher)" -ForegroundColor Cyan
Write-Host "  • ItemManager_App_v1.1.0.exe ($appSize MB)" -ForegroundColor Cyan
if ($hasModel) {
    Write-Host "  • ItemManager_Model_v1.1.0.msi ($modelSize GB)" -ForegroundColor Cyan
}
Write-Host "  • README.txt (instructions)" -ForegroundColor Cyan
Write-Host "`nTotal Size: ~$totalSize GB" -ForegroundColor Cyan

Write-Host "`nUsage:" -ForegroundColor Yellow
Write-Host "  1. Copy entire 'Combined' folder to target machine" -ForegroundColor Gray
Write-Host "  2. Run Setup.bat" -ForegroundColor Gray
Write-Host "  3. Choose installation option" -ForegroundColor Gray

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
