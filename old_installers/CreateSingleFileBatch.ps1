# ========================================
#  ItemManager ULTIMATE Single-File Installer
#  (Self-Extracting BAT with Embedded ZIP)
# ========================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager Single-File Creator" -ForegroundColor Cyan
Write-Host "  (Self-Extracting Batch File)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Configuration
$version = "1.0.0"
$OutputPath = ".\PortableInstaller"
$packagePath = "$OutputPath\ItemManager_Setup_v$version"

# Check if ZIP exists
$zipPath = "$OutputPath\ItemManager_v$version.zip"

if (-not (Test-Path $zipPath)) {
    Write-Host "? ZIP file not found!" -ForegroundColor Red
    Write-Host "   Expected: $zipPath" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Please run CreateSimpleInstaller.ps1 first." -ForegroundColor Yellow
    exit 1
}

Write-Host "?? Found package ZIP" -ForegroundColor Green
Write-Host "?? Version: $version" -ForegroundColor Yellow
Write-Host ""

Write-Host "Creating single-file installer..." -ForegroundColor Cyan

# Read ZIP as Base64
$zipBytes = [System.IO.File]::ReadAllBytes($zipPath)
$zipBase64 = [Convert]::ToBase64String($zipBytes)

# Create self-extracting batch file
$batchContent = @"
@echo off
setlocal enabledelayedexpansion
title ItemManager v$version Setup

:: Display header
echo.
echo ========================================
echo   ItemManager v$version Setup
echo ========================================
echo.
echo Starting installation...
echo.

:: Create temp folder
set "TEMP_DIR=%TEMP%\ItemManager_Setup_%RANDOM%"
if not exist "!TEMP_DIR!" mkdir "!TEMP_DIR!"

:: Extract embedded ZIP using PowerShell
echo Extracting installation files...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
"`$base64 = Get-Content '%~f0' | Select-Object -Skip 1000 | Out-String; ^
`$bytes = [Convert]::FromBase64String(`$base64); ^
`$zipPath = Join-Path '!TEMP_DIR!' 'package.zip'; ^
[System.IO.File]::WriteAllBytes(`$zipPath, `$bytes); ^
Add-Type -Assembly System.IO.Compression.FileSystem; ^
[System.IO.Compression.ZipFile]::ExtractToDirectory(`$zipPath, '!TEMP_DIR!'); ^
Remove-Item `$zipPath -Force"

if errorlevel 1 (
    echo.
    echo Installation failed during extraction.
    pause
    exit /b 1
)

echo Extraction complete.
echo.

:: Run AutoInstall.ps1
echo Launching installer...
powershell.exe -ExecutionPolicy Bypass -WindowStyle Normal -File "!TEMP_DIR!\AutoInstall.ps1"

:: Cleanup happens in AutoInstall.ps1

exit /b 0

:DATA
$zipBase64
"@

$outputFile = "$OutputPath\ItemManager_Setup_v$version.bat"
Set-Content -Path $outputFile -Value $batchContent -Encoding ASCII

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
Write-Host "? Features:" -ForegroundColor White
Write-Host "   • Just ONE file (.bat)" -ForegroundColor Gray
Write-Host "   • Self-extracting" -ForegroundColor Gray
Write-Host "   • ZIP embedded inside" -ForegroundColor Gray
Write-Host "   • No dependencies" -ForegroundColor Gray
Write-Host ""
Write-Host "?? Distribution:" -ForegroundColor White
Write-Host "   Share this ONE file:" -ForegroundColor Cyan
Write-Host "     ItemManager_Setup_v$version.bat" -ForegroundColor Green
Write-Host ""
Write-Host "?? User experience:" -ForegroundColor White
Write-Host "   1. Download the BAT file" -ForegroundColor Gray
Write-Host "   2. Double-click it" -ForegroundColor Gray
Write-Host "   3. Installation starts automatically" -ForegroundColor Gray
Write-Host "   4. Done! ?" -ForegroundColor Green
Write-Host ""

Write-Host "Opening output folder..." -ForegroundColor Cyan
Start-Process explorer.exe -ArgumentList "/select,`"$outputFile`""

Write-Host ""
Write-Host "Done! ??" -ForegroundColor Green
