# ?? APP NOT RUNNING ON OTHER COMPUTER - TROUBLESHOOTING GUIDE

## The Problem
You copied everything from `bin\Debug` to another computer and the app won't run.

---

## ?? STEP 1: What Error Are You Seeing?

### **Run the app and tell me which error you get:**

#### **Error A: "Application failed to start"**
```
This application failed to start because no Qt platform plugin could be initialized.
- OR -
The application was unable to start correctly (0xc000007b).
- OR -
Unable to load DLL 'x64\*.dll'
```
**Cause:** Missing native DLL dependencies  
**Solution:** See Fix #1 below

---

#### **Error B: ".NET Runtime not found"**
```
This application requires the .NET Desktop Runtime 8.0.x
- OR -
You must install .NET to run this application
```
**Cause:** Target computer doesn't have .NET 8 Runtime  
**Solution:** See Fix #2 below

---

#### **Error C: App crashes immediately with no error**
```
App window flashes then closes
- OR -
Nothing happens when double-clicking
```
**Cause:** Missing dependencies or data files  
**Solution:** See Fix #3 below

---

#### **Error D: "Could not load file or assembly"**
```
Could not load file or assembly 'ClosedXML' or one of its dependencies
- OR -
System.IO.FileNotFoundException: Could not load...
```
**Cause:** Missing NuGet package DLLs  
**Solution:** See Fix #4 below

---

## ? FIX #1: Missing Native DLL Dependencies

### **Problem:**
The app uses **Tesseract OCR** which requires native C++ DLLs that aren't automatically copied.

### **Solution:**

#### **On Development Computer:**

1. **Find the native DLL files:**
```powershell
# Run this in PowerShell on your dev computer
Get-ChildItem "C:\Users\vigil\.nuget\packages\tesseract\5.2.0\runtimes\win-x64\native" -Recurse
```

2. **Copy these specific folders/files:**

From your NuGet cache, copy these to your deployment package:

**Tesseract Native DLLs:**
```
Source: C:\Users\vigil\.nuget\packages\tesseract\5.2.0\runtimes\win-x64\native\
Files needed:
  - leptonica-1.82.0.dll
  - tesseract50.dll

Copy to: [Your deployment folder]\runtimes\win-x64\native\
```

**Directory structure should look like:**
```
ItemManager\
??? ItemManager.exe
??? ItemManager.dll
??? ClosedXML.dll
??? (other DLLs)
??? runtimes\
    ??? win-x64\
        ??? native\
            ??? leptonica-1.82.0.dll
            ??? tesseract50.dll
```

#### **Quick PowerShell Script to Copy Dependencies:**

```powershell
# Run this on your DEV computer to prepare deployment package

$devBin = "C:\Users\vigil\OneDrive\Projects\ItemManager\ItemManager\bin\Debug\net8.0-windows"
$nugetCache = "$env:USERPROFILE\.nuget\packages"
$deployFolder = "C:\Temp\ItemManager_Deploy"

# Create deployment structure
New-Item -Path "$deployFolder\runtimes\win-x64\native" -ItemType Directory -Force

# Copy application files
Copy-Item "$devBin\*" -Destination $deployFolder -Recurse -Force

# Copy Tesseract native DLLs
$tesseractNative = "$nugetCache\tesseract\5.2.0\runtimes\win-x64\native"
if (Test-Path $tesseractNative) {
    Copy-Item "$tesseractNative\*" -Destination "$deployFolder\runtimes\win-x64\native\" -Force
    Write-Host "? Tesseract native DLLs copied" -ForegroundColor Green
} else {
    Write-Host "? Tesseract native DLLs not found!" -ForegroundColor Red
}

Write-Host "`n?? Deployment package ready at: $deployFolder" -ForegroundColor Cyan
```

---

## ? FIX #2: .NET Runtime Not Installed

### **Problem:**
Target computer doesn't have .NET 8 Desktop Runtime installed.

### **Solution:**

#### **Option A: Install .NET Runtime on Target Computer (Recommended)**

1. **Download .NET 8 Desktop Runtime:**
   - Go to: https://dotnet.microsoft.com/download/dotnet/8.0
   - Download: **.NET Desktop Runtime 8.0.x** (NOT SDK)
   - Architecture: x64 (64-bit) for most computers

2. **Install on target computer:**
   - Run the installer
   - Follow prompts
   - Restart computer if needed

#### **Option B: Create Self-Contained Deployment**

This bundles .NET runtime WITH your app (larger file size but no installation needed).

**On Development Computer:**

```powershell
# Publish as self-contained
cd "C:\Users\vigil\OneDrive\Projects\ItemManager\ItemManager"

