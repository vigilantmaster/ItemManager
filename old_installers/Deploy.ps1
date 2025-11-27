# ItemManager Deployment Script
# Run this on the target computer after extracting the package

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Item Manager Deployment Script" -ForegroundColor Cyan
Write-Host "============================================`n" -ForegroundColor Cyan

# Get target user's Pictures folder
$targetPath = [Environment]::GetFolderPath("MyPictures")
$itemManagerPath = Join-Path $targetPath "Item manager"

Write-Host "Target location: " -NoNewline
Write-Host "$itemManagerPath`n" -ForegroundColor Yellow

# Check if data already exists
if (Test-Path $itemManagerPath) {
    Write-Host "??  Data folder already exists!`n" -ForegroundColor Yellow
    $response = Read-Host "Do you want to overwrite? (y/n)"
    if ($response -ne 'y') {
        Write-Host "`nDeployment cancelled." -ForegroundColor Red
      Pause
 exit
    }
    
    # Backup existing data
    $timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $backupPath = "$itemManagerPath`_backup_$timestamp"
    Write-Host "`nBacking up existing data..." -ForegroundColor Yellow
    Write-Host "Backup location: $backupPath" -ForegroundColor Gray
    Copy-Item -Path $itemManagerPath -Destination $backupPath -Recurse
    Write-Host "? Backup complete`n" -ForegroundColor Green
}

# Copy data folder
Write-Host "Copying data files..." -ForegroundColor Cyan
if (Test-Path ".\Data") {
    New-Item -Path $itemManagerPath -ItemType Directory -Force | Out-Null
    Copy-Item -Path ".\Data\*" -Destination $itemManagerPath -Recurse -Force
    Write-Host "? Data files copied successfully`n" -ForegroundColor Green
} else {
    Write-Host "? ERROR: Data folder not found!`n" -ForegroundColor Red
    Write-Host "Make sure you copied the Data folder from the source computer." -ForegroundColor Red
  Write-Host "Expected location: .\Data\`n"
    Pause
    exit
}

# Verify critical files
Write-Host "Verifying installation..." -ForegroundColor Cyan
$excelFile = Join-Path $itemManagerPath "Inventory.xlsx"
$imagesFolder = Join-Path $itemManagerPath "Images"
$allGood = $true

if (Test-Path $excelFile) {
    Write-Host "? Excel database found" -ForegroundColor Green
} else {
    Write-Host "? Excel database NOT found" -ForegroundColor Red
    $allGood = $false
}

if (Test-Path $imagesFolder) {
    $imageCount = (Get-ChildItem -Path $imagesFolder -Recurse -File -ErrorAction SilentlyContinue).Count
    Write-Host "? Images folder found ($imageCount images)" -ForegroundColor Green
} else {
    Write-Host "? Images folder NOT found" -ForegroundColor Red
    $allGood = $false
}

Write-Host ""

if ($allGood) {
    Write-Host "============================================" -ForegroundColor Green
    Write-Host "  Deployment Complete! ?" -ForegroundColor Green
    Write-Host "============================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "You can now run ItemManager.exe" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Data location:" -ForegroundColor Gray
  Write-Host "  $itemManagerPath" -ForegroundColor Gray
} else {
    Write-Host "============================================" -ForegroundColor Red
    Write-Host "  Deployment Incomplete!" -ForegroundColor Red
    Write-Host "============================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Some files are missing. Please check and try again." -ForegroundColor Red
}

Write-Host ""
Pause
