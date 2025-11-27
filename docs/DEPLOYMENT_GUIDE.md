# Complete Deployment Package Guide

## ?? The Problem

When you copy just `bin\Debug` folder:
- ? **Excel database NOT included** - Stored in `C:\Users\vigil\Pictures\Item manager\`
- ? **Images NOT included** - Stored in `C:\Users\vigil\Pictures\Item manager\Images\`
- ? **App crashes** - Can't find Inventory.xlsx
- ? **Right-click crashes** - No data to display
- ? **Edit doesn't work** - No items to edit

## ? Solution: Create Complete Deployment Package

### Option 1: Copy Everything (Recommended for Testing)

#### On Development Computer (Source):

**Step 1: Copy Application Files**
```
From: C:\Users\vigil\OneDrive\Projects\ItemManager\ItemManager\bin\Debug\net8.0-windows\
Copy all files to a folder (e.g., C:\Temp\ItemManager\)
```

**Step 2: Copy Data Files**
```
From: C:\Users\vigil\Pictures\Item manager\
Copy entire folder to: C:\Temp\ItemManager\Data\
```

**Your package should look like:**
```
C:\Temp\ItemManager\
??? ItemManager.exe    ? Application
??? ItemManager.dll
??? ClosedXML.dll  ? Dependencies
??? (other .dll files)
??? Data\   ? DATA FOLDER
    ??? Inventory.xlsx          ? Your database!
    ??? Images\      ? Your images!
    ?   ??? Tools\
    ?   ? ??? 0001.jpg
    ?   ?   ??? 0002.jpg
    ?   ??? Electronics\
    ?       ??? 0003.jpg
    ??? Backups\       ? Your backups
```

**Step 3: Create PowerShell Deployment Script**

Create file: `C:\Temp\ItemManager\Deploy.ps1`
```powershell
# ItemManager Deployment Script
# Run this on the target computer

Write-Host "Item Manager Deployment Script" -ForegroundColor Cyan
Write-Host "================================`n"

# Get target user's Pictures folder
$targetPath = [Environment]::GetFolderPath("MyPictures")
$itemManagerPath = Join-Path $targetPath "Item manager"

Write-Host "Target location: $itemManagerPath`n"

# Check if data already exists
if (Test-Path $itemManagerPath) {
    $response = Read-Host "Data folder already exists. Overwrite? (y/n)"
    if ($response -ne 'y') {
        Write-Host "Deployment cancelled." -ForegroundColor Yellow
     exit
    }
    
    # Backup existing data
    $backupPath = "$itemManagerPath`_backup_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
    Write-Host "Backing up existing data to: $backupPath" -ForegroundColor Yellow
    Copy-Item -Path $itemManagerPath -Destination $backupPath -Recurse
}

# Copy data folder
Write-Host "Copying data files..." -ForegroundColor Green
if (Test-Path ".\Data") {
    Copy-Item -Path ".\Data\*" -Destination $itemManagerPath -Recurse -Force
    Write-Host "? Data files copied successfully`n" -ForegroundColor Green
} else {
    Write-Host "? Data folder not found! Make sure you copied it from source computer." -ForegroundColor Red
    Write-Host "  Expected: .\Data\`n"
    exit
}

# Verify critical files
$excelFile = Join-Path $itemManagerPath "Inventory.xlsx"
$imagesFolder = Join-Path $itemManagerPath "Images"

Write-Host "Verifying installation..."
if (Test-Path $excelFile) {
    Write-Host "? Excel database found" -ForegroundColor Green
} else {
    Write-Host "? Excel database NOT found" -ForegroundColor Red
}

if (Test-Path $imagesFolder) {
    $imageCount = (Get-ChildItem -Path $imagesFolder -Recurse -File).Count
 Write-Host "? Images folder found ($imageCount images)" -ForegroundColor Green
} else {
    Write-Host "? Images folder NOT found" -ForegroundColor Red
}

