# CreateModelSFX.ps1
# Creates a single self-extracting EXE for the model (bypasses WiX 2GB limit)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Create Model Self-Extracting Archive" -ForegroundColor Cyan
Write-Host "  Single File Model Installer" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Check for 7-Zip
$7zipPath = "C:\Program Files\7-Zip\7z.exe"
if (-not (Test-Path $7zipPath)) {
    Write-Host "? 7-Zip not found!" -ForegroundColor Red
    Write-Host "`nInstall 7-Zip:" -ForegroundColor Yellow
    Write-Host "  Download: https://www.7-zip.org/" -ForegroundColor Gray
    Write-Host "  Or: choco install 7zip" -ForegroundColor Gray
    pause
    exit 1
}

Write-Host "? 7-Zip found" -ForegroundColor Green

# Check model exists
$modelSource = "ItemManager\Resources\LlamaModel"
if (-not (Test-Path "$modelSource\config.json")) {
    Write-Host "? Model not found!" -ForegroundColor Red
    Write-Host "  Expected: $modelSource" -ForegroundColor Yellow
    pause
    exit 1
}

$modelFiles = Get-ChildItem "$modelSource\model-*.safetensors"
if ($modelFiles.Count -ne 5) {
    Write-Host "? Warning: Expected 5 model files, found $($modelFiles.Count)" -ForegroundColor Yellow
    $response = Read-Host "Continue? (y/n)"
    if ($response -ne 'y') { exit 0 }
}

$modelSize = [math]::Round(($modelFiles | Measure-Object -Property Length -Sum).Sum / 1GB, 2)
Write-Host "? Model found: $($modelFiles.Count) files, $modelSize GB" -ForegroundColor Green

$outputDir = ".\Installers\Model"
$outputFile = "$outputDir\ItemManager_Model_v1.1.0.exe"

Write-Host "`nCreating self-extracting archive..." -ForegroundColor Yellow
Write-Host "This will take 2-5 minutes (20 GB, minimal compression)`n" -ForegroundColor Gray

# Create temp directory for installer script
$tempDir = "$outputDir\TempSFX"
if (Test-Path $tempDir) {
    Remove-Item $tempDir -Recurse -Force
}
New-Item -Path $tempDir -ItemType Directory -Force | Out-Null

# Create installation script
$installScript = @'
@echo off
title Installing Llama 11B Vision Model
color 0B

echo ========================================
echo   Llama 11B Vision Model Installation
echo ========================================
echo.
echo Installing model to: %LOCALAPPDATA%\llama\LlamaModel
echo.
echo This will take a few minutes...
echo.

REM Create target directory
if not exist "%LOCALAPPDATA%\llama" mkdir "%LOCALAPPDATA%\llama"

REM Copy files
xcopy /E /I /Y "LlamaModel" "%LOCALAPPDATA%\llama\LlamaModel\"

if errorlevel 1 (
    echo.
    echo ERROR: Installation failed!
    echo.
    pause
    exit /b 1
)

echo.
echo ========================================
echo   Installation Complete!
echo ========================================
echo.
echo Model installed to:
echo %LOCALAPPDATA%\llama\LlamaModel
echo.
echo The model is now available for ItemManager to use.
echo.
pause
'@

$installScript | Out-File -FilePath "$tempDir\Install.bat" -Encoding ASCII

# Create README
$readme = @"
Llama 11B Vision Model v1.1.0

This self-extracting archive contains the Llama 11B Vision model
for ItemManager OCR functionality.

Installation:
1. Run this EXE
2. Files extract to temporary folder
3. Install.bat runs automatically
4. Model copies to: %LOCALAPPDATA%\llama\LlamaModel

Size: ~20 GB
Time: ~3-5 minutes

The model will be available for ItemManager after installation.
"@

$readme | Out-File -FilePath "$tempDir\README.txt" -Encoding UTF8

# Create 7-Zip archive with model + install script
Write-Host "Creating archive..." -ForegroundColor Yellow
$archivePath = "$outputDir\ModelArchive.7z"

# Archive model and install script
& $7zipPath a -t7z -mx=1 "$archivePath" "$modelSource\*" "$tempDir\Install.bat" "$tempDir\README.txt" | Out-Null