dotnet publish -c Release -r win-x64 --self-contained true /p:PublishSingleFile=false

# Output will be in: bin\Release\net8.0-windows\win-x64\publish\
```

**This creates a package with:**
- Your app
- All .NET runtime files
- No installation required on target computer
- **Size:** ~150-200 MB (vs ~50 MB framework-dependent)

---

## ? FIX #3: Missing Data Files

### **Problem:**
App needs data files in `Pictures\Item manager\` folder.

### **Solution:**

Even though you copied the app, you still need to deploy the DATA files!

**Use the deployment script I created:**

1. **On DEV computer, run:**
```powershell
.\CreatePackage.ps1
```

2. **Copy `ItemManager_Package` folder to target computer**

3. **On TARGET computer, run:**
```cmd
Deploy.bat
```

This copies:
- ? Inventory.xlsx to `Pictures\Item manager\`
- ? Images folder
- ? All data files

**See:** `DEPLOYMENT_GUIDE.md` or `QUICK_DEPLOY_REFERENCE.md` for details.

---

## ? FIX #4: Missing NuGet Package DLLs

### **Problem:**
Some dependency DLLs didn't get copied from the Debug folder.

### **Solution:**

#### **Verify All Required DLLs Are Present:**

**Run this on TARGET computer:**

```powershell
# Check which DLLs are in your deployment folder
Get-ChildItem "C:\Path\To\Your\ItemManager\*.dll" | Select-Object Name
```

**You MUST have these DLLs:**

```
Required DLLs:
? ItemManager.dll
? ClosedXML.dll
? DocumentFormat.OpenXml.dll
? ExcelNumberFormat.dll
? AForge.dll
? AForge.Video.dll
? AForge.Video.DirectShow.dll
? Tesseract.dll
? System.Drawing.Common.dll
? (and their dependencies)
```

**If any are missing:**

1. **Go back to DEV computer**
2. **Check `bin\Debug\net8.0-windows\` folder**
3. **Copy ALL .dll files** (not just some)
4. **Re-copy to target computer**

---

## ? FIX #5: Complete Rebuild and Deploy

If nothing else works, let's do a clean rebuild and proper deployment:

### **On Development Computer:**

```powershell
# 1. Clean build
cd "C:\Users\vigil\OneDrive\Projects\ItemManager\ItemManager"
dotnet clean
dotnet build -c Release

# 2. Create proper deployment package
$source = "bin\Release\net8.0-windows"
$dest = "C:\Temp\ItemManager_Complete"

# Create deployment folder
New-Item -Path $dest -ItemType Directory -Force

# Copy ALL files from Release build
Copy-Item "$source\*" -Destination $dest -Recurse -Force

# Copy native dependencies
$nugetCache = "$env:USERPROFILE\.nuget\packages"
New-Item -Path "$dest\runtimes\win-x64\native" -ItemType Directory -Force
Copy-Item "$nugetCache\tesseract\5.2.0\runtimes\win-x64\native\*" -Destination "$dest\runtimes\win-x64\native\" -Force

Write-Host "? Complete deployment package ready at: $dest"
```

---

## ?? DIAGNOSTIC COMMANDS

Run these on the **TARGET computer** to diagnose issues:

### **Check .NET Runtime:**
```powershell
dotnet --list-runtimes
# Should show: Microsoft.WindowsDesktop.App 8.0.x
```

### **Check if EXE is valid:**
```powershell
# Try to run with detailed errors
.\ItemManager.exe
# Or double-click and watch for error dialogs
```

### **Check Event Viewer for crash details:**
```powershell
# Open Event Viewer
eventvwr

