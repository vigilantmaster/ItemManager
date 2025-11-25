# Creates a complete deployment package
# Run this on the SOURCE (development) computer

$ErrorActionPreference = "Stop"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  ItemManager Package Creator" -ForegroundColor Cyan
Write-Host "============================================`n" -ForegroundColor Cyan

# Paths
$projectRoot = $PSScriptRoot
$binPath = Join-Path $projectRoot "ItemManager\bin\Debug\net8.0-windows"
$dataPath = Join-Path ([Environment]::GetFolderPath("MyPictures")) "Item manager"
$packagePath = Join-Path $projectRoot "ItemManager_Package"

Write-Host "Source paths:" -ForegroundColor Yellow
Write-Host "  Application: $binPath"
Write-Host "  Data:      $dataPath`n"

# Verify source files exist
if (!(Test-Path $binPath)) {
    Write-Host "? ERROR: Application not built!" -ForegroundColor Red
    Write-Host "  Please build the project first (Ctrl+Shift+B in Visual Studio)`n"
    Pause
  exit
}

if (!(Test-Path $dataPath)) {
    Write-Host "? ERROR: Data folder not found!" -ForegroundColor Red
    Write-Host "  Expected: $dataPath"
    Write-Host "  Run the application once to create data folder.`n"
    Pause
    exit
}

# Check for Excel file
$excelFile = Join-Path $dataPath "Inventory.xlsx"
if (!(Test-Path $excelFile)) {
    Write-Host "??  WARNING: No Inventory.xlsx found!" -ForegroundColor Yellow
    Write-Host "  The package will contain an empty database.`n"
}

# Create package folder
Write-Host "Creating package..." -ForegroundColor Cyan
if (Test-Path $packagePath) {
    Remove-Item $packagePath -Recurse -Force
}
New-Item -Path $packagePath -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Data" -ItemType Directory -Force | Out-Null

# Copy application files
Write-Host "Copying application files..." -ForegroundColor Cyan
Copy-Item "$binPath\*" -Destination $packagePath -Recurse -Force -Exclude @("*.pdb", "*.xml")
Write-Host "? Application files copied" -ForegroundColor Green

# Copy data files
Write-Host "Copying data files..." -ForegroundColor Cyan
Copy-Item "$dataPath\*" -Destination "$packagePath\Data" -Recurse -Force
Write-Host "? Data files copied" -ForegroundColor Green

# Copy deployment scripts
Write-Host "Adding deployment scripts..." -ForegroundColor Cyan
$deployScript = @"
# ItemManager Deployment Script
# Run this on the target computer after extracting the package

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Item Manager Deployment Script" -ForegroundColor Cyan
Write-Host "============================================``n" -ForegroundColor Cyan

# Get target user's Pictures folder
`$targetPath = [Environment]::GetFolderPath("MyPictures")
`$itemManagerPath = Join-Path `$targetPath "Item manager"

Write-Host "Target location: " -NoNewline
Write-Host "`$itemManagerPath``n" -ForegroundColor Yellow

