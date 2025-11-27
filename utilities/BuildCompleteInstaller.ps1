# BuildCompleteInstaller.ps1
# Build installer with complete Llama model included

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Build Complete Installer v1.1.0" -ForegroundColor Cyan
Write-Host "  With Llama 11B Vision Model" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Check model exists
$modelPath = "ItemManager\Resources\LlamaModel"
if (-not (Test-Path "$modelPath\config.json")) {
    Write-Host "? Model not found in Resources!" -ForegroundColor Red
    Write-Host "  Run: .\utilities\CopyLlamaToResources.ps1" -ForegroundColor Yellow
    pause
    exit 1
}

# Count model files
$modelFiles = Get-ChildItem "$modelPath\model-*.safetensors"
if ($modelFiles.Count -ne 5) {
    Write-Host "? Warning: Found $($modelFiles.Count) model files, expected 5" -ForegroundColor Yellow
    $response = Read-Host "Continue anyway? (y/n)"
    if ($response -ne 'y') { exit 0 }
}

$modelSize = ($modelFiles | Measure-Object -Property Length -Sum).Sum / 1GB
Write-Host "? Model found: $($modelFiles.Count) files, $([math]::Round($modelSize, 2)) GB" -ForegroundColor Green

# Build application
Write-Host "`nBuilding application..." -ForegroundColor Yellow
dotnet build ItemManager\ItemManager.csproj -c Release

if ($LASTEXITCODE -ne 0) {
    Write-Host "? Build failed!" -ForegroundColor Red
    pause
    exit 1
}

Write-Host "? Build successful" -ForegroundColor Green

# Build installer
Write-Host "`nBuilding installer (this will take a few minutes)..." -ForegroundColor Yellow
Write-Host "Installer will be ~95 GB with model included" -ForegroundColor Gray

& ".\CreateSimpleNSISInstaller.ps1"

if ($LASTEXITCODE -ne 0) {
    Write-Host "`n? Installer build failed!" -ForegroundColor Red
    pause
    exit 1
}

# Verify installer
$installer = ".\SimpleNSIS\ItemManager_Setup_v1.1.0.exe"
if (Test-Path $installer) {
    $installerSize = (Get-Item $installer).Length / 1GB
    
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "  ? Installer Build Complete!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "`nInstaller: ItemManager_Setup_v1.1.0.exe" -ForegroundColor Cyan
    Write-Host "Size: $([math]::Round($installerSize, 2)) GB" -ForegroundColor Cyan
    Write-Host "Location: .\SimpleNSIS\" -ForegroundColor Cyan
    
    Write-Host "`nIncludes:" -ForegroundColor Yellow
    Write-Host "  ? ItemManager v1.1.0" -ForegroundColor Green
    Write-Host "  ? .NET 8 Runtime" -ForegroundColor Green
    Write-Host "  ? Llama 11B Vision Model (19.87 GB)" -ForegroundColor Green
    Write-Host "  ? Complete offline setup" -ForegroundColor Green
    
    Write-Host "`nReady to deploy:" -ForegroundColor Yellow
    Write-Host "  1. Copy installer to target machine" -ForegroundColor Gray
    Write-Host "  2. Run installer" -ForegroundColor Gray
    Write-Host "  3. No additional setup needed!" -ForegroundColor Gray
    Write-Host "  4. Works completely offline" -ForegroundColor Gray
    
} else {
    Write-Host "`n? Installer not found!" -ForegroundColor Red
}

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
