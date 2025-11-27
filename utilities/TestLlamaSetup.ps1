# ========================================
#  Test Llama Model Setup Before Installer
# ========================================

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Llama 11B Model Pre-Installer Test" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$testsPassed = 0
$testsFailed = 0

# Test 1: Check HuggingFace Authentication
Write-Host "Test 1: HuggingFace Authentication" -ForegroundColor Yellow
Write-Host "--------------------------------------" -ForegroundColor Gray
try {
    $result = python -c "from huggingface_hub import get_token; token = get_token(); print('OK' if token else 'NONE')" 2>&1
    if ($result -match "OK") {
        Write-Host "  ? HuggingFace authenticated" -ForegroundColor Green
        $testsPassed++
    } else {
        Write-Host "  ? Not authenticated" -ForegroundColor Red
        Write-Host "  ? Run: python python\HuggingFaceLogin.py" -ForegroundColor Yellow
        $testsFailed++
    }
} catch {
    Write-Host "  ? Error checking authentication" -ForegroundColor Red
    $testsFailed++
}
Write-Host ""

# Test 2: Check Python and Dependencies
Write-Host "Test 2: Python Dependencies" -ForegroundColor Yellow
Write-Host "--------------------------------------" -ForegroundColor Gray
$requiredPackages = @("torch", "transformers", "pillow", "huggingface_hub", "bitsandbytes")
foreach ($package in $requiredPackages) {
    $result = python -c "import $package; print('OK')" 2>&1
    if ($result -match "OK") {
        Write-Host "  ? $package installed" -ForegroundColor Green
        $testsPassed++
    } else {
        Write-Host "  ? $package missing" -ForegroundColor Red
        Write-Host "  ? Run: pip install $package" -ForegroundColor Yellow
        $testsFailed++
    }
}
Write-Host ""

# Test 3: Check Model Cache
Write-Host "Test 3: Model Cache Status" -ForegroundColor Yellow
Write-Host "--------------------------------------" -ForegroundColor Gray
$cacheDir = "$env:USERPROFILE\.cache\huggingface\hub"
$modelDir = Get-ChildItem -Path $cacheDir -Filter "models--meta-llama--Llama-3.2-11B-Vision*" -Directory -ErrorAction SilentlyContinue | Select-Object -First 1

if ($modelDir) {
    Write-Host "  ? Model cached at:" -ForegroundColor Green
    Write-Host "    $($modelDir.FullName)" -ForegroundColor Gray
    
    $size = (Get-ChildItem -Path $modelDir.FullName -Recurse | Measure-Object -Property Length -Sum).Sum / 1GB
    Write-Host "    Size: $([math]::Round($size, 2)) GB" -ForegroundColor Gray
    $testsPassed++
} else {
    Write-Host "  ? Model not cached" -ForegroundColor Yellow
    Write-Host "    Will download on first scan (~8GB, 10-20 minutes)" -ForegroundColor Gray
    Write-Host "    Location: $cacheDir" -ForegroundColor Gray
}
Write-Host ""

# Test 4: Check Python Script Location
Write-Host "Test 4: Python OCR Script" -ForegroundColor Yellow
Write-Host "--------------------------------------" -ForegroundColor Gray
$scriptPath = "python\extract_text.py"
if (Test-Path $scriptPath) {
    Write-Host "  ? extract_text.py found" -ForegroundColor Green
    Write-Host "    Location: $scriptPath" -ForegroundColor Gray
    $testsPassed++
} else {
    Write-Host "  ? extract_text.py missing" -ForegroundColor Red
    Write-Host "    Expected: $scriptPath" -ForegroundColor Gray
    $testsFailed++
}
Write-Host ""

# Test 5: Build Application
Write-Host "Test 5: Build Application" -ForegroundColor Yellow
Write-Host "--------------------------------------" -ForegroundColor Gray
Write-Host "  Building ItemManager..." -ForegroundColor Gray
dotnet build ItemManager\ItemManager.csproj -c Release -v quiet
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ? Build successful" -ForegroundColor Green
    $testsPassed++
} else {
    Write-Host "  ? Build failed" -ForegroundColor Red
    $testsFailed++
}
Write-Host ""

# Test 6: Check Build Output
Write-Host "Test 6: Build Output Files" -ForegroundColor Yellow
Write-Host "--------------------------------------" -ForegroundColor Gray
$outputDir = "ItemManager\bin\Release\net8.0-windows"
$exePath = "$outputDir\ItemManager.exe"
$pyScriptPath = "$outputDir\extract_text.py"

if (Test-Path $exePath) {
    Write-Host "  ? ItemManager.exe built" -ForegroundColor Green
    $testsPassed++
} else {
    Write-Host "  ? ItemManager.exe missing" -ForegroundColor Red
    $testsFailed++
}

if (Test-Path $pyScriptPath) {
    Write-Host "  ? extract_text.py copied to output" -ForegroundColor Green
    $testsPassed++
} else {
    Write-Host "  ? extract_text.py not in output" -ForegroundColor Red
    $testsFailed++
}
Write-Host ""

# Summary
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Test Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Tests Passed: $testsPassed" -ForegroundColor Green
Write-Host "  Tests Failed: $testsFailed" -ForegroundColor $(if ($testsFailed -eq 0) { "Green" } else { "Red" })
Write-Host ""

if ($testsFailed -eq 0) {
    Write-Host "? All tests passed! Ready to build installer." -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "  1. Test the application: .\ItemManager\bin\Release\net8.0-windows\ItemManager.exe" -ForegroundColor Gray
    Write-Host "  2. Try OCR scan to verify model download" -ForegroundColor Gray
    Write-Host "  3. Build installer: .\CreateSimpleNSISInstaller.ps1" -ForegroundColor Gray
} else {
    Write-Host "? Some tests failed. Fix issues before building installer." -ForegroundColor Red
    Write-Host ""
    Write-Host "Common fixes:" -ForegroundColor Yellow
    Write-Host "  • Not authenticated: python python\HuggingFaceLogin.py" -ForegroundColor Gray
    Write-Host "  • Missing packages: pip install torch transformers pillow huggingface_hub bitsandbytes" -ForegroundColor Gray
    Write-Host "  • Build failed: Check error messages above" -ForegroundColor Gray
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