if (-not (Test-Path $archivePath)) {
    Write-Host "? Archive creation failed!" -ForegroundColor Red
    Remove-Item $tempDir -Recurse -Force
    pause
    exit 1
}

$archiveSize = [math]::Round((Get-Item $archivePath).Length / 1GB, 2)
Write-Host "? Archive created ($archiveSize GB)" -ForegroundColor Green

# Create SFX config
Write-Host "Creating self-extracting EXE..." -ForegroundColor Yellow

$sfxConfig = @"
;!@Install@!UTF-8!
Title="Llama 11B Vision Model Installer"
BeginPrompt="Install Llama 11B Vision Model?`n`nSize: ~20 GB`nLocation: %LOCALAPPDATA%\llama\LlamaModel`nTime: ~3-5 minutes"
RunProgram="Install.bat"
;!@InstallEnd@!
"@

$sfxConfigPath = "$outputDir\sfx_config.txt"
$sfxConfig | Out-File -FilePath $sfxConfigPath -Encoding UTF8

# Get 7z SFX module
$sfxModule = "C:\Program Files\7-Zip\7z.sfx"
if (-not (Test-Path $sfxModule)) {
    Write-Host "? 7z.sfx not found!" -ForegroundColor Red
    Remove-Item $tempDir -Recurse -Force
    Remove-Item $archivePath -Force
    pause
    exit 1
}

# Combine SFX module + config + archive
try {
    $sfxBytes = [System.IO.File]::ReadAllBytes($sfxModule)
    $configBytes = [System.IO.File]::ReadAllBytes($sfxConfigPath)
    $archiveBytes = [System.IO.File]::ReadAllBytes($archivePath)
    
    $outputStream = [System.IO.File]::Create($outputFile)
    $outputStream.Write($sfxBytes, 0, $sfxBytes.Length)
    $outputStream.Write($configBytes, 0, $configBytes.Length)
    $outputStream.Write($archiveBytes, 0, $archiveBytes.Length)
    $outputStream.Close()
    
    Write-Host "? Self-extracting EXE created" -ForegroundColor Green
} catch {
    Write-Host "? Failed to create SFX: $_" -ForegroundColor Red
    Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item $archivePath -Force -ErrorAction SilentlyContinue
    Remove-Item $sfxConfigPath -Force -ErrorAction SilentlyContinue
    pause
    exit 1
}

# Cleanup
Remove-Item $tempDir -Recurse -Force
Remove-Item $archivePath -Force
Remove-Item $sfxConfigPath -Force

# Summary
$finalSize = [math]::Round((Get-Item $outputFile).Length / 1GB, 2)

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  ? Model Installer Created!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "`nFile: ItemManager_Model_v1.1.0.exe" -ForegroundColor Cyan
Write-Host "Size: $finalSize GB" -ForegroundColor Cyan
Write-Host "Location: $outputDir" -ForegroundColor Cyan

Write-Host "`nContents:" -ForegroundColor Yellow
Write-Host "  • Llama 11B Vision Model ($modelSize GB)" -ForegroundColor Green
Write-Host "  • Automatic installation script" -ForegroundColor Green
Write-Host "  • Self-extracting (no tools needed)" -ForegroundColor Green

Write-Host "`nHow to use:" -ForegroundColor Yellow
Write-Host "  1. Copy this ONE file to target machine" -ForegroundColor Gray
Write-Host "  2. Run it" -ForegroundColor Gray
Write-Host "  3. Files extract and install automatically" -ForegroundColor Gray
Write-Host "  4. Model installs to: %LOCALAPPDATA%\llama\LlamaModel" -ForegroundColor Gray
Write-Host "  5. Done!" -ForegroundColor Gray

Write-Host "`nBenefits:" -ForegroundColor Yellow
Write-Host "  ? Single file (no WiX 2GB limit)" -ForegroundColor Green
Write-Host "  ? Self-extracting" -ForegroundColor Green
Write-Host "  ? Automatic installation" -ForegroundColor Green
Write-Host "  ? Works on any Windows" -ForegroundColor Green

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
