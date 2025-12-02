# ?? NSIS Not Found - Quick Fix Guide

## ?? **PROBLEM: NSIS Not Installed**

You ran `CreateNSISInstaller.ps1` and got:
```
? NSIS not found!
```

**This means:** NSIS (Nullsoft Scriptable Install System) is not installed on your computer.

---

## ? **SOLUTION 1: Install NSIS (Recommended for Production)**

### Quick Install Steps:

#### Option A: Download Installer (5 minutes)
```
1. Go to: https://nsis.sourceforge.io/Download
2. Click: "Download NSIS 3.x" (latest stable version)
3. Run the installer
4. Use default installation location
5. Click through installation wizard
6. Done!
```

#### Option B: Use Chocolatey (2 minutes)
```powershell
# If you have Chocolatey installed:
choco install nsis

# Verify installation:
& "C:\Program Files (x86)\NSIS\makensis.exe" /VERSION
```

#### Option C: Use Winget (2 minutes)
```powershell
# Windows 11 / Windows 10 with winget:
winget install NSIS.NSIS

# Verify installation:
& "C:\Program Files (x86)\NSIS\makensis.exe" /VERSION
```

### After Installing NSIS:
```powershell
# Run the script again:
.\CreateNSISInstaller.ps1

# Should now create:
NSISInstaller\ItemManager_Setup_v1.0.0.exe
```

---

## ? **SOLUTION 2: Use 7-Zip + BAT Wrapper (Already Working!)**

**Good News:** You already have a working installer system with 7-Zip!

### Why This Works:
- ? You already have 7-Zip installed
- ? The BAT wrapper fix is already implemented
- ? Creates a single .exe file
- ? No additional software needed

### Use Existing Installer:
```powershell
# Run this instead:
.\CreateSingleFileInstaller_Clean.ps1

# Creates:
PortableInstaller\ItemManager_Setup_v1.0.0.exe
```

### What You Get:
- ? Single .exe file
- ? Includes .NET 8
- ? Includes Tesseract OCR
- ? Includes documentation
- ? Automatic installation via Install.bat

### Limitations vs NSIS:
- ? No built-in uninstaller
- ? No Add/Remove Programs entry
- ?? Less professional UI

**But it works!** And many users won't notice the difference.

---

## ?? **COMPARISON**

| Feature | 7-Zip + BAT | NSIS |
|---------|-------------|------|
| **Installation Required** | ? Already have 7-Zip | ?? Need to install NSIS |
| **Setup Time** | ? 0 minutes | ?? 5 minutes |
| **Single .exe Output** | ? Yes | ? Yes |
| **Uninstaller** | ? No | ? Yes |
| **Add/Remove Programs** | ? No | ? Yes |
| **Professional UI** | ?? Basic | ? Modern |
| **Works Right Now** | ? Yes | ? After install |

---

## ?? **RECOMMENDED APPROACH**

### For Quick Testing:
```powershell
# Use 7-Zip + BAT (works now):
.\CreateSingleFileInstaller_Clean.ps1
```

### For Production Release:
```
1. Install NSIS (one-time, 5 minutes)
2. Run: .\CreateNSISInstaller.ps1
3. Get professional installer with uninstaller
```

---

## ?? **TROUBLESHOOTING**

### If 7-Zip Also Not Found:
```powershell
# Check 7-Zip installation:
Test-Path "C:\Program Files\7-Zip\7z.exe"

# If False, install 7-Zip:
# Download from: https://www.7-zip.org/
# Or: choco install 7zip
# Or: winget install 7zip.7zip
```

### If Both Missing:
1. Install 7-Zip first (most common, smaller)
2. Use 7-Zip installer for testing
3. Install NSIS later for production

---

## ?? **QUICK DECISION GUIDE**

### Choose 7-Zip + BAT if:
- ? You need installer RIGHT NOW
- ? Don't want to install additional software
- ? Users won't need uninstaller often
- ? Testing/internal use

### Choose NSIS if:
- ? You can spare 5 minutes to install
- ? Want professional production installer
- ? Need proper uninstaller
- ? Public release/distribution

---

## ?? **QUICK START**

### Right Now (No Install Needed):
```powershell
# 1. Check 7-Zip exists:
Test-Path "C:\Program Files\7-Zip\7z.exe"

# 2. If True, run:
.\CreateSingleFileInstaller_Clean.ps1

# 3. Get your installer:
PortableInstaller\ItemManager_Setup_v1.0.0.exe
```