# Navigate to:
# Windows Logs ? Application
# Look for errors from "ItemManager" or ".NET Runtime"
```

### **Check Dependencies:**
```powershell
# Use Dependency Walker or similar tool to check missing DLLs
# Download from: www.dependencywalker.com
```

---

## ?? COMPLETE DEPLOYMENT CHECKLIST

Use this checklist to ensure proper deployment:

### **On Development Computer:**

- [ ] Build in **Release** mode (not Debug)
- [ ] Copy ALL files from `bin\Release\net8.0-windows\`
- [ ] Include `runtimes\` folder with native DLLs
- [ ] Copy data files from `Pictures\Item manager\`
- [ ] Create deployment package using `CreatePackage.ps1`

### **Files to Copy:**

#### **Application Files:**
- [ ] ItemManager.exe
- [ ] ItemManager.dll
- [ ] All .dll files (ClosedXML, AForge, Tesseract, etc.)
- [ ] ItemManager.runtimeconfig.json
- [ ] ItemManager.deps.json
- [ ] Resources\ folder (if exists)

#### **Native Dependencies:**
- [ ] runtimes\win-x64\native\leptonica-1.82.0.dll
- [ ] runtimes\win-x64\native\tesseract50.dll

#### **Data Files:**
- [ ] Inventory.xlsx (goes to Pictures\Item manager\)
- [ ] Images\ folder (goes to Pictures\Item manager\)

### **On Target Computer:**

- [ ] .NET 8 Desktop Runtime installed
- [ ] Run Deploy.bat to copy data files
- [ ] Verify Inventory.xlsx exists in Pictures\Item manager\
- [ ] Try running ItemManager.exe

---

## ?? QUICK FIX SCRIPT

Save this as `PrepareDeployment.ps1` and run on DEV computer:

```powershell
# Complete Deployment Package Creator

$ErrorActionPreference = "Stop"

Write-Host "?? ItemManager Deployment Package Creator" -ForegroundColor Cyan
Write-Host "=========================================`n" -ForegroundColor Cyan

# Paths
$projectRoot = "C:\Users\vigil\OneDrive\Projects\ItemManager\ItemManager"
$nugetCache = "$env:USERPROFILE\.nuget\packages"
$deployFolder = "C:\Temp\ItemManager_Complete_Deploy"
$dataFolder = [Environment]::GetFolderPath("MyPictures") + "\Item manager"

# Clean and create deployment folder
if (Test-Path $deployFolder) {
    Remove-Item $deployFolder -Recurse -Force
}
New-Item -Path $deployFolder -ItemType Directory -Force | Out-Null
New-Item -Path "$deployFolder\runtimes\win-x64\native" -ItemType Directory -Force | Out-Null
New-Item -Path "$deployFolder\Data" -ItemType Directory -Force | Out-Null

Write-Host "?? Building Release version..." -ForegroundColor Yellow
cd $projectRoot
dotnet clean -c Release > $null 2>&1
dotnet build -c Release

if ($LASTEXITCODE -ne 0) {
    Write-Host "? Build failed!" -ForegroundColor Red
    exit 1
}

Write-Host "? Build successful" -ForegroundColor Green

# Copy application files
Write-Host "?? Copying application files..." -ForegroundColor Yellow
$releaseFolder = "$projectRoot\bin\Release\net8.0-windows"
Copy-Item "$releaseFolder\*" -Destination $deployFolder -Recurse -Force -Exclude @("*.pdb", "*.xml")
Write-Host "? Application files copied" -ForegroundColor Green

# Copy Tesseract native DLLs
Write-Host "?? Copying native dependencies..." -ForegroundColor Yellow
$tesseractPath = "$nugetCache\tesseract\5.2.0\runtimes\win-x64\native"
if (Test-Path $tesseractPath) {
    Copy-Item "$tesseractPath\*" -Destination "$deployFolder\runtimes\win-x64\native\" -Force
    Write-Host "? Tesseract DLLs copied" -ForegroundColor Green
} else {
    Write-Host "??  Tesseract native DLLs not found - OCR may not work!" -ForegroundColor Yellow
}

# Copy data files
if (Test-Path $dataFolder) {
    Write-Host "?? Copying data files..." -ForegroundColor Yellow
    Copy-Item "$dataFolder\*" -Destination "$deployFolder\Data\" -Recurse -Force
    Write-Host "? Data files copied" -ForegroundColor Green
} else {
    Write-Host "??  No data folder found at $dataFolder" -ForegroundColor Yellow
}