Write-Host "`nDeployment complete!" -ForegroundColor Cyan
Write-Host "You can now run ItemManager.exe`n"

Pause
```

**Step 4: Create Batch File for Easy Running**

Create file: `C:\Temp\ItemManager\Deploy.bat`
```batch
@echo off
echo Running deployment script...
powershell.exe -ExecutionPolicy Bypass -File ".\Deploy.ps1"
pause
```

**Step 5: Zip Everything**
1. Right-click `C:\Temp\ItemManager` folder
2. Send to ? Compressed (zipped) folder
3. Name it: `ItemManager_Portable.zip`

---

### On Target Computer (Destination):

**Step 1: Extract Package**
```
Extract ItemManager_Portable.zip to: C:\ItemManager\
```

**Step 2: Run Deployment**
```
1. Right-click Deploy.bat
2. Click "Run as administrator" (if prompted)
3. Follow prompts
```

**What it does:**
- Copies `Data\*` ? `C:\Users\<NewUser>\Pictures\Item manager\`
- Preserves your inventory database
- Preserves all images
- Creates backup if data already exists

**Step 3: Run Application**
```
Double-click ItemManager.exe
```

---

## Option 2: Manual Deployment (No Script)

### On Source Computer:

**Copy These:**
1. **Application files**: `bin\Debug\net8.0-windows\*` ? USB drive or shared folder
2. **Data files**: `C:\Users\vigil\Pictures\Item manager\*` ? USB drive or shared folder

### On Target Computer:

**Step 1: Copy Application**
```
Copy application files to: C:\Program Files\ItemManager\
(or any location you prefer)
```

**Step 2: Copy Data**
```
Copy data folder to: C:\Users\<YourUsername>\Pictures\Item manager\
```

**CRITICAL**: The path MUST be `Pictures\Item manager\` because that's hardcoded in the app!

---

## Option 3: Quick Test Package (Just Testing)

If you just want to test on another computer:

**Create this structure:**
```
TestPackage\
??? ItemManager.exe (and all .dll files from bin\Debug)
??? README.txt (instructions)
```

**README.txt:**
```
QUICK TEST INSTRUCTIONS:

1. Before running ItemManager.exe, you need data files!

