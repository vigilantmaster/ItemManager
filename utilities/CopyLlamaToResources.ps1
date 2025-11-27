# CopyLlamaToResources.ps1
# Copy complete model from HF cache to ItemManager\Resources\LlamaModel

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Copy Llama Model to Resources" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$source = "C:\Users\vigil\.cache\huggingface\hub\models--meta-llama--Llama-3.2-11B-Vision-Instruct\snapshots\9eb2daaa8597bf192a8b0e73f848f3a102794df5"
$dest = "ItemManager\Resources\LlamaModel"

# Check source
if (-not (Test-Path $source)) {
    Write-Host "? Source not found in HuggingFace cache" -ForegroundColor Red
    Write-Host "  Expected: $source" -ForegroundColor Gray
    pause
    exit 1
}

Write-Host "? Source found in HuggingFace cache" -ForegroundColor Green

# Check if destination exists and has files
if (Test-Path $dest) {
    $existing = Get-ChildItem $dest -File -ErrorAction SilentlyContinue
    if ($existing) {
        Write-Host "`n? Destination already has $($existing.Count) files" -ForegroundColor Yellow
        $response = Read-Host "Delete existing files and copy fresh? (y/n)"
        if ($response -eq 'y') {
            Write-Host "Removing existing files..." -ForegroundColor Yellow
            Remove-Item "$dest\*" -Recurse -Force
        } else {
            Write-Host "Cancelled." -ForegroundColor Gray
            pause
            exit 0
        }
    }
}

# Create destination
Write-Host "`nCreating destination folder..." -ForegroundColor Yellow
New-Item -Path $dest -ItemType Directory -Force | Out-Null
Write-Host "? Created: $dest" -ForegroundColor Green

# Get all files from source
$files = Get-ChildItem $source -File
$total = $files.Count
$current = 0

Write-Host "`nCopying $total files..." -ForegroundColor Yellow
Write-Host "This will take several minutes (~20 GB)...`n" -ForegroundColor Gray

foreach ($file in $files) {
    $current++
    $percent = [math]::Round(($current / $total) * 100)
    
    # Show progress for large model files
    if ($file.Name -like "model-*.safetensors") {
        Write-Host "[$current/$total] Copying $($file.Name)..." -ForegroundColor Cyan
    }
    
    # Copy file (PowerShell automatically follows symlinks)
    try {
        $destFile = Join-Path $dest $file.Name
        Copy-Item $file.FullName -Destination $destFile -Force
        Write-Progress -Activity "Copying model to Resources" -Status "$percent% ($current/$total)" -PercentComplete $percent
    } catch {
        Write-Host "? Failed to copy $($file.Name): $_" -ForegroundColor Red
    }
}

Write-Progress -Activity "Copying model" -Completed

# Verify
Write-Host "`n" -NoNewline
Write-Host "========================================" -ForegroundColor Yellow
Write-Host "  Verifying Copy" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Yellow

$modelFiles = Get-ChildItem "$dest\model-*.safetensors" -ErrorAction SilentlyContinue

if ($modelFiles) {
    Write-Host "? Found $($modelFiles.Count) model files" -ForegroundColor Green
    
    # List them
    $modelFiles | Select-Object Name, @{N='Size (GB)';E={[math]::Round($_.Length/1GB,2)}} | Format-Table
    
    if ($modelFiles.Count -eq 5) {
        $totalSize = ($modelFiles | Measure-Object -Property Length -Sum).Sum / 1GB
        
        Write-Host "========================================" -ForegroundColor Green
        Write-Host "  ? SUCCESS! Model Complete!" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Green
        Write-Host "`nLocation: ItemManager\Resources\LlamaModel" -ForegroundColor Cyan
        Write-Host "Model files: $($modelFiles.Count)" -ForegroundColor Cyan
        Write-Host "Total size: ~$([math]::Round($totalSize, 2)) GB" -ForegroundColor Cyan
        
        Write-Host "`nNext steps:" -ForegroundColor Yellow
        Write-Host "  1. Test on dev machine:" -ForegroundColor Gray
        Write-Host "     .\utilities\TestLocalModel.ps1" -ForegroundColor Gray
        Write-Host "`n  2. Build new installer:" -ForegroundColor Gray
        Write-Host "     .\CreateSimpleNSISInstaller.ps1" -ForegroundColor Gray
        Write-Host "`n  3. The model will be included in the installer!" -ForegroundColor Gray
        Write-Host "     (Installer will be ~15-20 GB larger)" -ForegroundColor Gray
        
    } else {
        Write-Host "? Warning: Expected 5 files, found $($modelFiles.Count)" -ForegroundColor Yellow
        Write-Host "Model may be incomplete!" -ForegroundColor Yellow
    }
    
    # Check for required config files
    Write-Host "`nChecking config files..." -ForegroundColor Yellow
    $requiredFiles = @("config.json", "preprocessor_config.json", "tokenizer.json", "tokenizer_config.json")
    $missing = @()
    
    foreach ($file in $requiredFiles) {
        if (Test-Path (Join-Path $dest $file)) {
            Write-Host "  ? $file" -ForegroundColor Green
        } else {
            Write-Host "  ? $file missing" -ForegroundColor Red
            $missing += $file
        }
    }
    
    if ($missing.Count -eq 0) {
        Write-Host "`n? All required files present!" -ForegroundColor Green
    } else {
        Write-Host "`n? Missing files: $($missing -join ', ')" -ForegroundColor Yellow
    }
    
} else {
    Write-Host "? No model files found!" -ForegroundColor Red
    Write-Host "Copy may have failed." -ForegroundColor Gray
}

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
