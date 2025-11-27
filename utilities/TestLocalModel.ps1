# ========================================
#  Test Local Llama Model
# ========================================

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Test Local Llama Model" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$resourcesPath = "ItemManager\Resources\LlamaModel"
$testImagePath = "test_image.jpg"  # You can specify a test image

# Check if model exists
Write-Host "Checking for local model..." -ForegroundColor Cyan
if (-not (Test-Path $resourcesPath)) {
    Write-Host "  ? Model not found at: $resourcesPath" -ForegroundColor Red
    Write-Host "    Run: .\utilities\DownloadLlamaModel.ps1" -ForegroundColor Yellow
    exit 1
}

$modelFiles = Get-ChildItem -Path $resourcesPath -Recurse -File
if ($modelFiles.Count -eq 0) {
    Write-Host "  ? Model directory is empty" -ForegroundColor Red
    Write-Host "    Run: .\utilities\DownloadLlamaModel.ps1" -ForegroundColor Yellow
    exit 1
}

Write-Host "  ? Model found" -ForegroundColor Green
Write-Host "    Location: $resourcesPath" -ForegroundColor Gray
Write-Host "    Files: $($modelFiles.Count)" -ForegroundColor Gray
$totalSize = ($modelFiles | Measure-Object -Property Length -Sum).Sum / 1GB
Write-Host "    Size: $([math]::Round($totalSize, 2)) GB" -ForegroundColor Gray
Write-Host ""

# Create test script
Write-Host "Creating test script..." -ForegroundColor Cyan

$testScript = @"
import sys
import os
from PIL import Image
import torch
from transformers import AutoProcessor, MllamaForConditionalGeneration

# Configuration
model_path = r'$((Get-Item $resourcesPath).FullName)'
print(f'Loading model from: {model_path}')
print('')

try:
    # Load processor
    print('Loading processor...')
    processor = AutoProcessor.from_pretrained(model_path, local_files_only=True)
    print('? Processor loaded')
    
    # Load model
    print('Loading model (this may take 30-60 seconds)...')
    model = MllamaForConditionalGeneration.from_pretrained(
        model_path,
        torch_dtype=torch.bfloat16,
        device_map='cpu',
        local_files_only=True
    )
    print('? Model loaded successfully!')
    print('')
    
    # Test with sample prompt (no image for basic test)
    print('Testing model inference...')
    print('(This is a basic test without image)')
    print('')
    
    messages = [
        {"role": "user", "content": [
            {"type": "text", "text": "Hello, can you confirm you're working?"}
        ]}
    ]
    
    input_text = processor.apply_chat_template(messages, add_generation_prompt=True)
    inputs = processor(text=input_text, return_tensors="pt")
    
    print('Generating response...')
    output = model.generate(**inputs, max_new_tokens=50)
    response = processor.decode(output[0], skip_special_tokens=True)
    
    print('')
    print('Model Response:')
    print('-' * 50)
    print(response)
    print('-' * 50)
    print('')
    print('SUCCESS! Model is working correctly!')
    print('')
    
except Exception as e:
    print(f'ERROR: {e}')
    import traceback
    traceback.print_exc()
    sys.exit(1)
"@

$tempScript = "temp_test_model.py"
Set-Content -Path $tempScript -Value $testScript

try {
    Write-Host "Running model test..." -ForegroundColor Cyan
    Write-Host ""
    
    python $tempScript
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Green
        Write-Host "  ? Model Test Successful!" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Green
        Write-Host ""
        
        Write-Host "Next Steps:" -ForegroundColor Yellow
        Write-Host "  1. Configure app to use local model" -ForegroundColor Gray
        Write-Host "  2. Update extract_text.py with local path" -ForegroundColor Gray
        Write-Host "  3. Build application and test OCR" -ForegroundColor Gray
        Write-Host ""
        Write-Host "For offline device:" -ForegroundColor Yellow
        Write-Host "  1. Copy folder: $resourcesPath" -ForegroundColor Gray
        Write-Host "  2. Place in same location on offline device" -ForegroundColor Gray
        Write-Host "  3. Or update LLAMA_MODEL_PATH environment variable" -ForegroundColor Gray
        Write-Host ""
        
    } else {
        Write-Host ""
        Write-Host "? Model test failed!" -ForegroundColor Red
        Write-Host "  Check error messages above" -ForegroundColor Yellow
    }
    
} finally {
    # Cleanup
    if (Test-Path $tempScript) {
        Remove-Item $tempScript -Force
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
