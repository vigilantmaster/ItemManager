# CreateSinglePackage.ps1
# Creates a single self-extracting EXE containing both installers

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Create Single Package Installer" -ForegroundColor Cyan
Write-Host "  Self-Extracting Archive" -ForegroundColor Cyan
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

# Check installers exist
$appInstaller = ".\Installers\App\ItemManager_App_v1.1.0.exe"
$modelInstaller = ".\Installers\Model\ItemManager_Model_v1.1.0.msi"
$outputDir = ".\Installers\SinglePackage"
$outputFile = "$outputDir\ItemManager_Complete_v1.1.0.exe"

if (-not (Test-Path $appInstaller)) {
    Write-Host "? App installer not found!" -ForegroundColor Red
    Write-Host "  Run: .\Installers\App\CreateAppInstaller.ps1" -ForegroundColor Yellow
    pause
    exit 1
}

Write-Host "? App installer found (64.68 MB)" -ForegroundColor Green

$hasModel = Test-Path $modelInstaller
if ($hasModel) {
    $modelSize = [math]::Round((Get-Item $modelInstaller).Length / 1GB, 2)
    Write-Host "? Model installer found ($modelSize GB)" -ForegroundColor Green
} else {
    Write-Host "? Model installer not found - will create app-only package" -ForegroundColor Yellow
}

# Create temp directory
$tempDir = "$outputDir\Temp"
if (Test-Path $tempDir) {
    Remove-Item $tempDir -Recurse -Force
}
New-Item -Path $tempDir -ItemType Directory -Force | Out-Null

Write-Host "`nPreparing package..." -ForegroundColor Yellow

# Copy installers to temp
Copy-Item $appInstaller -Destination "$tempDir\ItemManager_App_v1.1.0.exe" -Force
if ($hasModel) {
    Copy-Item $modelInstaller -Destination "$tempDir\ItemManager_Model_v1.1.0.msi" -Force
}

# Create setup script
$setupScript = @'
@echo off
title ItemManager Setup v1.1.0
color 0B

echo ========================================
echo   ItemManager Setup v1.1.0
echo ========================================
echo.
echo Files extracted to: %CD%
echo.
echo What would you like to install?
echo.
echo   1. Complete Setup (App + Model)
echo   2. App Only
echo   3. Model Only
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
echo Installing application...
start /wait ItemManager_App_v1.1.0.exe
if exist ItemManager_Model_v1.1.0.msi (
    echo.
    echo Installing model...
    start /wait msiexec /i ItemManager_Model_v1.1.0.msi /qb
)
echo.
echo Installation complete!
pause
goto END

:APP
echo.
echo Installing application...
start /wait ItemManager_App_v1.1.0.exe
echo.
echo Done!
pause
goto END

:MODEL
if exist ItemManager_Model_v1.1.0.msi (
    echo.
    echo Installing model...
    start /wait msiexec /i ItemManager_Model_v1.1.0.msi /qb
    echo.
    echo Done!
) else (
    echo.
    echo Model installer not included in this package.
    echo Install app-only or download complete package.
)
pause
goto END

:END
exit
'@

$setupScript | Out-File -FilePath "$tempDir\Setup.bat" -Encoding ASCII

# Create README
$readme = @"
ItemManager v1.1.0 Setup Package

This self-extracting archive contains:
- ItemManager_App_v1.1.0.exe (Application)
$(if ($hasModel) { "- ItemManager_Model_v1.1.0.msi (Model - 20 GB)" } else { "- App only (no model)" })
- Setup.bat (Installation menu)

To Install:
1. Run this EXE - files will extract
2. Run Setup.bat
3. Choose installation option

Or run installers directly:
- ItemManager_App_v1.1.0.exe (application)
$(if ($hasModel) { "- ItemManager_Model_v1.1.0.msi (model)" })

Version: 1.1.0
"@

$readme | Out-File -FilePath "$tempDir\README.txt" -Encoding UTF8

