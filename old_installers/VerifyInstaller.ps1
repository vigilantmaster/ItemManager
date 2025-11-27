# Installer Verification Script
# Verifies ItemManager installer integrity

param(
    [Parameter(Mandatory=$false)]
    [string]$FilePath = "ItemManager_Setup_v1.0.0.exe"
)

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  INSTALLER VERIFICATION" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if file exists
if (-not (Test-Path $FilePath)) {
    Write-Host "? ERROR: File not found!" -ForegroundColor Red
    Write-Host "   Looking for: $FilePath" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Please provide the correct path:" -ForegroundColor White
    Write-Host "   .\VerifyInstaller.ps1 -FilePath `"C:\Path\To\ItemManager_Setup_v1.0.0.exe`"" -ForegroundColor Gray
    Write-Host ""
    exit 1
}

$file = Get-Item $FilePath

Write-Host "File Information:" -ForegroundColor White
Write-Host "  Name:     $($file.Name)" -ForegroundColor Gray
Write-Host "  Location: $($file.DirectoryName)" -ForegroundColor Gray
Write-Host "  Size:     $([math]::Round($file.Length/1MB, 2)) MB" -ForegroundColor Gray
Write-Host "  Bytes:    $($file.Length)" -ForegroundColor Gray
Write-Host ""

# Expected values
$expectedSize = 78613784
$expectedHash = "5DB86FB5A0DB90AB6B676C4A73281320"

$allPassed = $true

# Check 1: File Size
Write-Host "[1/3] Checking file size..." -ForegroundColor Cyan
if ($file.Length -eq $expectedSize) {
    Write-Host "      ? PASS - File size is correct" -ForegroundColor Green
} else {
    Write-Host "      ? FAIL - File size mismatch!" -ForegroundColor Red
    Write-Host "         Expected: $expectedSize bytes" -ForegroundColor Yellow
    Write-Host "         Got:      $($file.Length) bytes" -ForegroundColor Yellow
    $allPassed = $false
}
Write-Host ""

# Check 2: MD5 Hash
Write-Host "[2/3] Calculating MD5 hash..." -ForegroundColor Cyan
try {
    $hash = (Get-FileHash $FilePath -Algorithm MD5).Hash
    Write-Host "      Hash: $hash" -ForegroundColor Gray
    
    if ($hash -eq $expectedHash) {
        Write-Host "      ? PASS - Hash is correct" -ForegroundColor Green
    } else {
        Write-Host "      ? FAIL - Hash mismatch!" -ForegroundColor Red
        Write-Host "         Expected: $expectedHash" -ForegroundColor Yellow
        Write-Host "         Got:      $hash" -ForegroundColor Yellow
        $allPassed = $false
    }
} catch {
    Write-Host "      ? FAIL - Could not calculate hash" -ForegroundColor Red
    Write-Host "         Error: $($_.Exception.Message)" -ForegroundColor Yellow
    $allPassed = $false
}
Write-Host ""

# Check 3: File Header
Write-Host "[3/3] Checking file header..." -ForegroundColor Cyan
try {
    $bytes = [System.IO.File]::ReadAllBytes($FilePath)[0..1]
    $headerStr = [System.Text.Encoding]::ASCII.GetString($bytes)
    $headerHex = [BitConverter]::ToString($bytes)
    
    Write-Host "      Header: $headerStr ($headerHex)" -ForegroundColor Gray
    
    if ($headerStr -eq "MZ") {
        Write-Host "      ? PASS - Valid PE executable header" -ForegroundColor Green
    } else {
        Write-Host "      ? FAIL - Invalid header!" -ForegroundColor Red
        Write-Host "         Expected: MZ (4D-5A)" -ForegroundColor Yellow
        Write-Host "         Got:      $headerStr ($headerHex)" -ForegroundColor Yellow
        $allPassed = $false
    }
} catch {
    Write-Host "      ? FAIL - Could not read file header" -ForegroundColor Red
    Write-Host "         Error: $($_.Exception.Message)" -ForegroundColor Yellow
    $allPassed = $false
}
Write-Host ""

# Final result
Write-Host "========================================" -ForegroundColor Cyan
if ($allPassed) {
    Write-Host "  ? ALL CHECKS PASSED!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "The installer is VALID and ready to use." -ForegroundColor Green
    Write-Host ""
    Write-Host "You can now run the installer:" -ForegroundColor White
    Write-Host "  Start-Process `"$FilePath`"" -ForegroundColor Gray
    Write-Host ""
    exit 0
} else {
    Write-Host "  ? VERIFICATION FAILED!" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "The installer file is CORRUPTED or INVALID." -ForegroundColor Red
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor White
    Write-Host "  1. Delete this corrupted file" -ForegroundColor Yellow
    Write-Host "  2. Transfer the installer again" -ForegroundColor Yellow
    Write-Host "  3. Use USB drive for most reliable transfer" -ForegroundColor Yellow
    Write-Host "  4. Compress to ZIP before transferring" -ForegroundColor Yellow
    Write-Host "  5. Run this verification script again" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "See: INSTALLER_TRANSFER_CORRUPTION_FIX.md for details" -ForegroundColor Cyan
    Write-Host ""
    exit 1
}