# Check if data already exists
if (Test-Path `$itemManagerPath) {
    Write-Host "??  Data folder already exists!``n" -ForegroundColor Yellow
    `$response = Read-Host "Do you want to overwrite? (y/n)"
    if (`$response -ne 'y') {
        Write-Host "``nDeployment cancelled." -ForegroundColor Red
  Pause
        exit
    }
    
    # Backup existing data
    `$timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    `$backupPath = "`$itemManagerPath``_backup_`$timestamp"
    Write-Host "``nBacking up existing data..." -ForegroundColor Yellow
    Copy-Item -Path `$itemManagerPath -Destination `$backupPath -Recurse
    Write-Host "? Backup complete``n" -ForegroundColor Green
}

# Copy data folder
Write-Host "Copying data files..." -ForegroundColor Cyan
if (Test-Path ".\Data") {
    New-Item -Path `$itemManagerPath -ItemType Directory -Force | Out-Null
    Copy-Item -Path ".\Data\*" -Destination `$itemManagerPath -Recurse -Force
    Write-Host "? Data files copied successfully``n" -ForegroundColor Green
} else {
    Write-Host "? ERROR: Data folder not found!``n" -ForegroundColor Red
    Pause
 exit
}

# Verify
`$excelFile = Join-Path `$itemManagerPath "Inventory.xlsx"
`$imagesFolder = Join-Path `$itemManagerPath "Images"

if ((Test-Path `$excelFile) -and (Test-Path `$imagesFolder)) {
    Write-Host "============================================" -ForegroundColor Green
    Write-Host "  Deployment Complete! ?" -ForegroundColor Green
    Write-Host "============================================``n" -ForegroundColor Green
    Write-Host "You can now run ItemManager.exe``n" -ForegroundColor Cyan
} else {
    Write-Host "??  WARNING: Some files may be missing!``n" -ForegroundColor Yellow
}

Pause
"@

$deployScript | Out-File -FilePath "$packagePath\Deploy.ps1" -Encoding UTF8

$deployBat = @"
@echo off
echo.
echo ============================================
echo   Item Manager Deployment
echo ============================================
echo.
pause

powershell.exe -ExecutionPolicy Bypass -File ".\Deploy.ps1"

pause
"@

$deployBat | Out-File -FilePath "$packagePath\Deploy.bat" -Encoding ASCII

# Create README
$readme = @"
ITEM MANAGER - DEPLOYMENT PACKAGE
==================================

CONTENTS:
---------
ItemManager.exe     - Main application
Deploy.bat      - Deployment script (run this!)
Deploy.ps1        - PowerShell deployment script
Data\         - Your inventory data
  ??? Inventory.xlsx   - Database
  ??? Images\    - Item images
  ??? Backups\         - Backup files

INSTALLATION INSTRUCTIONS:
--------------------------

1. Extract this entire folder to any location on the target computer
   (e.g., C:\ItemManager\)

2. Double-click Deploy.bat
   (or right-click and "Run as administrator" if you get permission errors)

3. Follow the prompts

4. After deployment completes, double-click ItemManager.exe

WHAT THE DEPLOYMENT DOES:
--------------------------
- Copies Inventory.xlsx to C:\Users\<YourName>\Pictures\Item manager\
- Copies Images folder to C:\Users\<YourName>\Pictures\Item manager\Images\
- Creates backup if data already exists
- Verifies installation

TROUBLESHOOTING:
----------------

If the app crashes or right-click doesn't work:
1. Check that Inventory.xlsx exists in:
   C:\Users\<YourName>\Pictures\Item manager\
   
2. Check that Images folder exists in:
   C:\Users\<YourName>\Pictures\Item manager\Images\

3. Try running ItemManager.exe as administrator

4. Check ErrorLog.txt in:
   C:\Users\<YourName>\Pictures\Item manager\ErrorLog.txt

UNINSTALLATION:
---------------
1. Delete the application folder (where ItemManager.exe is)
2. Delete C:\Users\<YourName>\Pictures\Item manager\

DATA LOCATION:
--------------
All your data is stored in:
C:\Users\<YourName>\Pictures\Item manager\

You can access this folder anytime to:
- Backup Inventory.xlsx
- View images directly
- Check error logs

For more help, see DEPLOYMENT_GUIDE.md in the original project folder.
"@

$readme | Out-File -FilePath "$packagePath\README.txt" -Encoding UTF8
Write-Host "? Deployment scripts added" -ForegroundColor Green

# Show summary
Write-Host "`n============================================" -ForegroundColor Green
Write-Host "  Package Created Successfully! ?" -ForegroundColor Green
Write-Host "============================================`n" -ForegroundColor Green

Write-Host "Package location:" -ForegroundColor Cyan
Write-Host "  $packagePath`n" -ForegroundColor Yellow

# Calculate sizes
$appSize = (Get-ChildItem $packagePath -Exclude "Data" -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB
$dataSize = (Get-ChildItem "$packagePath\Data" -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum / 1MB
$imageCount = (Get-ChildItem "$packagePath\Data\Images" -Recurse -File -ErrorAction SilentlyContinue).Count

Write-Host "Package contents:" -ForegroundColor Cyan
Write-Host "  Application size: " -NoNewline
Write-Host ("{0:N2} MB" -f $appSize) -ForegroundColor Yellow
Write-Host "  Data size: " -NoNewline
Write-Host ("{0:N2} MB" -ForegroundColor Yellow) -f $dataSize
Write-Host "  Total images: " -NoNewline
Write-Host $imageCount -ForegroundColor Yellow

Write-Host "`nNext steps:" -ForegroundColor Cyan
Write-Host "  1. Copy '$packagePath' folder to target computer"
Write-Host "  2. Run Deploy.bat on target computer"
Write-Host "  3. Run ItemManager.exe`n"

# Ask if user wants to open folder
$response = Read-Host "Open package folder now? (y/n)"
if ($response -eq 'y') {
    Start-Process "explorer.exe" -ArgumentList $packagePath
}

Pause
