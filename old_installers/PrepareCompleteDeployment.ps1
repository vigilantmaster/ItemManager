# Complete Deployment Package Creator
# Run this on your DEVELOPMENT computer

$ErrorActionPreference = "Stop"

Write-Host "🚀 ItemManager Complete Deployment Package Creator" -ForegroundColor Cyan
Write-Host "===================================================`n" -ForegroundColor Cyan

# Paths
$projectRoot = "C:\Users\vigil\OneDrive\Projects\ItemManager\ItemManager"
$nugetCache = "$env:USERPROFILE\.nuget\packages"
$deployFolder = "C:\Temp\ItemManager_Complete_Deploy"
$dataFolder = [Environment]::GetFolderPath("MyPictures") + "\Item manager"

# Clean and create deployment folder
Write-Host "🗑️  Cleaning old deployment..." -ForegroundColor Yellow
if (Test-Path $deployFolder) {
    Remove-Item $deployFolder -Recurse -Force
}
New-Item -Path $deployFolder -ItemType Directory -Force | Out-Null
New-Item -Path "$deployFolder\runtimes\win-x64\native" -ItemType Directory -Force | Out-Null
New-Item -Path "$deployFolder\Data" -ItemType Directory -Force | Out-Null

# Build Release version
Write-Host "`n📦 Building Release version..." -ForegroundColor Yellow
Push-Location $projectRoot
try {
    dotnet clean -c Release *> $null
    $buildOutput = dotnet build -c Release 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Build failed!" -ForegroundColor Red
        Write-Host $buildOutput
        exit 1
    }
    Write-Host "✅ Build successful" -ForegroundColor Green
}
finally {
    Pop-Location
}

# Copy application files
Write-Host "`n📂 Copying application files..." -ForegroundColor Yellow
$releaseFolder = "$projectRoot\bin\Release\net8.0-windows"
if (!(Test-Path $releaseFolder)) {
    Write-Host "❌ Release folder not found: $releaseFolder" -ForegroundColor Red
    exit 1
}

Copy-Item "$releaseFolder\*" -Destination $deployFolder -Recurse -Force -Exclude @("*.pdb", "*.xml", "ref", "*.json")
Write-Host "✅ Application files copied" -ForegroundColor Green

# List copied DLLs
$dlls = Get-ChildItem "$deployFolder\*.dll" | Select-Object -ExpandProperty Name
Write-Host "   DLLs included: $($dlls.Count)" -ForegroundColor Gray

# Copy Tesseract native DLLs
Write-Host "`n📂 Copying Tesseract native dependencies..." -ForegroundColor Yellow
$tesseractPath = "$nugetCache\tesseract\5.2.0\runtimes\win-x64\native"
if (Test-Path $tesseractPath) {
    Copy-Item "$tesseractPath\*" -Destination "$deployFolder\runtimes\win-x64\native\" -Force
    $nativeDlls = Get-ChildItem "$deployFolder\runtimes\win-x64\native\*.dll" | Select-Object -ExpandProperty Name
    Write-Host "✅ Native DLLs copied: $($nativeDlls -join ', ')" -ForegroundColor Green
} else {
    Write-Host "⚠️  Tesseract native DLLs not found!" -ForegroundColor Yellow
    Write-Host "   Path checked: $tesseractPath" -ForegroundColor Gray
    Write-Host "   OCR features may not work on target computer!" -ForegroundColor Yellow
}

# Copy data files
Write-Host "`n📂 Copying data files from $dataFolder..." -ForegroundColor Yellow
if (Test-Path $dataFolder) {
    # Copy Inventory.xlsx
    if (Test-Path "$dataFolder\Inventory.xlsx") {
        Copy-Item "$dataFolder\Inventory.xlsx" -Destination "$deployFolder\Data\" -Force
        Write-Host "✅ Inventory.xlsx copied" -ForegroundColor Green
    }
    
    # Copy Images folder
    if (Test-Path "$dataFolder\Images") {
        Copy-Item "$dataFolder\Images" -Destination "$deployFolder\Data\" -Recurse -Force
        $imageCount = (Get-ChildItem "$deployFolder\Data\Images" -Recurse -File).Count
        Write-Host "✅ Images folder copied ($imageCount files)" -ForegroundColor Green
    }
    
    # Copy tessdata if exists
    if (Test-Path "$dataFolder\tessdata") {
        Copy-Item "$dataFolder\tessdata" -Destination "$deployFolder\Data\" -Recurse -Force
        Write-Host "✅ Tessdata folder copied (OCR language data)" -ForegroundColor Green
    }
} else {
    Write-Host "⚠️  Data folder not found at: $dataFolder" -ForegroundColor Yellow
    Write-Host "   App will create new data on first run" -ForegroundColor Gray
}

