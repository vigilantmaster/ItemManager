# CopyLlamaModelPowerShell.ps1
# Copy using PowerShell (no admin needed)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Copy Llama Model from HF Cache" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$source = "C:\Users\vigil\.cache\huggingface\hub\models--meta-llama--Llama-3.2-11B-Vision-Instruct\snapshots\9eb2daaa8597bf192a8b0e73f848f3a102794df5"
$dest = "C:\llama\LlamaModel"

# Check source
if (-not (Test-Path $source)) {
    Write-Host "? Source not found" -ForegroundColor Red
    pause
    exit 1
}

Write-Host "? Source found" -ForegroundColor Green

# Create destination
Write-Host "Creating destination..." -ForegroundColor Yellow
New-Item -Path $dest -ItemType Directory -Force | Out-Null
Write-Host "? Created: $dest`n" -ForegroundColor Green

# Get all files
$files = Get-ChildItem $source -File
$total = $files.Count
$current = 0

Write-Host "Copying $total files..." -ForegroundColor Yellow
Write-Host "This will take several minutes for ~20 GB...`n" -ForegroundColor Gray

foreach ($file in $files) {
    $current++
    $percent = [math]::Round(($current / $total) * 100)
    
    # Show progress for model files
    if ($file.Name -like "model-*.safetensors") {
        Write-Host "[$current/$total] Copying $($file.Name)..." -ForegroundColor Cyan
    }
    
    # Copy file (follows symlinks automatically)
    try {
        Copy-Item $file.FullName -Destination (Join-Path $dest $file.Name) -Force
        Write-Progress -Activity "Copying model" -Status "$percent% ($current/$total)" -PercentComplete $percent
    } catch {
        Write-Host "? Failed to copy $($file.Name): $_" -ForegroundColor Red
    }
}

Write-Progress -Activity "Copying model" -Completed

# Verify
Write-Host "`nVerifying..." -ForegroundColor Yellow
$modelFiles = Get-ChildItem "$dest\model-*.safetensors" -ErrorAction SilentlyContinue

if ($modelFiles) {
    Write-Host "? Found $($modelFiles.Count) model files" -ForegroundColor Green
    
    if ($modelFiles.Count -eq 5) {
        $totalSize = ($modelFiles | Measure-Object -Property Length -Sum).Sum / 1GB
        Write-Host "? Total size: $([math]::Round($totalSize, 2)) GB" -ForegroundColor Green
        
        Write-Host "`n========================================" -ForegroundColor Green
        Write-Host "  ? SUCCESS! Model Complete!" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Green
        Write-Host "`nLocation: C:\llama\LlamaModel" -ForegroundColor Cyan
        Write-Host "Files: $($modelFiles.Count) model files" -ForegroundColor Cyan
        Write-Host "Size: ~$([math]::Round($totalSize, 2)) GB" -ForegroundColor Cyan
        Write-Host "`nReady to copy to target machine!`n" -ForegroundColor Yellow
    } else {
        Write-Host "? Warning: Expected 5 files, found $($modelFiles.Count)" -ForegroundColor Yellow
        $modelFiles | Select-Object Name, @{N='Size (GB)';E={[math]::Round($_.Length/1GB,2)}} | Format-Table
    }
} else {
    Write-Host "? No model files found!" -ForegroundColor Red
}

pause
