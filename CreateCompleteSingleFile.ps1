# ========================================
#  ItemManager Complete Single-File Installer Creator
#  (Builds Everything + Creates ONE File)
# ========================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager Single-File Installer" -ForegroundColor Cyan
Write-Host "  (Complete Build + Package)" -ForegroundColor Cyan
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

# Step 1: Build
Write-Host "[1/9] Building ItemManager..." -ForegroundColor Cyan
& dotnet build ItemManager\ItemManager.csproj -c Release *>$null
if ($LASTEXITCODE -ne 0) { Write-Host "  ? Build failed!" -ForegroundColor Red; exit 1 }
Write-Host "  ? Build successful" -ForegroundColor Green

# Step 2: Package structure
Write-Host "[2/9] Creating package..." -ForegroundColor Cyan
if (Test-Path $OutputPath) { Remove-Item -Path $OutputPath -Recurse -Force -ErrorAction SilentlyContinue }
New-Item -Path "$packagePath\ItemManager" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Prerequisites" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Documentation" -ItemType Directory -Force | Out-Null
Write-Host "  ? Structure created" -ForegroundColor Green

# Step 3: Copy files
Write-Host "[3/9] Copying application files..." -ForegroundColor Cyan
Copy-Item -Path "ItemManager\bin\Release\net8.0-windows\*" -Destination "$packagePath\ItemManager\" -Recurse -Force
Write-Host "  ? Files copied" -ForegroundColor Green

# Step 4: Documentation
Write-Host "[4/9] Copying documentation..." -ForegroundColor Cyan
$docs = @("HELP_TAB_COMPLETE.md", "OCR_QUICKSTART.md", "README.md")
$docsCopied = 0
foreach ($doc in $docs) {
    if (Test-Path $doc) {
        Copy-Item -Path $doc -Destination "$packagePath\Documentation\" -Force
        $docsCopied++
    }
}
Write-Host "  ? Copied $docsCopied documents" -ForegroundColor Green

# Step 5: Tesseract
Write-Host "[5/9] Setting up Tesseract..." -ForegroundColor Cyan
$tessDataSource = "C:\Users\vigil\Pictures\Item manager\tessdata\eng.traineddata"
if (Test-Path $tessDataSource) {
    New-Item -Path "$packagePath\ItemManager\tessdata" -ItemType Directory -Force | Out-Null
    Copy-Item -Path $tessDataSource -Destination "$packagePath\ItemManager\tessdata\" -Force
    Write-Host "  ? Tesseract data copied" -ForegroundColor Green
} else {
    Write-Host "  ??  Tesseract data not found" -ForegroundColor Yellow
}