# Copy deployment scripts
Write-Host "?? Copying deployment scripts..." -ForegroundColor Yellow
$scriptsPath = "C:\Users\vigil\OneDrive\Projects\ItemManager"
if (Test-Path "$scriptsPath\Deploy.ps1") {
    Copy-Item "$scriptsPath\Deploy.ps1" -Destination $deployFolder -Force
}
if (Test-Path "$scriptsPath\Deploy.bat") {
    Copy-Item "$scriptsPath\Deploy.bat" -Destination $deployFolder -Force
}
Write-Host "? Deployment scripts copied" -ForegroundColor Green

# Create README
$readme = @"
ITEMMANAGER - COMPLETE DEPLOYMENT PACKAGE
==========================================

REQUIREMENTS ON TARGET COMPUTER:
---------------------------------
• .NET 8 Desktop Runtime (Download from: https://dotnet.microsoft.com/download/dotnet/8.0)
• Windows 10/11 (x64)

INSTALLATION INSTRUCTIONS:
--------------------------
1. Ensure .NET 8 Desktop Runtime is installed on target computer
2. Copy this entire folder to target computer
3. Run Deploy.bat to install data files
4. Double-click ItemManager.exe to run

TROUBLESHOOTING:
----------------
• If app won't start: Install .NET 8 Desktop Runtime
• If OCR doesn't work: Check that runtimes\win-x64\native\ contains DLL files
• If no data appears: Make sure Deploy.bat ran successfully
• Check ErrorLog.txt in Pictures\Item manager\ for errors

CONTENTS:
---------
ItemManager.exe       - Main application
*.dll                 - Application dependencies
runtimes\             - Native dependencies (Tesseract OCR)
Data\                 - Your inventory data (deployed by Deploy.bat)
Deploy.bat            - Data deployment script
Deploy.ps1            - PowerShell deployment script

For more help, see documentation files in the original project folder.
"@

$readme | Out-File -FilePath "$deployFolder\README.txt" -Encoding UTF8

# Summary
Write-Host "`n========================================" -ForegroundColor Green
Write-Host "? DEPLOYMENT PACKAGE COMPLETE!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "?? Location: $deployFolder`n" -ForegroundColor Cyan

# Count files
$appFiles = (Get-ChildItem $deployFolder -File).Count
$totalFiles = (Get-ChildItem $deployFolder -Recurse -File).Count
$size = (Get-ChildItem $deployFolder -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB

Write-Host "?? Package Statistics:" -ForegroundColor Cyan
Write-Host "   Application files: $appFiles"
Write-Host "   Total files: $totalFiles"
Write-Host "   Total size: $([math]::Round($size, 2)) MB`n"

Write-Host "?? Next Steps:" -ForegroundColor Cyan
Write-Host "   1. Copy '$deployFolder' folder to target computer"
Write-Host "   2. On target computer: Install .NET 8 Desktop Runtime if needed"
Write-Host "   3. Run Deploy.bat"
Write-Host "   4. Run ItemManager.exe`n"

$open = Read-Host "Open deployment folder? (Y/N)"
if ($open -eq 'Y' -or $open -eq 'y') {
    Start-Process "explorer.exe" -ArgumentList $deployFolder
}
```

---

## ?? WHAT TO TELL ME

To help you better, please provide:

1. **What error message do you see?** (exact text or screenshot)
2. **Does the target computer have .NET 8 Runtime installed?**
   - Run: `dotnet --list-runtimes` and tell me the output
3. **What files did you copy?** (list the DLL files you have)
4. **Did you run Deploy.bat on the target computer?**
5. **Check Windows Event Viewer** for application errors

---

## ?? MOST LIKELY CAUSES

Based on common issues:

**90% chance:** Missing .NET 8 Runtime on target computer  
**5% chance:** Missing native DLLs (Tesseract)  
**3% chance:** Missing data files  
**2% chance:** Other dependency issues  

**Try this first:**
1. Install .NET 8 Desktop Runtime on target computer
2. Use the `PrepareDeployment.ps1` script above
3. Copy the complete package
4. Run Deploy.bat on target
5. Try again

---

**Let me know which error you're seeing and I'll provide specific fix!** ??
