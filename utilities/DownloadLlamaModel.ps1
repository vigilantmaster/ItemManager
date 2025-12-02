# ========================================
#  Download Llama 11B Model to Resources
# ========================================

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Download Llama 11B Vision Model" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Configuration
$resourcesPath = "ItemManager\Resources\LlamaModel"
$modelName = "meta-llama/Llama-3.2-11B-Vision-Instruct"

Write-Host "This script will:" -ForegroundColor Yellow
Write-Host "  1. Download Llama 3.2 11B Vision model (~8GB)" -ForegroundColor Gray
Write-Host "  2. Save to: $resourcesPath" -ForegroundColor Gray
Write-Host "  3. Configure app to use local model" -ForegroundColor Gray
Write-Host "  4. Test OCR functionality" -ForegroundColor Gray
Write-Host ""

# Create Resources directory
Write-Host "Creating Resources directory..." -ForegroundColor Cyan
if (-not (Test-Path $resourcesPath)) {
    New-Item -Path $resourcesPath -ItemType Directory -Force | Out-Null
    Write-Host "  ? Created: $resourcesPath" -ForegroundColor Green
} else {
    Write-Host "  ? Directory exists: $resourcesPath" -ForegroundColor Green
}
Write-Host ""

# Check Python and dependencies
Write-Host "Checking Python environment..." -ForegroundColor Cyan
try {
    $pythonVersion = python --version 2>&1
    Write-Host "  ? Python: $pythonVersion" -ForegroundColor Green
    
    $packages = @("torch", "transformers", "huggingface_hub")
    foreach ($package in $packages) {
        $result = python -c "import $package; print('OK')" 2>&1
        if ($result -match "OK") {
            Write-Host "  ? $package installed" -ForegroundColor Green
        } else {
            Write-Host "  ? $package missing" -ForegroundColor Red
            Write-Host "    Install with: pip install $package" -ForegroundColor Yellow
            exit 1
        }
    }
} catch {
    Write-Host "  ? Python not found or not configured" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Check HuggingFace authentication
Write-Host "Checking HuggingFace authentication..." -ForegroundColor Cyan
$authResult = python -c "from huggingface_hub import get_token; token = get_token(); print('OK' if token else 'NONE')" 2>&1
if ($authResult -match "OK") {
    Write-Host "  ? HuggingFace authenticated" -ForegroundColor Green
} else {
    Write-Host "  ? Not authenticated with HuggingFace" -ForegroundColor Red
    Write-Host "    Run: python python\HuggingFaceLogin.py" -ForegroundColor Yellow
    exit 1
}
Write-Host ""

# Download model
Write-Host "Downloading Llama 11B Vision model..." -ForegroundColor Cyan
Write-Host "  Model: $modelName" -ForegroundColor Gray
Write-Host "  Target: $resourcesPath" -ForegroundColor Gray
Write-Host ""
Write-Host "  This will take 10-20 minutes (~8GB download)" -ForegroundColor Yellow
Write-Host "  Please be patient..." -ForegroundColor Yellow
Write-Host ""

# Create download script
$downloadScript = @"
import os
from transformers import AutoProcessor, MllamaForConditionalGeneration
import torch

model_name = '$modelName'
save_path = r'$((Get-Item $resourcesPath).FullName)'

print(f'Downloading model: {model_name}')
print(f'Saving to: {save_path}')
print('')

try:
    # Download processor
    print('Downloading processor...')
    processor = AutoProcessor.from_pretrained(model_name)
    processor.save_pretrained(save_path)
    print('? Processor downloaded')
    
    # Download model (this takes time)
    print('')
    print('Downloading model (this will take 10-20 minutes)...')
    print('Progress may appear frozen - this is normal for large models')
    print('')
    
    model = MllamaForConditionalGeneration.from_pretrained(
        model_name,
        torch_dtype=torch.bfloat16,
        device_map='cpu'
    )
    model.save_pretrained(save_path)
    print('')
    print('? Model downloaded successfully!')
    
    # Check size
    import os
    total_size = 0
    for dirpath, dirnames, filenames in os.walk(save_path):
        for f in filenames:
            fp = os.path.join(dirpath, f)
            total_size += os.path.getsize(fp)
    
    size_gb = total_size / (1024**3)
    print(f'? Total size: {size_gb:.2f} GB')
    print('')
    print('SUCCESS!')
    
except Exception as e:
    print(f'ERROR: {e}')
    exit(1)
"@

$tempScript = "temp_download_model.py"
Set-Content -Path $tempScript -Value $downloadScript

try {
    # Run download
    python $tempScript
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Green
        Write-Host "  ? Model Downloaded Successfully!" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Green
        Write-Host ""
        
        # Check what was downloaded
        $modelFiles = Get-ChildItem -Path $resourcesPath -Recurse -File
        $totalSize = ($modelFiles | Measure-Object -Property Length -Sum).Sum / 1GB
        
        Write-Host "Model Details:" -ForegroundColor Yellow
        Write-Host "  Location: $resourcesPath" -ForegroundColor Gray
        Write-Host "  Files: $($modelFiles.Count)" -ForegroundColor Gray
        Write-Host "  Size: $([math]::Round($totalSize, 2)) GB" -ForegroundColor Gray
        Write-Host ""
        
        Write-Host "Next Steps:" -ForegroundColor Yellow
        Write-Host "  1. Test the model: .\utilities\TestLocalModel.ps1" -ForegroundColor Gray
        Write-Host "  2. Update app config to use local model" -ForegroundColor Gray
        Write-Host "  3. Build and test application" -ForegroundColor Gray
        Write-Host ""
        
    } else {
        Write-Host "? Download failed!" -ForegroundColor Red
        Write-Host "  Check error messages above" -ForegroundColor Yellow
    }
    
} finally {
    # Cleanup temp script
    if (Test-Path $tempScript) {
        Remove-Item $tempScript -Force
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
