# TestLlamaSetup_TargetMachine.ps1
# Simple test for target machine - NO BUILD REQUIRED

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Llama 11B Vision Setup Check" -ForegroundColor Cyan
Write-Host "  Target Machine Version" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$allGood = $true

# 1. Check Python
Write-Host "1. Checking Python..." -ForegroundColor Yellow
try {
    $pythonVersion = & python --version 2>&1
    if ($pythonVersion -match "Python (\d+\.\d+)") {
        Write-Host "   ? Python installed: $pythonVersion" -ForegroundColor Green
    } else {
        Write-Host "   ? Python not found!" -ForegroundColor Red
        $allGood = $false
    }
} catch {
    Write-Host "   ? Python not found! Install Python 3.10+" -ForegroundColor Red
    $allGood = $false
}

# 2. Check Python packages
Write-Host "`n2. Checking Python packages..." -ForegroundColor Yellow
$requiredPackages = @{
    "torch" = "torch"
    "transformers" = "transformers"
    "Pillow" = "PIL"  # Note: pip package is Pillow, import name is PIL
}

foreach ($pkg in $requiredPackages.Keys) {
    try {
        $installed = & pip show $pkg 2>$null
        if ($installed) {
            $version = $installed | Select-String "Version:" | ForEach-Object { $_.ToString().Split(":")[1].Trim() }
            Write-Host "   ? $pkg ($version)" -ForegroundColor Green
        } else {
            Write-Host "   ? $pkg not installed" -ForegroundColor Red
            Write-Host "      Run: pip install $pkg" -ForegroundColor Gray
            $allGood = $false
        }
    } catch {
        Write-Host "   ? $pkg not installed" -ForegroundColor Red
        $allGood = $false
    }
}

# Verify Pillow can be imported as PIL
Write-Host "`n3. Verifying Pillow (PIL) import..." -ForegroundColor Yellow
try {
    $testImport = & python -c "import PIL; print('OK')" 2>&1
    if ($testImport -match "OK") {
        Write-Host "   ? PIL (Pillow) can be imported" -ForegroundColor Green
    } else {
        Write-Host "   ? PIL import failed" -ForegroundColor Red
        Write-Host "      Try: pip install --upgrade Pillow" -ForegroundColor Gray
        $allGood = $false
    }
} catch {
    Write-Host "   ? PIL import failed" -ForegroundColor Red
    $allGood = $false
}

# 4. Check model location
Write-Host "`n4. Checking model location..." -ForegroundColor Yellow
$modelPath = "C:\llama\LlamaModel"
if (Test-Path "$modelPath\config.json") {
    Write-Host "   ? Model found at: $modelPath" -ForegroundColor Green
    
    # Count model files
    $modelFiles = Get-ChildItem "$modelPath\*.safetensors" -ErrorAction SilentlyContinue
    Write-Host "   ? Model files: $($modelFiles.Count)" -ForegroundColor Green
    
    if ($modelFiles.Count -lt 5) {
        Write-Host "   ? Warning: Expected 5 .safetensors files, found $($modelFiles.Count)" -ForegroundColor Yellow
        Write-Host "      Model may be incomplete" -ForegroundColor Gray
        $allGood = $false
    }
    
    # Check model size
    $totalSize = ($modelFiles | Measure-Object -Property Length -Sum).Sum / 1GB
    Write-Host "   ? Total model size: $([math]::Round($totalSize, 2)) GB" -ForegroundColor Green
    
} else {
    Write-Host "   ? Model not found at: $modelPath" -ForegroundColor Red
    Write-Host "      Copy model to this location" -ForegroundColor Gray
    $allGood = $false
}

# 5. Check if ItemManager is installed
Write-Host "`n5. Checking ItemManager installation..." -ForegroundColor Yellow

# Check common installation locations
$installLocations = @(
    "$env:LOCALAPPDATA\ItemManager",
    "$env:ProgramFiles\ItemManager",
    "${env:ProgramFiles(x86)}\ItemManager"
)

$foundInstall = $false
foreach ($location in $installLocations) {
    if (Test-Path "$location\ItemManager.exe") {
        Write-Host "   ? ItemManager found at: $location" -ForegroundColor Green
        $foundInstall = $true
        
        # Check for extract_text.py
        if (Test-Path "$location\extract_text.py") {
            Write-Host "   ? extract_text.py present" -ForegroundColor Green
        } else {
            Write-Host "   ? extract_text.py missing" -ForegroundColor Yellow
            Write-Host "      Reinstall ItemManager" -ForegroundColor Gray
            $allGood = $false
        }
        break
    }
}

if (-not $foundInstall) {
    Write-Host "   ? ItemManager not found in standard locations" -ForegroundColor Yellow
    Write-Host "      Install ItemManager before testing" -ForegroundColor Gray
}

# 6. Test Python script execution (if model exists)
if (Test-Path "$modelPath\config.json") {
    Write-Host "`n6. Testing Python environment..." -ForegroundColor Yellow
    
    # Create simple test script
    $testScript = @"
import sys
try:
    from PIL import Image
    import torch
    from transformers import AutoProcessor
    print("OK")
except Exception as e:
    print(f"ERROR: {e}")
    sys.exit(1)
"@
    
    $testScript | Out-File -FilePath "$env:TEMP\test_llama_imports.py" -Encoding UTF8
    
    try {
        $result = & python "$env:TEMP\test_llama_imports.py" 2>&1
        if ($result -match "OK") {
            Write-Host "   ? All Python modules can be imported" -ForegroundColor Green
        } else {
            Write-Host "   ? Python import test failed: $result" -ForegroundColor Red
            $allGood = $false
        }
    } catch {
        Write-Host "   ? Python import test failed" -ForegroundColor Red
        $allGood = $false
    } finally {
        Remove-Item "$env:TEMP\test_llama_imports.py" -ErrorAction SilentlyContinue
    }
}

# Summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Test Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

if ($allGood) {
    Write-Host "`n? All checks passed!" -ForegroundColor Green
    Write-Host "? Your system is ready for Llama 11B Vision OCR" -ForegroundColor Green
    Write-Host "`nNext steps:" -ForegroundColor Yellow
    Write-Host "  1. Open ItemManager" -ForegroundColor Gray
    Write-Host "  2. Check dropdown shows: 'Llama 11B Vision - Available'" -ForegroundColor Gray
    Write-Host "  3. Try OCR scan" -ForegroundColor Gray
} else {
    Write-Host "`n? Some checks failed" -ForegroundColor Yellow
    Write-Host "Review the errors above and fix before using Llama OCR" -ForegroundColor Gray
    Write-Host "`nCommon fixes:" -ForegroundColor Yellow
    Write-Host "  • Install missing Python packages: pip install torch transformers Pillow" -ForegroundColor Gray
    Write-Host "  • Copy model to: C:\llama\LlamaModel\" -ForegroundColor Gray
    Write-Host "  • Reinstall ItemManager if extract_text.py is missing" -ForegroundColor Gray
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