### After Installing NSIS (5 min):
```powershell
# 1. Install NSIS:
# https://nsis.sourceforge.io/Download

# 2. Run:
.\CreateNSISInstaller.ps1

# 3. Get professional installer:
NSISInstaller\ItemManager_Setup_v1.0.0.exe
```

---

## ?? **WHICH SCRIPT TO USE?**

### Current Situation:
```
NSIS Not Installed ? Use CreateSingleFileInstaller_Clean.ps1 (7-Zip)
```

### Scripts Available:

| Script | Requires | Creates | Status |
|--------|----------|---------|--------|
| `CreateSingleFileInstaller_Clean.ps1` | 7-Zip | Single .exe | ? Works Now |
| `CreateNSISInstaller.ps1` | NSIS | Single .exe + Uninstaller | ?? Need NSIS |

### Both Create Single .exe Files!
The difference is in features, not file count.

---

## ?? **DETAILED GUIDES**

### For 7-Zip Installer:
- `SINGLE_FILE_INSTALLER_QUICK_REFERENCE.md`
- `SINGLE_FILE_INSTALLER_PROCESSING_GUIDE.md`

### For NSIS Installer:
- `NSIS_QUICK_START.md`
- `NSIS_SINGLE_FILE_CONFIRMATION.md`
- `INSTALLER_DEVELOPMENT_WORKING_DOCUMENT.md`

---

## ? **IMMEDIATE ACTION**

### Test Right Now:
```powershell
# This should work without installing anything:
.\CreateSingleFileInstaller_Clean.ps1
```

### Expected Output:
```
========================================
  ItemManager Single-File Installer Creator
========================================

[1/7] Building ItemManager...
  ? Build successful

[2/7] Creating package structure...
  ? Package structure created

[3/7] Copying application files...
  ? Application files copied

[4/7] Copying help documentation...
  ? Copied 5 help documents

[5/7] Setting up Tesseract OCR...
  ? Tesseract data copied

[6/7] Checking for .NET 8 Desktop Runtime...
  ? .NET 8 installer included

[7/7] Creating self-extracting installer...
  ? Found 7-Zip: C:\Program Files\7-Zip\7z.exe
  ? Self-extracting EXE created: 85.43 MB

========================================
  Package Created Successfully!
========================================

?? Package Name: ItemManager_Setup_v1.0.0
?? Folder: .\PortableInstaller\ItemManager_Setup_v1.0.0

? Self-Extracting EXE: 85.43 MB
   .\PortableInstaller\ItemManager_Setup_v1.0.0.exe

? Single-file installer ready!
   Users just double-click the EXE - no unzipping needed!
```

### If That Works:
? **You're done!** You have a working installer.
- Distribute the .exe file
- No NSIS needed (unless you want the uninstaller)

### If That Fails:
Check if 7-Zip is installed:
```powershell
Test-Path "C:\Program Files\7-Zip\7z.exe"
```

If False: Install 7-Zip from https://www.7-zip.org/

---

## ?? **SUMMARY**

### You Have 2 Options:

**Option 1: Use What You Have (7-Zip)** ? Recommended for Now
```powershell
.\CreateSingleFileInstaller_Clean.ps1
```
- ? Works immediately
- ? Creates single .exe
- ? No installation needed
- ?? No uninstaller

**Option 2: Install NSIS (Better for Production)**
```
1. Download: https://nsis.sourceforge.io/Download
2. Install NSIS (5 minutes)
3. Run: .\CreateNSISInstaller.ps1
```
- ?? Requires installation
- ? Professional installer
- ? Has uninstaller
- ? Add/Remove Programs

### Bottom Line:
- **Testing?** ? Use 7-Zip (works now)
- **Production?** ? Install NSIS (worth the 5 minutes)
- **Both work!** ? Your choice

---

## ?? **HELP**

### If Still Having Issues:

**7-Zip Not Working:**
```powershell
# Install 7-Zip:
winget install 7zip.7zip
# Or download: https://www.7-zip.org/
```

**NSIS Not Working:**
```powershell
# Install NSIS:
winget install NSIS.NSIS
# Or download: https://nsis.sourceforge.io/Download
```

**Both Scripts Fail:**
Check the detailed error messages in the PowerShell window.

---

**TL;DR:** NSIS not installed. Use `CreateSingleFileInstaller_Clean.ps1` instead (works with 7-Zip you already have), or install NSIS from https://nsis.sourceforge.io/Download if you want the professional installer with uninstaller.
