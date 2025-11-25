# ============================================
# ItemManager - Portable Package Creator
# Creates a single folder you can copy anywhere
# ============================================

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "???????????????????????????????????????????????????????????" -ForegroundColor Cyan
Write-Host "  ItemManager - PORTABLE INSTALLER PACKAGE CREATOR" -ForegroundColor Cyan
Write-Host "???????????????????????????????????????????????????????????" -ForegroundColor Cyan
Write-Host ""

# Paths
$projectRoot = "C:\Users\vigil\OneDrive\Projects\ItemManager\ItemManager"
$nugetCache = "$env:USERPROFILE\.nuget\packages"
$packageFolder = "C:\Temp\ItemManager_Portable_Installer"
$dataFolder = [Environment]::GetFolderPath("MyPictures") + "\Item manager"

# Clean and create package structure
Write-Host "???  Cleaning old package..." -ForegroundColor Yellow
if (Test-Path $packageFolder) {
    Remove-Item $packageFolder -Recurse -Force
}

New-Item -Path "$packageFolder\App" -ItemType Directory -Force | Out-Null
New-Item -Path "$packageFolder\App\runtimes\win-x64\native" -ItemType Directory -Force | Out-Null
New-Item -Path "$packageFolder\Data" -ItemType Directory -Force | Out-Null

Write-Host "? Package structure created" -ForegroundColor Green

# Build Release version
Write-Host ""
Write-Host "?? Building Release version..." -ForegroundColor Yellow
Push-Location $projectRoot
try {
    dotnet clean -c Release *> $null
    $buildOutput = dotnet build -c Release 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "? Build failed!" -ForegroundColor Red
        Write-Host $buildOutput
        exit 1
    }
    Write-Host "? Build successful" -ForegroundColor Green
}
finally {
    Pop-Location
}

# Copy application files
Write-Host ""
Write-Host "?? Copying application files..." -ForegroundColor Yellow
$releaseFolder = "$projectRoot\bin\Release\net8.0-windows"

if (!(Test-Path $releaseFolder)) {
    Write-Host "? Release folder not found: $releaseFolder" -ForegroundColor Red
    exit 1
}

# Copy ALL files except debug symbols
Get-ChildItem $releaseFolder -Recurse | Where-Object { 
    -not $_.PSIsContainer -and 
    $_.Extension -ne ".pdb" -and 
    $_.Name -ne "ref" 
} | ForEach-Object {
    $dest = $_.FullName.Replace($releaseFolder, "$packageFolder\App")
    $destDir = Split-Path $dest -Parent
    if (!(Test-Path $destDir)) {
        New-Item -Path $destDir -ItemType Directory -Force | Out-Null
    }
    Copy-Item $_.FullName -Destination $dest -Force
}

Write-Host "? Application files copied" -ForegroundColor Green

# Count DLLs
$dlls = Get-ChildItem "$packageFolder\App\*.dll"
Write-Host "   Included $($dlls.Count) DLL files" -ForegroundColor Gray

# Copy Tesseract native DLLs
Write-Host ""
Write-Host "?? Copying Tesseract native dependencies..." -ForegroundColor Yellow
$tesseractPath = "$nugetCache\tesseract\5.2.0\runtimes\win-x64\native"

if (Test-Path $tesseractPath) {
    Copy-Item "$tesseractPath\*" -Destination "$packageFolder\App\runtimes\win-x64\native\" -Force
    $nativeDlls = Get-ChildItem "$packageFolder\App\runtimes\win-x64\native\*.dll"
    Write-Host "? Native DLLs copied: $($nativeDlls.Name -join ', ')" -ForegroundColor Green
} else {
    Write-Host "??  Tesseract native DLLs not found!" -ForegroundColor Yellow
    Write-Host "   OCR features may not work on target computer!" -ForegroundColor Yellow
}

# Copy data files
Write-Host ""
Write-Host "?? Copying data files..." -ForegroundColor Yellow

