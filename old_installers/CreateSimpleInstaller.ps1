# ========================================
#  ItemManager ZIP-Based Installer Creator
#  (Most Reliable - Simple ZIP + Launcher)
# ========================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager Installer Creator" -ForegroundColor Cyan
Write-Host "  (ZIP + PowerShell Launcher)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Configuration
$version = "1.0.0"
$packageName = "ItemManager_Setup_v$version"
$OutputPath = ".\PortableInstaller"
$packagePath = "$OutputPath\$packageName"

Write-Host "?? Package: $packageName" -ForegroundColor Cyan
Write-Host "?? Version: $version" -ForegroundColor Yellow
Write-Host ""

# Step 1: Build ItemManager
Write-Host "[1/7] Building ItemManager..." -ForegroundColor Cyan

$buildOutput = & dotnet build ItemManager\ItemManager.csproj -c Release 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "  ? Build failed!" -ForegroundColor Red
    Write-Host $buildOutput
    exit 1
}

Write-Host "  ? Build successful" -ForegroundColor Green

# Step 2: Create package structure
Write-Host "[2/7] Creating package structure..." -ForegroundColor Cyan

if (Test-Path $OutputPath) {
    Remove-Item -Path $OutputPath -Recurse -Force -ErrorAction SilentlyContinue
}

New-Item -Path $packagePath -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\ItemManager" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Prerequisites" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Documentation" -ItemType Directory -Force | Out-Null

Write-Host "  ? Package structure created" -ForegroundColor Green

# Step 3: Copy application files
Write-Host "[3/7] Copying application files..." -ForegroundColor Cyan

$sourceDir = "ItemManager\bin\Release\net8.0-windows"
if (-not (Test-Path $sourceDir)) {
    Write-Host "  ? Build output not found at: $sourceDir" -ForegroundColor Red
    exit 1
}

Copy-Item -Path "$sourceDir\*" -Destination "$packagePath\ItemManager\" -Recurse -Force
Write-Host "  ? Application files copied" -ForegroundColor Green

# Step 4: Copy help documentation
Write-Host "[4/7] Copying help documentation..." -ForegroundColor Cyan

$helpDocs = @(
    "HELP_TAB_COMPLETE.md",
    "HELP_TAB_VISUAL_GUIDE.md",
    "OCR_QUICKSTART.md",
    "PORTABLE_OCR_COMPLETE_SOLUTION.md",
    "README.md"
)

$docsCopied = 0
foreach ($doc in $helpDocs) {
    if (Test-Path $doc) {
        Copy-Item -Path $doc -Destination "$packagePath\Documentation\" -Force
        $docsCopied++
    }
}

Write-Host "  ? Copied $docsCopied help documents" -ForegroundColor Green

# Step 5: Setup Tesseract OCR
Write-Host "[5/7] Setting up Tesseract OCR..." -ForegroundColor Cyan

$tessDataSource = "C:\Users\vigil\Pictures\Item manager\tessdata\eng.traineddata"
if (Test-Path $tessDataSource) {
    $tessDataDest = "$packagePath\ItemManager\tessdata"
    New-Item -Path $tessDataDest -ItemType Directory -Force | Out-Null
    Copy-Item -Path $tessDataSource -Destination $tessDataDest -Force
    Write-Host "  ? Tesseract data copied" -ForegroundColor Green
} else {
    Write-Host "  ??  Tesseract data not found" -ForegroundColor Yellow
}

# Step 6: Download .NET 8 Runtime
Write-Host "[6/7] Checking for .NET 8 Desktop Runtime..." -ForegroundColor Cyan

$dotnetInstallerPattern = "windowsdesktop-runtime-8.0*.exe"
$dotnetInstallerPath = Get-ChildItem -Path . -Filter $dotnetInstallerPattern -File -ErrorAction SilentlyContinue | Select-Object -First 1

if ($dotnetInstallerPath) {
    $fileSize = (Get-Item $dotnetInstallerPath.FullName).Length / 1MB
    Write-Host "  ? Found: $($dotnetInstallerPath.Name) ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
    Copy-Item -Path $dotnetInstallerPath.FullName -Destination "$packagePath\Prerequisites\" -Force
} else {
    Write-Host "  ?? Downloading .NET 8..." -ForegroundColor Cyan
    try {
        $url = "https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe"
        $dotnetFile = "$packagePath\Prerequisites\windowsdesktop-runtime-8.0-win-x64.exe"
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $url -OutFile $dotnetFile -UseBasicParsing
        $ProgressPreference = 'Continue'
        Write-Host "  ? Downloaded .NET 8" -ForegroundColor Green
    } catch {
        Write-Host "  ??  Download failed" -ForegroundColor Yellow
    }
}

# Copy AutoInstall.ps1
if (Test-Path "AutoInstall.ps1") {
    Copy-Item -Path "AutoInstall.ps1" -Destination "$packagePath\" -Force
} else {
    Write-Host "  ? AutoInstall.ps1 not found!" -ForegroundColor Red
    exit 1
}

# Step 7: Create ZIP and Launcher
Write-Host ""
Write-Host "[7/7] Creating ZIP installer..." -ForegroundColor Cyan

