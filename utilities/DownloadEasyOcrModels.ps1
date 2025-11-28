# DownloadEasyOcrModels.ps1
# Downloads EasyOCR models to Resources folder for inclusion in installer

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Download EasyOCR Models" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$resourcesPath = "ItemManager\Resources\EasyOCR"
$modelsPath = "$resourcesPath\model"

# Check if Python and easyocr are installed
Write-Host "Checking Python and EasyOCR..." -ForegroundColor Yellow

try {
    $pythonVersion = python --version 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "? Python not found!" -ForegroundColor Red
        Write-Host "  Install Python from: https://www.python.org/downloads/" -ForegroundColor Gray
        pause
        exit 1
    }
    Write-Host "? Python found: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "? Python not found!" -ForegroundColor Red
    Write-Host "  Install Python from: https://www.python.org/downloads/" -ForegroundColor Gray
    pause
    exit 1
}

# Check if easyocr is installed
$easyocrInstalled = python -c "import easyocr; print('ok')" 2>$null
if ($easyocrInstalled -ne "ok") {
    Write-Host "? EasyOCR not installed!" -ForegroundColor Red
    Write-Host "`nInstalling EasyOCR..." -ForegroundColor Yellow
    python -m pip install easyocr
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "? Failed to install EasyOCR!" -ForegroundColor Red
        pause
        exit 1
    }
    Write-Host "? EasyOCR installed" -ForegroundColor Green
} else {
    Write-Host "? EasyOCR already installed" -ForegroundColor Green
}

# Create Python script to download models
$pythonScript = @'
import easyocr
import os
import shutil

print("Initializing EasyOCR reader (this will download models)...")
print("Model size: ~100 MB")
print("This may take a few minutes...\n")

# Initialize reader for English (downloads models)
reader = easyocr.Reader(['en'], gpu=False)

print("\n? Models downloaded successfully!")

# Find where models were downloaded
import pathlib
home = pathlib.Path.home()
easyocr_path = home / '.EasyOCR'
model_path = easyocr_path / 'model'

if model_path.exists():
    print(f"\nModels located at: {model_path}")
    
    # List downloaded models
    models = list(model_path.glob('*'))
    print(f"\nDownloaded files ({len(models)}):")
    total_size = 0
    for model in models:
        if model.is_file():
            size_mb = model.stat().st_size / (1024 * 1024)
            total_size += size_mb
            print(f"  • {model.name}: {size_mb:.2f} MB")
    
    print(f"\nTotal size: {total_size:.2f} MB")
    print(f"\nModel path: {model_path}")
else:
    print("\n? Could not find model directory")
'@

$tempPythonScript = [System.IO.Path]::GetTempFileName() + ".py"
$pythonScript | Out-File -FilePath $tempPythonScript -Encoding UTF8

Write-Host "`nDownloading EasyOCR models..." -ForegroundColor Yellow
Write-Host "This will download ~100 MB of data`n" -ForegroundColor Gray

# Run Python script
python $tempPythonScript

if ($LASTEXITCODE -ne 0) {
    Write-Host "`n? Failed to download models!" -ForegroundColor Red
    Remove-Item $tempPythonScript -Force
    pause
    exit 1
}

Remove-Item $tempPythonScript -Force

# Copy models to Resources folder
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Copying Models to Resources" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$easyOcrHome = "$env:USERPROFILE\.EasyOCR"
$sourceModelPath = "$easyOcrHome\model"

if (Test-Path $sourceModelPath) {
    # Create Resources directory structure
    New-Item -Path $modelsPath -ItemType Directory -Force | Out-Null
    
    Write-Host "Copying models from:" -ForegroundColor Yellow
    Write-Host "  $sourceModelPath" -ForegroundColor Gray
    Write-Host "`nTo:" -ForegroundColor Yellow
    Write-Host "  $modelsPath" -ForegroundColor Gray
    Write-Host ""
    
    # Copy all model files
    $modelFiles = Get-ChildItem $sourceModelPath -File -Recurse
    $copiedCount = 0
    
    foreach ($file in $modelFiles) {
        Copy-Item -Path $file.FullName -Destination $modelsPath -Force
        $copiedCount++
        Write-Host "  ? Copied: $($file.Name) ($([math]::Round($file.Length / 1MB, 2)) MB)" -ForegroundColor Green
    }
    
    # Also copy user_network directory if it exists
    $userNetworkPath = "$easyOcrHome\user_network"
    if (Test-Path $userNetworkPath) {
        $destUserNetworkPath = "$resourcesPath\user_network"
        New-Item -Path $destUserNetworkPath -ItemType Directory -Force | Out-Null
        Copy-Item -Path "$userNetworkPath\*" -Destination $destUserNetworkPath -Recurse -Force
        Write-Host "  ? Copied user_network files" -ForegroundColor Green
    }
    
    # Verify copy
    $copiedFiles = Get-ChildItem $modelsPath -File -Recurse
    $totalSize = [math]::Round(($copiedFiles | Measure-Object -Property Length -Sum).Sum / 1MB, 2)
    
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "  Models Copied Successfully!" -ForegroundColor Green
    Write-Host "========================================`n" -ForegroundColor Green
    
    Write-Host "Location: $modelsPath" -ForegroundColor Cyan
    Write-Host "Files: $($copiedFiles.Count)" -ForegroundColor Cyan
    Write-Host "Total size: $totalSize MB" -ForegroundColor Cyan
    
    Write-Host "`nThese models will be included in the installer." -ForegroundColor Yellow
    Write-Host "Users won't need to download them on first use!" -ForegroundColor Green
    
} else {
    Write-Host "`n? Could not find downloaded models!" -ForegroundColor Red
    Write-Host "  Expected location: $sourceModelPath" -ForegroundColor Gray
}

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