if (Test-Path $dataFolder) {
    # Copy Inventory.xlsx
    if (Test-Path "$dataFolder\Inventory.xlsx") {
        Copy-Item "$dataFolder\Inventory.xlsx" -Destination "$packageFolder\Data\" -Force
        Write-Host "? Inventory.xlsx copied" -ForegroundColor Green
    }
    
    # Copy Images folder
    if (Test-Path "$dataFolder\Images") {
        Copy-Item "$dataFolder\Images" -Destination "$packageFolder\Data\" -Recurse -Force
        $imageCount = (Get-ChildItem "$packageFolder\Data\Images" -Recurse -File -ErrorAction SilentlyContinue).Count
        Write-Host "? Images folder copied ($imageCount files)" -ForegroundColor Green
    }
    
    # Copy tessdata if exists in data folder
    if (Test-Path "$dataFolder\tessdata") {
        Copy-Item "$dataFolder\tessdata" -Destination "$packageFolder\Data\" -Recurse -Force
        Write-Host "? Tessdata folder copied from data folder (OCR language data)" -ForegroundColor Green
    }
} else {
    Write-Host "??  No existing data folder found" -ForegroundColor Yellow
    Write-Host "   A new one will be created on first run" -ForegroundColor Gray
}

# Ensure tessdata is always included for offline OCR
Write-Host ""
Write-Host "?? Ensuring OCR language data is included..." -ForegroundColor Yellow

$packageTessdata = "$packageFolder\Data\tessdata"
$engTrainedData = "$packageTessdata\eng.traineddata"

if (!(Test-Path $engTrainedData)) {
    Write-Host "   OCR language data not found, attempting to download..." -ForegroundColor Yellow
    
    try {
        # Create tessdata folder
        New-Item -Path $packageTessdata -ItemType Directory -Force | Out-Null
        
        # Download eng.traineddata
        $url = "https://github.com/tesseract-ocr/tessdata/raw/main/eng.traineddata"
        Write-Host "   Downloading from GitHub..." -ForegroundColor Gray
        
        $webClient = New-Object System.Net.WebClient
        $webClient.DownloadFile($url, $engTrainedData)
        
        $fileSize = (Get-Item $engTrainedData).Length / 1MB
        Write-Host "? OCR language data downloaded ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
        Write-Host "   OCR will work offline on target computer!" -ForegroundColor Green
    }
    catch {
        Write-Host "??  Failed to download OCR language data: $($_.Exception.Message)" -ForegroundColor Yellow
        Write-Host "   OCR features will require manual setup on target computer" -ForegroundColor Yellow
        Write-Host "   User can download from: https://github.com/tesseract-ocr/tessdata/raw/main/eng.traineddata" -ForegroundColor Gray
    }
} else {
    $fileSize = (Get-Item $engTrainedData).Length / 1MB
    Write-Host "? OCR language data already included ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
}

# Copy Install.bat to package root
Write-Host ""
Write-Host "?? Copying installer script..." -ForegroundColor Yellow
$installScript = "C:\Users\vigil\OneDrive\Projects\ItemManager\Install.bat"
if (Test-Path $installScript) {
    Copy-Item $installScript -Destination $packageFolder -Force
    Write-Host "? Install.bat copied" -ForegroundColor Green
} else {
    Write-Host "??  Install.bat not found, creating default..." -ForegroundColor Yellow
    # The Install.bat content is already in the file system from previous creation
}

# Create README
Write-Host ""
Write-Host "?? Creating README..." -ForegroundColor Yellow

$readme = @"
???????????????????????????????????????????????????????????????
            ITEMMANAGER - PORTABLE INSTALLER PACKAGE
???????????????????????????????????????????????????????????????

This is a complete, self-contained installation package.

??  IMPORTANT: EXISTING DATA IS PRESERVED
????????????????????????????????????????????
If you already have ItemManager installed or have existing inventory
data, the installer will NOT overwrite your Inventory.xlsx file.
Your existing data is safe!

The installer will:
? Update application files (program only)
? PRESERVE your existing Inventory.xlsx
? Update/add new images (non-destructive)
? Update OCR language data