# Create 7-Zip archive
Write-Host "Creating archive..." -ForegroundColor Yellow
$archivePath = "$outputDir\Package.7z"

& $7zipPath a -t7z -mx=1 "$archivePath" "$tempDir\*" | Out-Null

if (-not (Test-Path $archivePath)) {
    Write-Host "? Archive creation failed!" -ForegroundColor Red
    pause
    exit 1
}

$archiveSize = [math]::Round((Get-Item $archivePath).Length / 1GB, 2)
Write-Host "? Archive created ($archiveSize GB)" -ForegroundColor Green

# Create self-extracting executable
Write-Host "Creating self-extracting EXE..." -ForegroundColor Yellow

# Create SFX config
$sfxConfig = @"
;!@Install@!UTF-8!
Title="ItemManager v1.1.0 Setup"
BeginPrompt="Extract ItemManager installer files?`n`nSize: $(if ($hasModel) { "~20 GB" } else { "64 MB" })`nTime: ~30 seconds"
RunProgram="Setup.bat"
;!@InstallEnd@!
"@

$sfxConfigPath = "$outputDir\sfx_config.txt"
$sfxConfig | Out-File -FilePath $sfxConfigPath -Encoding UTF8

# Get 7z SFX module
$sfxModule = "C:\Program Files\7-Zip\7z.sfx"
if (-not (Test-Path $sfxModule)) {
    Write-Host "? 7z.sfx not found!" -ForegroundColor Red
    pause
    exit 1
}

# Combine SFX module + config + archive
try {
    # Read files as bytes
    $sfxBytes = [System.IO.File]::ReadAllBytes($sfxModule)
    $configBytes = [System.IO.File]::ReadAllBytes($sfxConfigPath)
    $archiveBytes = [System.IO.File]::ReadAllBytes($archivePath)
    
    # Create output directory
    New-Item -Path $outputDir -ItemType Directory -Force | Out-Null
    
    # Combine into single EXE
    $outputStream = [System.IO.File]::Create($outputFile)
    $outputStream.Write($sfxBytes, 0, $sfxBytes.Length)
    $outputStream.Write($configBytes, 0, $configBytes.Length)
    $outputStream.Write($archiveBytes, 0, $archiveBytes.Length)
    $outputStream.Close()
    
    Write-Host "? Self-extracting EXE created" -ForegroundColor Green
} catch {
    Write-Host "? Failed to create SFX: $_" -ForegroundColor Red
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
Write-Host "  ? Single Package Created!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "`nFile: ItemManager_Complete_v1.1.0.exe" -ForegroundColor Cyan
Write-Host "Size: $finalSize GB" -ForegroundColor Cyan
Write-Host "Location: $outputDir" -ForegroundColor Cyan

Write-Host "`nContents:" -ForegroundColor Yellow
Write-Host "  • ItemManager application installer" -ForegroundColor Green
if ($hasModel) {
    Write-Host "  • Llama 11B Vision model installer" -ForegroundColor Green
}
Write-Host "  • Setup menu (interactive)" -ForegroundColor Green
Write-Host "  • README" -ForegroundColor Green

Write-Host "`nHow to use:" -ForegroundColor Yellow
Write-Host "  1. Copy single EXE to target machine" -ForegroundColor Gray
Write-Host "  2. Run it - files extract automatically" -ForegroundColor Gray
Write-Host "  3. Choose installation option from menu" -ForegroundColor Gray
Write-Host "  4. Done!" -ForegroundColor Gray

Write-Host "`nBenefits:" -ForegroundColor Yellow
Write-Host "  ? Single file to transfer" -ForegroundColor Green
Write-Host "  ? Self-extracting (no tools needed)" -ForegroundColor Green
Write-Host "  ? Interactive menu" -ForegroundColor Green
Write-Host "  ? Can install app or model separately" -ForegroundColor Green

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