# Create ZIP
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zipPath = "$OutputPath\ItemManager_v$version.zip"
[System.IO.Compression.ZipFile]::CreateFromDirectory($packagePath, $zipPath, 'Optimal', $false)

$zipSize = (Get-Item $zipPath).Length / 1MB
Write-Host "  ? ZIP created: $([math]::Round($zipSize, 2)) MB" -ForegroundColor Green

# Create PowerShell launcher script
$launcherContent = @"
# ItemManager Installer Launcher
# This script extracts and runs the installer

`$ErrorActionPreference = 'Stop'

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager v$version Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

try {
    # Find the ZIP file
    `$zipFile = Get-ChildItem -Path "`$PSScriptRoot" -Filter "ItemManager_v*.zip" | Select-Object -First 1
    
    if (-not `$zipFile) {
        throw "Installer ZIP file not found"
    }
    
    Write-Host "Found installer package: `$(`$zipFile.Name)" -ForegroundColor Green
    Write-Host ""
    
    # Extract to temp
    `$tempPath = Join-Path `$env:TEMP "ItemManager_Setup_`$PID"
    Write-Host "Extracting to: `$tempPath" -ForegroundColor Cyan
    
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory(`$zipFile.FullName, `$tempPath)
    
    Write-Host "Extraction complete" -ForegroundColor Green
    Write-Host ""
    
    # Run AutoInstall.ps1
    `$autoInstallPath = Join-Path `$tempPath "AutoInstall.ps1"
    
    if (Test-Path `$autoInstallPath) {
        Write-Host "Launching installer..." -ForegroundColor Cyan
        Write-Host ""
        & powershell.exe -ExecutionPolicy Bypass -WindowStyle Normal -File `$autoInstallPath
    } else {
        throw "AutoInstall.ps1 not found in package"
    }
    
} catch {
    Write-Host ""
    Write-Host "Installation failed: `$(`$_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}
"@

$launcherPath = "$OutputPath\Install_ItemManager.ps1"
Set-Content -Path $launcherPath -Value $launcherContent -Encoding UTF8

Write-Host "  ? Launcher created: Install_ItemManager.ps1" -ForegroundColor Green

# Create batch file launcher (for double-click)
$batchContent = @"
@echo off
title ItemManager v$version Setup
echo.
echo ====================================
echo   ItemManager v$version Setup
echo ====================================
echo.
echo Starting installation...
echo.

powershell.exe -ExecutionPolicy Bypass -WindowStyle Normal -File "%~dp0Install_ItemManager.ps1"

if errorlevel 1 (
    echo.
    echo Installation failed!
    pause
)
"@

$batchPath = "$OutputPath\Install_ItemManager.bat"
Set-Content -Path $batchPath -Value $batchContent -Encoding ASCII

Write-Host "  ? Batch launcher created: Install_ItemManager.bat" -ForegroundColor Green

# Create README
$readmeContent = @"
ItemManager v$version Installer
================================

INSTALLATION INSTRUCTIONS:

  Double-click:  Install_ItemManager.bat

That's it! The installer will:
  • Extract files to a temporary folder
  • Check for .NET 8 Desktop Runtime
  • Install ItemManager to %LOCALAPPDATA%\ItemManager
  • Create a desktop shortcut
  • Clean up temporary files

Alternative method:
  Right-click Install_ItemManager.ps1 ? Run with PowerShell

Package contents:
  • ItemManager v$version application
  • .NET 8 Desktop Runtime installer
  • Tesseract OCR with English data
  • Help documentation

For help or issues:
  https://github.com/vigilantmaster/ItemManager
"@

Set-Content -Path "$OutputPath\README.txt" -Value $readmeContent -Encoding UTF8
Write-Host "  ? README.txt created" -ForegroundColor Green

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Installer Package Created!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "?? Package: ItemManager v$version" -ForegroundColor Cyan
Write-Host "?? Location: $OutputPath" -ForegroundColor Gray
Write-Host ""
Write-Host "Files created:" -ForegroundColor White
Write-Host "  • Install_ItemManager.bat  ? Users double-click this!" -ForegroundColor Cyan
Write-Host "  • Install_ItemManager.ps1  (PowerShell version)" -ForegroundColor Gray
Write-Host "  • ItemManager_v$version.zip  (package data)" -ForegroundColor Gray
Write-Host "  • README.txt  (instructions)" -ForegroundColor Gray
Write-Host ""
Write-Host "Distribution:" -ForegroundColor White
Write-Host "  Share these files together:" -ForegroundColor Cyan
Write-Host "    - Install_ItemManager.bat" -ForegroundColor Gray
Write-Host "    - ItemManager_v$version.zip" -ForegroundColor Gray
Write-Host "    - README.txt (optional)" -ForegroundColor Gray
Write-Host ""
Write-Host "User experience:" -ForegroundColor White
Write-Host "  1. Download files" -ForegroundColor Gray
Write-Host "  2. Double-click Install_ItemManager.bat" -ForegroundColor Gray
Write-Host "  3. Done! ?" -ForegroundColor Green
Write-Host ""

Write-Host "Opening output folder..." -ForegroundColor Cyan
Start-Process explorer.exe -ArgumentList "$OutputPath"

Write-Host ""
Write-Host "Done! ??" -ForegroundColor Green
