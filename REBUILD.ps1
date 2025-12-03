# REBUILD SCRIPT - Run this AFTER closing Visual Studio

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Complete Clean Rebuild" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Step 1: Clean
Write-Host "Step 1: Cleaning build artifacts..." -ForegroundColor Yellow
Remove-Item "ItemManager\bin" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "ItemManager\obj" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item ".vs" -Recurse -Force -ErrorAction SilentlyContinue
Write-Host "? Clean complete`n" -ForegroundColor Green

# Step 2: Rebuild
Write-Host "Step 2: Rebuilding project..." -ForegroundColor Yellow
dotnet build ItemManager\ItemManager.csproj -c Debug --no-incremental
if ($LASTEXITCODE -eq 0) {
    Write-Host "? Build successful`n" -ForegroundColor Green
} else {
    Write-Host "? Build failed!`n" -ForegroundColor Red
    pause
    exit 1
}

# Step 3: Verify
Write-Host "Step 3: Verifying changes..." -ForegroundColor Yellow
$exe = Get-Item "ItemManager\bin\Debug\net8.0-windows\ItemManager.exe"
Write-Host "  EXE last modified: $($exe.LastWriteTime)" -ForegroundColor Cyan

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  ? Rebuild Complete!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "Now:" -ForegroundColor Yellow
Write-Host "  1. Open Visual Studio" -ForegroundColor White
Write-Host "  2. Press F5 to run" -ForegroundColor White
Write-Host "  3. Go to Submit Item tab" -ForegroundColor White
Write-Host "`nYou WILL see:" -ForegroundColor Yellow
Write-Host "  ? Crop controls on LEFT (below camera)" -ForegroundColor Green
Write-Host "  ? Image in BOTTOM RIGHT corner`n" -ForegroundColor Green

pause