2. Copy the "Data" folder to:
   C:\Users\<YourUsername>\Pictures\Item manager\
   
   (Create the "Item manager" folder if it doesn't exist)

3. The Data folder should contain:
   - Inventory.xlsx
   - Images\ folder
   - Backups\ folder

4. Now run ItemManager.exe

5. If it crashes:
   - Check if Inventory.xlsx exists in Pictures\Item manager\
 - Check ErrorLog.txt in Pictures\Item manager\
```

---

## ?? Troubleshooting Deployment

### Issue: App crashes on startup

**Check:**
```powershell
# Run this in PowerShell on target computer
$path = [Environment]::GetFolderPath("MyPictures")
Test-Path "$path\Item manager\Inventory.xlsx"
# Should return: True
```

**If False:**
- Excel file not copied
- Run Deploy.bat again
- Or manually copy `Inventory.xlsx` to `Pictures\Item manager\`

### Issue: Right-click still crashes

**Causes:**
1. **Excel file missing**
   - Check: `C:\Users\<User>\Pictures\Item manager\Inventory.xlsx`
   - Solution: Copy from source computer

2. **Excel file corrupt**
- Check: Open Inventory.xlsx in Microsoft Excel
   - Solution: Copy from backup

3. **Permissions issue**
   - Right-click ItemManager.exe ? Run as administrator

### Issue: Images don't display

**Check:**
```powershell
# Run in PowerShell
$path = [Environment]::GetFolderPath("MyPictures")
Get-ChildItem "$path\Item manager\Images" -Recurse -File
# Should list all your images
```

**If empty:**
- Images folder not copied
- Copy `Images\` folder from source computer
- Run **?? Fix Image Paths** button in app

### Issue: Can't edit items

**Check ErrorLog.txt:**
```
C:\Users\<User>\Pictures\Item manager\ErrorLog.txt
```

Look for errors like:
- "Could not find file Inventory.xlsx"
- "Access denied"
- "Item ID is missing"

---

## ? Verification Checklist

After deployment, verify on target computer:

### 1. Check Folders Exist
```powershell
$base = Join-Path ([Environment]::GetFolderPath("MyPictures")) "Item manager"
Write-Host "Base: $base"
Write-Host "Excel: " (Test-Path "$base\Inventory.xlsx")
Write-Host "Images: " (Test-Path "$base\Images")
Write-Host "Backups: " (Test-Path "$base\Backups")
```

### 2. Check File Counts
```powershell
$base = Join-Path ([Environment]::GetFolderPath("MyPictures")) "Item manager"
$imageCount = (Get-ChildItem "$base\Images" -Recurse -File).Count
Write-Host "Total images: $imageCount"
```

### 3. Test Application
- [ ] App starts without errors
- [ ] View Items tab shows data
- [ ] Images display as thumbnails
- [ ] Can select an item
- [ ] Preview panel shows at bottom
- [ ] Right-click opens context menu
- [ ] Can edit an item (opens Submit New Item tab with data)
- [ ] Can delete an item (asks for confirmation)
- [ ] Can add new item
- [ ] Webcam works (if camera available)

---

## ?? Full Deployment Checklist

### Before Copying:

- [ ] Build Release version (not Debug)
```
1. In Visual Studio: Build ? Configuration Manager
2. Set Active solution configuration to "Release"
3. Build ? Build Solution
4. Files in: bin\Release\net8.0-windows\
```

- [ ] Test on source computer one more time
- [ ] Create backup of data folder
- [ ] Note down:
  - Number of items in inventory
  - Number of images
  - Last item ID

### Files to Copy:

**From** `bin\Release\net8.0-windows\`:
- [ ] ItemManager.exe
- [ ] ItemManager.dll
- [ ] All other .dll files
- [ ] ItemManager.runtimeconfig.json
- [ ] Resources\ folder (if exists)

**From** `C:\Users\vigil\Pictures\Item manager\`:
- [ ] Inventory.xlsx
- [ ] Images\ (entire folder)
- [ ] Backups\ (optional, for safety)

### After Copying:

- [ ] Verify file counts match
- [ ] Run Deploy.bat (if using script)
- [ ] Start application
- [ ] Check View Items tab
- [ ] Verify item count matches
- [ ] Test right-click menu
- [ ] Test editing an item
- [ ] Add a test item
- [ ] Delete test item

---

## ?? Quick Command to Create Package

Run this PowerShell script on source computer:

```powershell
# Create deployment package
$source = "C:\Users\vigil\OneDrive\Projects\ItemManager\ItemManager\bin\Debug\net8.0-windows"
$data = "C:\Users\vigil\Pictures\Item manager"
$dest = "C:\Temp\ItemManager_Package"

# Create package structure
New-Item -Path $dest -ItemType Directory -Force
New-Item -Path "$dest\Data" -ItemType Directory -Force

# Copy application
Copy-Item "$source\*" -Destination $dest -Recurse -Force

# Copy data
Copy-Item "$data\*" -Destination "$dest\Data" -Recurse -Force

Write-Host "Package created at: $dest"
Write-Host "Now copy this folder to target computer and run Deploy.bat"
```

Save as `CreatePackage.ps1` and run it!

---

## Summary

**The key issue:** App expects data in `C:\Users\<User>\Pictures\Item manager\` but you only copied the executable!

**Solution:** Copy BOTH:
1. ? Executable files (ItemManager.exe + DLLs)
2. ? Data folder (Inventory.xlsx + Images)

Use the deployment script for easy setup on target computer! ??
