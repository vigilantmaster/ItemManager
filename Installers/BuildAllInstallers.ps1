# BuildAllInstallers.ps1
# Master script to build all three installers

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Build All Installers v1.1.0" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$ErrorActionPreference = "Continue"

# Check prerequisites
Write-Host "Checking prerequisites..." -ForegroundColor Yellow

# Check NSIS
if (-not (Test-Path "C:\Program Files (x86)\NSIS\makensis.exe")) {
    Write-Host "? NSIS not found!" -ForegroundColor Red
    Write-Host "  Install from: https://nsis.sourceforge.io/" -ForegroundColor Gray
    $continue = Read-Host "Continue anyway? (y/n)"
    if ($continue -ne 'y') { exit 1 }
} else {
    Write-Host "? NSIS found" -ForegroundColor Green
}

# Check WiX - support both v3.11 and v3.14
$wixFound = $false
if (Test-Path "C:\Program Files (x86)\WiX Toolset v3.14\bin") {
    Write-Host "? WiX Toolset v3.14 found" -ForegroundColor Green
    $wixFound = $true
} elseif (Test-Path "C:\Program Files (x86)\WiX Toolset v3.11\bin") {
    Write-Host "? WiX Toolset v3.11 found" -ForegroundColor Green
    $wixFound = $true
}

if (-not $wixFound) {
    Write-Host "? WiX Toolset not found!" -ForegroundColor Red
    Write-Host "  Install: choco install wixtoolset" -ForegroundColor Gray
    Write-Host "  Or: https://wixtoolset.org/" -ForegroundColor Gray
    $continue = Read-Host "Continue anyway? (y/n)"
    if ($continue -ne 'y') { exit 1 }
}

# Check model
if (-not (Test-Path "ItemManager\Resources\LlamaModel\config.json")) {
    Write-Host "? Model not found!" -ForegroundColor Red
    Write-Host "  Run: .\utilities\CopyLlamaToResources.ps1" -ForegroundColor Gray
    pause
    exit 1
} else {
    $modelFiles = Get-ChildItem "ItemManager\Resources\LlamaModel\model-*.safetensors"
    Write-Host "? Model found ($($modelFiles.Count) files)" -ForegroundColor Green
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Building Installers" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Ask what to build
Write-Host "What would you like to build?" -ForegroundColor Yellow
Write-Host "  1. All three installers (Complete package)"
Write-Host "  2. App installer only (Quick)"
Write-Host "  3. Model installer only"
Write-Host "  4. Combined launcher only (if installers already built)"
Write-Host ""
$choice = Read-Host "Enter choice (1-4)"

$buildApp = $false
$buildModel = $false
$buildCombined = $false

switch ($choice) {
    "1" { $buildApp = $true; $buildModel = $true; $buildCombined = $true }
    "2" { $buildApp = $true }
    "3" { $buildModel = $true }
    "4" { $buildCombined = $true }
    default { Write-Host "Invalid choice"; pause; exit 1 }
}

# Build app installer
if ($buildApp) {
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "  Building App Installer" -ForegroundColor Cyan
    Write-Host "========================================`n" -ForegroundColor Cyan
    
    & ".\Installers\App\CreateAppInstaller.ps1"
    
    if (-not (Test-Path ".\Installers\App\ItemManager_App_v1.1.0.exe")) {
        Write-Host "`n? App installer build failed!" -ForegroundColor Red
        pause
        exit 1
    }
    
    Write-Host "`n? App installer built successfully" -ForegroundColor Green
    Start-Sleep -Seconds 2
}

# Build model installer
if ($buildModel) {
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "  Building Model Installer" -ForegroundColor Cyan
    Write-Host "========================================`n" -ForegroundColor Cyan
    
    Write-Host "? This will take several minutes (20 GB model)" -ForegroundColor Yellow
    $continue = Read-Host "Continue? (y/n)"
    if ($continue -ne 'y') {
        Write-Host "Skipping model installer" -ForegroundColor Gray
    } else {
        & ".\Installers\Model\CreateModelInstaller.ps1"
        
        if (-not (Test-Path ".\Installers\Model\ItemManager_Model_v1.1.0.msi")) {
            Write-Host "`n? Model installer build failed!" -ForegroundColor Red
            pause
            exit 1
        }
        
        Write-Host "`n? Model installer built successfully" -ForegroundColor Green
        Start-Sleep -Seconds 2
    }
}

# Build combined launcher
if ($buildCombined) {
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "  Building Combined Launcher" -ForegroundColor Cyan
    Write-Host "========================================`n" -ForegroundColor Cyan
    
    & ".\Installers\Combined\CreateCombinedLauncher.ps1"
    
    Write-Host "`n? Combined launcher built successfully" -ForegroundColor Green
}

# Final summary
Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  ? Build Complete!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "Built installers:" -ForegroundColor Yellow

if (Test-Path ".\Installers\App\ItemManager_App_v1.1.0.exe") {
    $appSize = [math]::Round((Get-Item ".\Installers\App\ItemManager_App_v1.1.0.exe").Length / 1MB, 2)
    Write-Host "  ? App installer: $appSize MB" -ForegroundColor Green
    Write-Host "    Location: .\Installers\App\" -ForegroundColor Gray
}

if (Test-Path ".\Installers\Model\ItemManager_Model_v1.1.0.msi") {
    $modelSize = [math]::Round((Get-Item ".\Installers\Model\ItemManager_Model_v1.1.0.msi").Length / 1GB, 2)
    Write-Host "  ? Model installer: $modelSize GB" -ForegroundColor Green
    Write-Host "    Location: .\Installers\Model\" -ForegroundColor Gray
}

if (Test-Path ".\Installers\Combined\Setup.bat") {
    Write-Host "  ? Combined launcher" -ForegroundColor Green
    Write-Host "    Location: .\Installers\Combined\" -ForegroundColor Gray
}

Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "  1. Test installers on clean VM/machine" -ForegroundColor Gray
Write-Host "  2. Copy .\Installers\Combined\ folder to target" -ForegroundColor Gray
Write-Host "  3. Run Setup.bat on target machine" -ForegroundColor Gray

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