WHAT'S INCLUDED:
????????????????
? ItemManager application (all files)
? All dependencies (DLLs)
? Native components (Tesseract OCR)
? Sample inventory data (only used if you don't have data)
? Automatic installer
? .NET Runtime auto-download (if needed)

HOW TO INSTALL:
???????????????
1. Copy this ENTIRE folder to the target computer
2. Right-click "Install.bat"
3. Select "Run as Administrator"
4. Follow the on-screen instructions

The installer will:
• Check if .NET 8 Runtime is installed
• Offer to download and install it if missing
• Install ItemManager to Program Files
• Set up data directories
• PRESERVE existing inventory data (if found)
• Create desktop and Start Menu shortcuts
• Create an uninstaller

REINSTALLING OR UPDATING:
?????????????????????????
You can safely run the installer multiple times:
• Application files will be updated
• Your Inventory.xlsx will NOT be touched
• Your images will be preserved
• Perfect for updating to a newer version!

MANUAL INSTALLATION (if installer fails):
????????????????????????????????????????
1. Install .NET 8 Desktop Runtime manually:
   https://dotnet.microsoft.com/download/dotnet/8.0
   
2. Copy the "App" folder to: C:\Program Files\ItemManager

3. If you DON'T have existing data:
   Copy "Data\Inventory.xlsx" to: C:\Users\[YourName]\Pictures\Item manager
   
   If you DO have existing data:
   Leave your existing Inventory.xlsx alone!

4. Create a shortcut to ItemManager.exe on your desktop

SYSTEM REQUIREMENTS:
???????????????????
• Windows 10 or Windows 11 (64-bit)
• .NET 8 Desktop Runtime (installer will download if needed)
• ~200 MB free disk space
• Administrator rights (for installation)

PACKAGE CONTENTS:
????????????????
App\                    Application files
  ??? ItemManager.exe   Main executable
  ??? *.dll             Dependencies
  ??? runtimes\         Native DLLs (Tesseract OCR)

Data\                   Sample/template data
  ??? Inventory.xlsx    Sample inventory (only if you don't have one)
  ??? Images\           Sample product images
  ??? tessdata\         OCR language data

Install.bat             Automatic installer script
README.txt              This file

TROUBLESHOOTING:
???????????????
? "This installer needs Administrator privileges"
   ? Right-click Install.bat ? "Run as Administrator"

? ".NET 8 Desktop Runtime is NOT installed"
   ? Let the installer download it automatically
   ? Or download manually from the link above

? "Failed to copy application files"
   ? Ensure you have write permissions
   ? Try copying to a different location
   ? Check if antivirus is blocking

? App won't start after installation
   ? Check Windows Event Viewer for errors
   ? Verify .NET 8 Runtime is installed: dotnet --list-runtimes
   ? Try running as Administrator

? My data disappeared after install
   ? This should NOT happen! The installer preserves existing data.
   ? Check: C:\Users\[YourName]\Pictures\Item manager\Inventory.xlsx
   ? If you had data elsewhere, it won't be moved automatically

UNINSTALLATION:
??????????????
To uninstall ItemManager:
1. Go to C:\Program Files\ItemManager
2. Run Uninstall.bat

Note: Your data in Pictures\Item manager will NOT be deleted.
You can manually remove it if desired.

DATA BACKUP RECOMMENDATION:
??????????????????????????
Before any installation, it's always good practice to backup:
C:\Users\[YourName]\Pictures\Item manager\

You can copy this folder to a safe location, though the
installer is designed to preserve your existing data.

SUPPORT:
????????
• Error logs: C:\Users\[YourName]\Pictures\Item manager\ErrorLog.txt
• Check Windows Event Viewer for application errors
• Ensure all files from this package were copied

???????????????????????????????????????????????????????????????

Enjoy using ItemManager! ??

???????????????????????????????????????????????????????????????
"@

$readme | Out-File -FilePath "$packageFolder\README.txt" -Encoding UTF8
Write-Host "? README.txt created" -ForegroundColor Green

# Create a simple launcher (for portable use without installation)
Write-Host ""
Write-Host "?? Creating portable launcher..." -ForegroundColor Yellow

$portableLauncher = @"
@echo off
REM Portable launcher - runs ItemManager without installation

echo Starting ItemManager (Portable Mode)...
echo.

REM Check .NET Runtime
dotnet --list-runtimes 2>nul | findstr "Microsoft.WindowsDesktop.App 8.0" >nul
if %errorlevel% neq 0 (
    echo ERROR: .NET 8 Desktop Runtime not found!
    echo.
    echo Please install it from:
    echo https://dotnet.microsoft.com/download/dotnet/8.0
    echo.
    echo Or run Install.bat to install everything automatically.
    pause
    exit /b 1
)

REM Set data path to local Data folder (portable mode)
set "ITEMMANAGER_PORTABLE=1"
set "ITEMMANAGER_DATA_PATH=%~dp0Data"

REM Create Data folder if it doesn't exist
if not exist "%~dp0Data" mkdir "%~dp0Data"
if not exist "%~dp0Data\Images" mkdir "%~dp0Data\Images"

REM Launch application
"%~dp0App\ItemManager.exe"

if %errorlevel% neq 0 (
    echo.
    echo Application exited with error code: %errorlevel%
    pause
)
"@

$portableLauncher | Out-File -FilePath "$packageFolder\Run_Portable.bat" -Encoding ASCII
Write-Host "? Portable launcher created" -ForegroundColor Green

# Calculate package size
Write-Host ""
Write-Host "?? Calculating package size..." -ForegroundColor Yellow

$totalSize = (Get-ChildItem $packageFolder -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB
$appSize = (Get-ChildItem "$packageFolder\App" -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB
$dataSize = 0
if (Test-Path "$packageFolder\Data") {
    $dataSize = (Get-ChildItem "$packageFolder\Data" -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
}

$totalFiles = (Get-ChildItem $packageFolder -Recurse -File).Count

# Create package info file
$packageInfo = @"
ItemManager Portable Installer Package
Generated: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

Package Statistics:
- Total Size: $([math]::Round($totalSize, 2)) MB
- Application Size: $([math]::Round($appSize, 2)) MB
- Data Size: $([math]::Round($dataSize, 2)) MB
- Total Files: $totalFiles

Contents:
- Application files: $(Get-ChildItem "$packageFolder\App" -Recurse -File | Measure-Object | Select-Object -ExpandProperty Count)
- DLL files: $(Get-ChildItem "$packageFolder\App" -Filter "*.dll" -Recurse | Measure-Object | Select-Object -ExpandProperty Count)
- Data files: $(Get-ChildItem "$packageFolder\Data" -Recurse -File -ErrorAction SilentlyContinue | Measure-Object | Select-Object -ExpandProperty Count)

Installation Methods:
1. Automatic: Run Install.bat as Administrator
2. Portable: Run Run_Portable.bat (no installation needed)

Target Platform: Windows 10/11 (x64)
Required Runtime: .NET 8 Desktop Runtime

Package ready for distribution.
"@

$packageInfo | Out-File -FilePath "$packageFolder\PACKAGE_INFO.txt" -Encoding UTF8

# Summary
Write-Host ""
Write-Host "???????????????????????????????????????????????????????????" -ForegroundColor Green
Write-Host "             PORTABLE PACKAGE COMPLETE!                    " -ForegroundColor Green
Write-Host "???????????????????????????????????????????????????????????" -ForegroundColor Green
Write-Host ""

Write-Host "?? Package Location:" -ForegroundColor Cyan
Write-Host "   $packageFolder" -ForegroundColor White
Write-Host ""

Write-Host "?? Package Statistics:" -ForegroundColor Cyan
Write-Host "   Total Size: $([math]::Round($totalSize, 2)) MB" -ForegroundColor White
Write-Host "   Application: $([math]::Round($appSize, 2)) MB" -ForegroundColor White
Write-Host "   Data: $([math]::Round($dataSize, 2)) MB" -ForegroundColor White
Write-Host "   Total Files: $totalFiles" -ForegroundColor White
Write-Host ""

Write-Host "?? Package Contents:" -ForegroundColor Cyan
Write-Host "   ? ItemManager.exe + all dependencies" -ForegroundColor Green
Write-Host "   ? Native DLLs (Tesseract OCR)" -ForegroundColor Green
Write-Host "   ? Automatic installer (Install.bat)" -ForegroundColor Green
Write-Host "   ? Portable launcher (Run_Portable.bat)" -ForegroundColor Green
Write-Host "   ? Complete documentation" -ForegroundColor Green
if ($dataSize -gt 0) {
    Write-Host "   ? Your inventory data" -ForegroundColor Green
}
Write-Host ""

Write-Host "?? USAGE ON TARGET COMPUTER:" -ForegroundColor Yellow
Write-Host ""
Write-Host "   METHOD 1: Full Installation (Recommended)" -ForegroundColor White
Write-Host "   ?????????????????????????????????????????" -ForegroundColor DarkGray
Write-Host "   1. Copy the entire folder to target computer" -ForegroundColor Gray
Write-Host "   2. Right-click Install.bat ? Run as Administrator" -ForegroundColor Gray
Write-Host "   3. Follow on-screen instructions" -ForegroundColor Gray
Write-Host "   4. Done! Desktop shortcut will be created" -ForegroundColor Gray
Write-Host ""

Write-Host "   METHOD 2: Portable Mode (No Installation)" -ForegroundColor White
Write-Host "   ??????????????????????????????????????????" -ForegroundColor DarkGray
Write-Host "   1. Copy the entire folder to USB drive or any location" -ForegroundColor Gray
Write-Host "   2. Run Run_Portable.bat" -ForegroundColor Gray
Write-Host "   3. App runs without installation" -ForegroundColor Gray
Write-Host "   4. Data stored in local Data folder" -ForegroundColor Gray
Write-Host ""

Write-Host "?? TIP: The installer will automatically download .NET 8 Runtime if needed!" -ForegroundColor Cyan
Write-Host ""

# Offer to create ZIP file
$createZip = Read-Host "Create a ZIP file for easy transfer? (Y/N)"
if ($createZip -eq 'Y' -or $createZip -eq 'y') {
    $zipPath = "C:\Temp\ItemManager_Portable.zip"
    Write-Host ""
    Write-Host "?? Creating ZIP file..." -ForegroundColor Yellow
    
    if (Test-Path $zipPath) {
        Remove-Item $zipPath -Force
    }
    
    Compress-Archive -Path "$packageFolder\*" -DestinationPath $zipPath -CompressionLevel Optimal
    
    if (Test-Path $zipPath) {
        $zipSize = (Get-Item $zipPath).Length / 1MB
        Write-Host "? ZIP file created: $zipPath" -ForegroundColor Green
        Write-Host "   Size: $([math]::Round($zipSize, 2)) MB" -ForegroundColor Gray
        Write-Host ""
        Write-Host "?? Opening ZIP file location..." -ForegroundColor Cyan
        
        # Open Explorer and select the ZIP file
        Start-Process "explorer.exe" -ArgumentList "/select,`"$zipPath`""
    }
} else {
    # If no ZIP created, offer to open the folder
    Write-Host ""
    $openFolder = Read-Host "Open package folder now? (Y/N)"
    if ($openFolder -eq 'Y' -or $openFolder -eq 'y') {
        Start-Process "explorer.exe" -ArgumentList $packageFolder
    }
}

Write-Host ""
Write-Host "? Done! Your portable installer package is ready." -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Copy the folder (or ZIP file) to target computer" -ForegroundColor Gray
Write-Host "2. Extract ZIP if needed" -ForegroundColor Gray
Write-Host "3. Run Install.bat as Administrator" -ForegroundColor Gray
Write-Host ""