# Copy deployment scripts
Write-Host "`n📂 Copying deployment scripts..." -ForegroundColor Yellow
$scriptsPath = Split-Path $projectRoot -Parent
foreach ($script in @("Deploy.ps1", "Deploy.bat", "CreatePackage.ps1")) {
    if (Test-Path "$scriptsPath\$script") {
        Copy-Item "$scriptsPath\$script" -Destination $deployFolder -Force
        Write-Host "✅ $script copied" -ForegroundColor Green
    }
}

# Create installation instructions
Write-Host "`n📝 Creating installation instructions..." -ForegroundColor Yellow
$instructions = @"
╔═══════════════════════════════════════════════════════════════╗
║         ITEMMANAGER - COMPLETE DEPLOYMENT PACKAGE             ║
╚═══════════════════════════════════════════════════════════════╝

REQUIREMENTS ON TARGET COMPUTER:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✅ Windows 10/11 (64-bit)
✅ .NET 8 Desktop Runtime
   Download: https://dotnet.microsoft.com/download/dotnet/8.0
   Get: ".NET Desktop Runtime 8.0.x - Windows x64"

INSTALLATION STEPS:
━━━━━━━━━━━━━━━━━━━
1. Copy this ENTIRE folder to target computer
2. Install .NET 8 Desktop Runtime (if not already installed)
3. Right-click Deploy.bat → Run as Administrator
4. Double-click ItemManager.exe to run the app

VERIFYING .NET RUNTIME:
━━━━━━━━━━━━━━━━━━━━━━
Open Command Prompt or PowerShell and run:
    dotnet --list-runtimes

You should see:
    Microsoft.WindowsDesktop.App 8.0.x [path]

If not, install from link above.

FOLDER STRUCTURE:
━━━━━━━━━━━━━━━━━
ItemManager.exe                 Main application
*.dll                          Dependencies
runtimes\win-x64\native\       Native DLLs (Tesseract OCR)
Data\Inventory.xlsx            Your inventory data
Data\Images\                   Product images
Deploy.bat                     Data deployment script
Deploy.ps1                     PowerShell deployment script

TROUBLESHOOTING:
━━━━━━━━━━━━━━━━
❌ App won't start:
   → Install .NET 8 Desktop Runtime
   → Check Windows Event Viewer for errors

❌ "Could not load DLL" error:
   → Ensure runtimes\win-x64\native\ folder exists
   → Check that it contains .dll files

❌ No inventory data shows:
   → Make sure Deploy.bat ran successfully
   → Check C:\Users\[YourName]\Pictures\Item manager\

❌ OCR (text scanning) doesn't work:
   → Verify runtimes\win-x64\native\tesseract50.dll exists
   → Check that tessdata folder was deployed

GETTING HELP:
━━━━━━━━━━━━━
• Error logs: C:\Users\[YourName]\Pictures\Item manager\ErrorLog.txt
• Check Windows Event Viewer → Application logs
• Ensure all files from this package were copied

FIRST RUN:
━━━━━━━━━━
The app will automatically:
• Create folders in Pictures\Item manager\
• Initialize Inventory.xlsx if needed
• Set up error logging

Enjoy using ItemManager! 🎉
"@

$instructions | Out-File -FilePath "$deployFolder\INSTALL_INSTRUCTIONS.txt" -Encoding UTF8

# Create quick start batch file
$quickStart = @"
@echo off
echo ========================================
echo   ItemManager Quick Start
echo ========================================
echo.
echo Checking .NET Runtime...
dotnet --list-runtimes | findstr "Microsoft.WindowsDesktop.App 8.0" >nul 2>&1
if errorlevel 1 (
    echo.
    echo ERROR: .NET 8 Desktop Runtime not found!
    echo.
    echo Please install it from:
    echo https://dotnet.microsoft.com/download/dotnet/8.0
    echo.
    pause
    exit /b 1
)
echo [OK] .NET 8 Runtime found
echo.
echo Deploying data files...
call Deploy.bat
echo.
echo Starting ItemManager...
start ItemManager.exe
echo.
echo If the app doesn't start, check INSTALL_INSTRUCTIONS.txt
echo.
pause
"@

$quickStart | Out-File -FilePath "$deployFolder\QuickStart.bat" -Encoding ASCII

# Create PowerShell diagnostic script
$diagnostic = @"
# ItemManager Deployment Diagnostic Tool
Write-Host "ItemManager Deployment Diagnostics" -ForegroundColor Cyan
Write-Host "===================================`n" -ForegroundColor Cyan

# Check .NET Runtime
Write-Host "Checking .NET Runtime..." -ForegroundColor Yellow
`$runtimes = dotnet --list-runtimes 2>&1
`$hasRuntime = `$runtimes | Where-Object { `$_ -match "Microsoft.WindowsDesktop.App 8.0" }
if (`$hasRuntime) {
    Write-Host "[OK] .NET 8 Desktop Runtime found" -ForegroundColor Green
    Write-Host "    `$hasRuntime`n" -ForegroundColor Gray
} else {
    Write-Host "[ERROR] .NET 8 Desktop Runtime NOT found!" -ForegroundColor Red
    Write-Host "Download from: https://dotnet.microsoft.com/download/dotnet/8.0`n" -ForegroundColor Yellow
}

