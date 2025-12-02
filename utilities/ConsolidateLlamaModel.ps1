# ConsolidateLlamaModel.ps1
# Copies complete Llama model from HuggingFace cache to C:\llama\LlamaModel

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Consolidate Llama 11B Vision Model" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$sourcePath = "C:\Users\vigil\.cache\huggingface\hub\models--meta-llama--Llama-3.2-11B-Vision-Instruct\snapshots\9eb2daaa8597bf192a8b0e73f848f3a102794df5"
$destPath = "C:\llama\LlamaModel"

# Check source exists
if (-not (Test-Path $sourcePath)) {
    Write-Host "? Source model not found in HuggingFace cache!" -ForegroundColor Red
    Write-Host "  Expected: $sourcePath" -ForegroundColor Gray
    Write-Host "`nPress any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

Write-Host "1. Checking source model..." -ForegroundColor Yellow
$sourceFiles = Get-ChildItem $sourcePath -File
Write-Host "   ? Found $($sourceFiles.Count) files in cache" -ForegroundColor Green

# Check for the 5 model files via symlinks
$modelFiles = Get-ChildItem "$sourcePath\model-*.safetensors"
Write-Host "   ? Found $($modelFiles.Count) model files (symlinks)" -ForegroundColor Green

# Calculate total size by following symlinks to blobs
Write-Host "`n2. Calculating actual model size..." -ForegroundColor Yellow
$totalSize = 0
foreach ($file in $modelFiles) {
    # Get the target of the symlink
    $target = $file.Target
    if ($target) {
        # Resolve relative path
        $blobPath = Join-Path (Split-Path $file.FullName) $target
        if (Test-Path $blobPath) {
            $blobSize = (Get-Item $blobPath).Length
            $totalSize += $blobSize
            $sizeGB = [math]::Round($blobSize / 1GB, 2)
            Write-Host "   ? $($file.Name): $sizeGB GB" -ForegroundColor Green
        }
    }
}
$totalGB = [math]::Round($totalSize / 1GB, 2)
Write-Host "   ? Total model size: $totalGB GB" -ForegroundColor Green

# Check disk space
Write-Host "`n3. Checking disk space..." -ForegroundColor Yellow
$drive = (Split-Path $destPath -Qualifier)
$freeSpace = (Get-PSDrive $drive.TrimEnd(':')).Free / 1GB
Write-Host "   ? Free space on ${drive}: $([math]::Round($freeSpace, 2)) GB" -ForegroundColor Green

if ($freeSpace -lt $totalGB) {
    Write-Host "   ? Not enough disk space!" -ForegroundColor Red
    Write-Host "     Need: $totalGB GB" -ForegroundColor Gray
    Write-Host "     Have: $([math]::Round($freeSpace, 2)) GB" -ForegroundColor Gray
    Write-Host "`nPress any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# Create destination
Write-Host "`n4. Creating destination folder..." -ForegroundColor Yellow
if (Test-Path $destPath) {
    Write-Host "   ? Destination already exists: $destPath" -ForegroundColor Yellow
    $response = Read-Host "   Overwrite? (y/n)"
    if ($response -ne 'y') {
        Write-Host "   Cancelled." -ForegroundColor Gray
        Write-Host "`nPress any key to exit..."
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        exit 0
    }
    Remove-Item $destPath -Recurse -Force
}

New-Item -Path $destPath -ItemType Directory -Force | Out-Null
Write-Host "   ? Created: $destPath" -ForegroundColor Green

# Copy files
Write-Host "`n5. Copying model files..." -ForegroundColor Yellow
Write-Host "   This will take a few minutes (~20 GB)..." -ForegroundColor Gray

try {
    # Copy all files, which will automatically follow symlinks
    $count = 0
    foreach ($file in $sourceFiles) {
        $count++
        $destFile = Join-Path $destPath $file.Name
        
        # Show progress for model files
        if ($file.Name -like "model-*.safetensors") {
            Write-Host "   Copying $($file.Name)..." -ForegroundColor Cyan
        }
        
        Copy-Item $file.FullName -Destination $destFile -Force
        
        # Progress
        $percent = [math]::Round(($count / $sourceFiles.Count) * 100)
        Write-Progress -Activity "Copying model files" -Status "$percent% Complete" -PercentComplete $percent
    }
    
    Write-Progress -Activity "Copying model files" -Completed
    Write-Host "   ? All files copied successfully!" -ForegroundColor Green
    
} catch {
    Write-Host "   ? Error copying files: $_" -ForegroundColor Red
    Write-Host "`nPress any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# Verify destination
Write-Host "`n6. Verifying copied files..." -ForegroundColor Yellow
$destFiles = Get-ChildItem $destPath -File
Write-Host "   ? Total files: $($destFiles.Count)" -ForegroundColor Green

$destModelFiles = Get-ChildItem "$destPath\model-*.safetensors"
Write-Host "   ? Model files: $($destModelFiles.Count)" -ForegroundColor Green

if ($destModelFiles.Count -ne 5) {
    Write-Host "   ? Warning: Expected 5 model files, found $($destModelFiles.Count)" -ForegroundColor Yellow
}

# Verify config.json exists
if (Test-Path "$destPath\config.json") {
    Write-Host "   ? config.json present" -ForegroundColor Green
} else {
    Write-Host "   ? config.json missing!" -ForegroundColor Red
}

# Calculate final size
$finalSize = ($destFiles | Measure-Object -Property Length -Sum).Sum / 1GB
Write-Host "   ? Total size: $([math]::Round($finalSize, 2)) GB" -ForegroundColor Green

# Summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  ? Model Consolidation Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Model location: $destPath" -ForegroundColor Cyan
Write-Host "Files: $($destFiles.Count)" -ForegroundColor Cyan
Write-Host "Size: $([math]::Round($finalSize, 2)) GB" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Copy to target machine: $destPath" -ForegroundColor Gray
Write-Host "  2. On target: Place at C:\llama\LlamaModel\" -ForegroundColor Gray
Write-Host "  3. Run TestLlamaSetup_TargetMachine.ps1" -ForegroundColor Gray
Write-Host "  4. Test ItemManager OCR" -ForegroundColor Gray
Write-Host ""
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