# Step 6: .NET Runtime
Write-Host "[6/9] Checking .NET 8 Runtime..." -ForegroundColor Cyan
$dotnetFile = Get-ChildItem -Filter "windowsdesktop-runtime-8.0*.exe" -File -ErrorAction SilentlyContinue | Select-Object -First 1
if ($dotnetFile) {
    Copy-Item -Path $dotnetFile.FullName -Destination "$packagePath\Prerequisites\" -Force
    Write-Host "  ? .NET 8 included" -ForegroundColor Green
} else {
    Write-Host "  ?? Downloading .NET 8..." -ForegroundColor Cyan
    try {
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri "https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe" `
            -OutFile "$packagePath\Prerequisites\windowsdesktop-runtime-8.0-win-x64.exe" -UseBasicParsing
        $ProgressPreference = 'Continue'
        Write-Host "  ? .NET 8 downloaded" -ForegroundColor Green
    } catch {
        Write-Host "  ??  Download failed" -ForegroundColor Yellow
    }
}

# Copy AutoInstall
if (Test-Path "AutoInstall.ps1") {
    Copy-Item -Path "AutoInstall.ps1" -Destination "$packagePath\" -Force
} else {
    Write-Host "  ? AutoInstall.ps1 not found!" -ForegroundColor Red
    exit 1
}

# Step 7: Create ZIP
Write-Host "[7/9] Creating ZIP package..." -ForegroundColor Cyan
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zipPath = "$OutputPath\package_temp.zip"
[System.IO.Compression.ZipFile]::CreateFromDirectory($packagePath, $zipPath, 'Optimal', $false)
$zipSize = (Get-Item $zipPath).Length / 1MB
Write-Host "  ? ZIP created: $([math]::Round($zipSize, 2)) MB" -ForegroundColor Green

# Step 8: Read ZIP as Base64
Write-Host "[8/9] Encoding package data..." -ForegroundColor Cyan
$zipBytes = [System.IO.File]::ReadAllBytes($zipPath)
$zipBase64 = [Convert]::ToBase64String($zipBytes)
Write-Host "  ? Package encoded" -ForegroundColor Green

# Step 9: Create self-extracting BAT
Write-Host "[9/9] Creating single-file installer..." -ForegroundColor Cyan

$batchContent = @"
<# :
@echo off
setlocal
title ItemManager v$version Setup

echo.
echo ========================================
echo   ItemManager v$version Setup
echo ========================================
echo.

:: Ask for confirmation
set /p "confirm=Install ItemManager v$version? (Y/N): "
if /i not "!confirm!"=="Y" if /i not "!confirm!"=="y" (
    echo Installation cancelled.
    timeout /t 2 >nul
    exit /b 0
)

echo.
echo Starting installation...
echo.

:: Extract and run using PowerShell
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Expression (Get-Content '%~f0' -Raw)"

exit /b 0
#>

# PowerShell section (embedded in batch file)
`$ErrorActionPreference = 'Stop'

try {
    Write-Host "Extracting installation files..." -ForegroundColor Cyan
    
    # Create temp folder
    `$tempPath = Join-Path `$env:TEMP "ItemManager_Setup_`$PID"
    New-Item -Path `$tempPath -ItemType Directory -Force | Out-Null
    
    # Decode embedded ZIP (starts after this line)
    `$zipData = @'
$zipBase64
'@
    
    `$zipBytes = [Convert]::FromBase64String(`$zipData)
    `$zipPath = Join-Path `$tempPath "package.zip"
    [System.IO.File]::WriteAllBytes(`$zipPath, `$zipBytes)
    
    # Extract ZIP
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory(`$zipPath, `$tempPath)
    Remove-Item `$zipPath -Force
    
    Write-Host "? Extraction complete" -ForegroundColor Green
    Write-Host ""
    
    # Run AutoInstall.ps1
    `$autoInstallPath = Join-Path `$tempPath "AutoInstall.ps1"
    if (Test-Path `$autoInstallPath) {
        Write-Host "Launching installer..." -ForegroundColor Cyan
        & powershell.exe -ExecutionPolicy Bypass -WindowStyle Normal -File `$autoInstallPath
    } else {
        throw "AutoInstall.ps1 not found"
    }
} catch {
    Write-Host ""
    Write-Host "? Installation failed: `$(`$_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}
"@

$outputFile = "$OutputPath\ItemManager_Setup_v$version.bat"
Set-Content -Path $outputFile -Value $batchContent -Encoding UTF8

# Cleanup
Remove-Item $zipPath -Force -ErrorAction SilentlyContinue
Remove-Item $packagePath -Recurse -Force -ErrorAction SilentlyContinue

$fileSize = (Get-Item $outputFile).Length / 1MB

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  ? Single-File Installer Created!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "?? File: ItemManager_Setup_v$version.bat" -ForegroundColor Cyan
Write-Host "?? Size: $([math]::Round($fileSize, 2)) MB" -ForegroundColor Yellow
Write-Host "?? Location: $OutputPath" -ForegroundColor Gray
Write-Host ""
Write-Host "? TRUE single-file installer!" -ForegroundColor Green
Write-Host "   • Just ONE .bat file" -ForegroundColor Gray
Write-Host "   • ZIP embedded inside" -ForegroundColor Gray
Write-Host "   • Self-extracting" -ForegroundColor Gray
Write-Host "   • No dependencies" -ForegroundColor Gray
Write-Host ""
Write-Host "?? Distribution:" -ForegroundColor White
Write-Host "   Share this ONE file:" -ForegroundColor Cyan
Write-Host "     ItemManager_Setup_v$version.bat" -ForegroundColor Green
Write-Host ""
Write-Host "?? User experience:" -ForegroundColor White
Write-Host "   1. Download ItemManager_Setup_v$version.bat" -ForegroundColor Gray
Write-Host "   2. Double-click it" -ForegroundColor Gray
Write-Host "   3. Press Y to confirm" -ForegroundColor Gray
Write-Host "   4. Installation runs automatically" -ForegroundColor Gray
Write-Host "   5. Done! ?" -ForegroundColor Green
Write-Host ""

Write-Host "Opening output folder..." -ForegroundColor Cyan
Start-Process explorer.exe -ArgumentList "/select,`"$outputFile`""

Write-Host ""
Write-Host "Done! ??" -ForegroundColor Green