# Check files
Write-Host "Checking application files..." -ForegroundColor Yellow
`$requiredFiles = @("ItemManager.exe", "ItemManager.dll", "ClosedXML.dll", "Tesseract.dll")
foreach (`$file in `$requiredFiles) {
    if (Test-Path `$file) {
        Write-Host "[OK] `$file" -ForegroundColor Green
    } else {
        Write-Host "[MISSING] `$file" -ForegroundColor Red
    }
}

# Check native DLLs
Write-Host "`nChecking native dependencies..." -ForegroundColor Yellow
`$nativePath = "runtimes\win-x64\native"
if (Test-Path `$nativePath) {
    `$nativeDlls = Get-ChildItem "`$nativePath\*.dll" 2>$null
    if (`$nativeDlls) {
        Write-Host "[OK] Native DLLs found:" -ForegroundColor Green
        foreach (`$dll in `$nativeDlls) {
            Write-Host "    `$(`$dll.Name)" -ForegroundColor Gray
        }
    } else {
        Write-Host "[WARNING] No DLL files in `$nativePath" -ForegroundColor Yellow
    }
} else {
    Write-Host "[MISSING] `$nativePath folder" -ForegroundColor Red
}

# Check data deployment
Write-Host "`nChecking data deployment..." -ForegroundColor Yellow
`$dataPath = [Environment]::GetFolderPath("MyPictures") + "\Item manager"
if (Test-Path "`$dataPath\Inventory.xlsx") {
    Write-Host "[OK] Inventory.xlsx deployed" -ForegroundColor Green
} else {
    Write-Host "[NOT DEPLOYED] Run Deploy.bat first" -ForegroundColor Yellow
}

Write-Host "`n===================================`n" -ForegroundColor Cyan
Write-Host "Diagnostic complete. Press any key to exit..."
`$null = `$Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
"@

$diagnostic | Out-File -FilePath "$deployFolder\Diagnostic.ps1" -Encoding UTF8

Write-Host "✅ Installation files created" -ForegroundColor Green

# Create summary
Write-Host "`n╔═══════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║            DEPLOYMENT PACKAGE COMPLETE!                       ║" -ForegroundColor Green
Write-Host "╚═══════════════════════════════════════════════════════════════╝" -ForegroundColor Green

Write-Host "`n📁 Location: $deployFolder`n" -ForegroundColor Cyan

# Statistics
$appFiles = (Get-ChildItem $deployFolder -File -Filter "*.dll").Count
$totalFiles = (Get-ChildItem $deployFolder -Recurse -File).Count
$size = (Get-ChildItem $deployFolder -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB

Write-Host "📊 Package Statistics:" -ForegroundColor Cyan
Write-Host "   Application DLLs: $appFiles"
Write-Host "   Total files: $totalFiles"
Write-Host "   Total size: $([math]::Round($size, 2)) MB`n"

# List key files
Write-Host "📋 Key Files Included:" -ForegroundColor Cyan
Write-Host "   ✅ ItemManager.exe"
Write-Host "   ✅ All dependencies ($appFiles DLLs)"
if (Test-Path "$deployFolder\runtimes") {
    Write-Host "   ✅ Native DLLs (Tesseract OCR)"
}
if (Test-Path "$deployFolder\Data\Inventory.xlsx") {
    Write-Host "   ✅ Inventory data"
}
if (Test-Path "$deployFolder\Data\Images") {
    $imgCount = (Get-ChildItem "$deployFolder\Data\Images" -Recurse -File -ErrorAction SilentlyContinue).Count
    Write-Host "   ✅ Images ($imgCount files)"
}
Write-Host "   ✅ Deployment scripts"
Write-Host "   ✅ Installation instructions`n"

Write-Host "📋 Next Steps on TARGET Computer:" -ForegroundColor Yellow
Write-Host "   1. Copy this folder: $deployFolder"
Write-Host "   2. Install .NET 8 Desktop Runtime (if needed)"
Write-Host "   3. Run QuickStart.bat (recommended)"
Write-Host "      OR"
Write-Host "      a. Run Deploy.bat"
Write-Host "      b. Double-click ItemManager.exe`n"

Write-Host "💡 Tip: Run Diagnostic.ps1 on target computer if you have issues`n" -ForegroundColor Cyan

# Offer to open folder
$open = Read-Host "Open deployment folder now? (Y/N)"
if ($open -eq 'Y' -or $open -eq 'y') {
    Start-Process "explorer.exe" -ArgumentList $deployFolder
}

Write-Host "`n✅ Done! Package ready for deployment.`n" -ForegroundColor Green

.\CreatePortableInstaller.ps1
