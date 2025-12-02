# CopyLlamaModelSimple.ps1
# Simple copy that follows symlinks automatically

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Copy Llama Model from HF Cache" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$source = "C:\Users\vigil\.cache\huggingface\hub\models--meta-llama--Llama-3.2-11B-Vision-Instruct\snapshots\9eb2daaa8597bf192a8b0e73f848f3a102794df5"
$dest = "C:\llama\LlamaModel"

# Check source
if (-not (Test-Path $source)) {
    Write-Host "? Source not found: $source" -ForegroundColor Red
    pause
    exit 1
}

Write-Host "? Source found" -ForegroundColor Green
Write-Host "  From: $source" -ForegroundColor Gray

# Create destination
Write-Host "`nCreating destination..." -ForegroundColor Yellow
New-Item -Path $dest -ItemType Directory -Force | Out-Null
Write-Host "? Created: $dest" -ForegroundColor Green

# Copy using robocopy (handles symlinks better)
Write-Host "`nCopying files (this will take a few minutes)..." -ForegroundColor Yellow
Write-Host "Copying ~20 GB of data..." -ForegroundColor Gray

robocopy "$source" "$dest" /E /COPYALL /R:3 /W:5 /MT:8

if ($LASTEXITCODE -le 7) {
    Write-Host "`n? Copy completed!" -ForegroundColor Green
} else {
    Write-Host "`n? Copy failed with code: $LASTEXITCODE" -ForegroundColor Red
    pause
    exit 1
}

# Verify
Write-Host "`nVerifying copied files..." -ForegroundColor Yellow
$modelFiles = Get-ChildItem "$dest\model-*.safetensors"
Write-Host "? Found $($modelFiles.Count) model files" -ForegroundColor Green

if ($modelFiles.Count -eq 5) {
    $totalSize = ($modelFiles | Measure-Object -Property Length -Sum).Sum / 1GB
    Write-Host "? Total size: $([math]::Round($totalSize, 2)) GB" -ForegroundColor Green
    
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "  ? SUCCESS! Model Ready!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "`nModel location: $dest" -ForegroundColor Cyan
    Write-Host "`nNext: Copy to target machine`n" -ForegroundColor Yellow
} else {
    Write-Host "? Warning: Expected 5 files, found $($modelFiles.Count)" -ForegroundColor Yellow
}

pause
