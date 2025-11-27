# PrepareDeploymentPackage.ps1
# Creates a deployment package with installer + model for target machine

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Prepare Deployment Package v1.1.0" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$packagePath = ".\DeploymentPackage"
$installerSource = ".\SimpleNSIS\ItemManager_Setup_v1.1.0.exe"
$modelSource = "ItemManager\Resources\LlamaModel"

# Check installer exists
if (-not (Test-Path $installerSource)) {
    Write-Host "? Installer not found!" -ForegroundColor Red
    Write-Host "  Run: .\CreateSimpleNSISInstaller.ps1" -ForegroundColor Yellow
    pause
    exit 1
}

Write-Host "? Installer found" -ForegroundColor Green

# Check model exists
if (-not (Test-Path "$modelSource\config.json")) {
    Write-Host "? Model not found!" -ForegroundColor Red
    Write-Host "  Run: .\utilities\CopyLlamaToResources.ps1" -ForegroundColor Yellow
    pause
    exit 1
}

$modelFiles = Get-ChildItem "$modelSource\model-*.safetensors"
if ($modelFiles.Count -ne 5) {
    Write-Host "? Warning: Expected 5 model files, found $($modelFiles.Count)" -ForegroundColor Yellow
    $response = Read-Host "Continue? (y/n)"
    if ($response -ne 'y') { exit 0 }
}

Write-Host "? Model found ($($modelFiles.Count) files)" -ForegroundColor Green

# Create package directory
if (Test-Path $packagePath) {
    Write-Host "`nRemoving old package..." -ForegroundColor Yellow
    Remove-Item $packagePath -Recurse -Force
}

Write-Host "`nCreating deployment package..." -ForegroundColor Yellow
New-Item -Path $packagePath -ItemType Directory -Force | Out-Null

# Copy installer
Write-Host "  Copying installer..." -ForegroundColor Cyan
Copy-Item $installerSource -Destination $packagePath

# Copy model
Write-Host "  Copying model (~20 GB, this will take a few minutes)..." -ForegroundColor Cyan
New-Item -Path "$packagePath\LlamaModel" -ItemType Directory -Force | Out-Null
Copy-Item "$modelSource\*" -Destination "$packagePath\LlamaModel\" -Recurse -Force

# Create instructions
Write-Host "  Creating deployment instructions..." -ForegroundColor Cyan
$instructions = @"
# ItemManager v1.1.0 Deployment Package

## Contents:
1. ItemManager_Setup_v1.1.0.exe  (~75 MB)  - Application installer
2. LlamaModel\                   (~20 GB)  - Llama 11B Vision model

## Installation Steps:

### On Target Machine:

1. **Run Installer:**
   Double-click: ItemManager_Setup_v1.1.0.exe
   Follow installation wizard

2. **Copy Model:**
   Create directory:  C:\llama
   Copy folder:       LlamaModel\  ?  C:\llama\LlamaModel\

3. **Verify:**
   Open ItemManager
   Check: "Llama 11B Vision - Available"
   Try OCR scan

## Detailed Instructions:

See: https://github.com/vigilantmaster/ItemManager/docs/TARGET_MACHINE_SETUP_GUIDE.md

Or run test script (included in installer):
PowerShell: .\utilities\TestLlamaSetup_TargetMachine.ps1

## Support:

- Model not found? Copy to: C:\llama\LlamaModel\
- Python issues?  Install: Python 3.10+, torch, transformers, Pillow
- Still issues?   Check: docs\PILLOW_PIL_FIX.md

## Version: 1.1.0
## Created: $(Get-Date -Format "yyyy-MM-dd HH:mm")
"@

$instructions | Out-File -FilePath "$packagePath\DEPLOYMENT_INSTRUCTIONS.txt" -Encoding UTF8

# Calculate sizes
$installerSize = [math]::Round((Get-Item $installerSource).Length / 1MB, 2)
$modelSize = [math]::Round(($modelFiles | Measure-Object -Property Length -Sum).Sum / 1GB, 2)
$totalSize = [math]::Round($installerSize / 1024 + $modelSize, 2)

# Summary
Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  ? Deployment Package Ready!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "`nLocation: $packagePath" -ForegroundColor Cyan
Write-Host "`nContents:" -ForegroundColor Yellow
Write-Host "  • ItemManager_Setup_v1.1.0.exe ($installerSize MB)" -ForegroundColor Cyan
Write-Host "  • LlamaModel\ ($modelSize GB, $($modelFiles.Count) files)" -ForegroundColor Cyan
Write-Host "  • DEPLOYMENT_INSTRUCTIONS.txt" -ForegroundColor Cyan
Write-Host "`nTotal Size: ~$totalSize GB" -ForegroundColor Cyan

Write-Host "`nNext Steps:" -ForegroundColor Yellow
Write-Host "  1. Copy entire '$packagePath' folder to:" -ForegroundColor Gray
Write-Host "     - USB drive (need 25GB+ free)" -ForegroundColor Gray
Write-Host "     - Network share" -ForegroundColor Gray
Write-Host "     - External HDD" -ForegroundColor Gray
Write-Host "`n  2. On target machine:" -ForegroundColor Gray
Write-Host "     - Run ItemManager_Setup_v1.1.0.exe" -ForegroundColor Gray
Write-Host "     - Copy LlamaModel to C:\llama\LlamaModel\" -ForegroundColor Gray
Write-Host "     - Open ItemManager and test" -ForegroundColor Gray

Write-Host "`n  3. Read DEPLOYMENT_INSTRUCTIONS.txt for details" -ForegroundColor Gray

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
