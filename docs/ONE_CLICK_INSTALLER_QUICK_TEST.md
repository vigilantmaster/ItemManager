# ? ONE-CLICK INSTALLER - QUICK TEST GUIDE

## ? What Changed

**SFX Configuration:**
- ? Added `InstallPath=%%T\ItemManager_Setup` (extracts to TEMP)
- ? Added `GUIMode=2` (show progress, auto-run)
- ? Added `OverwriteMode=2` (silent overwrite)
- ? Automatic execution of AutoInstall.ps1

**Result:** TRUE one-click installer!

---

## ?? Quick Test

### Test the New Installer:

```powershell
# 1. Run the build script
.\CreateSingleFileInstaller_Clean.ps1

# 2. Find the EXE
cd .\PortableInstaller

# 3. Test it!
.\ItemManager_Setup_v1.0.0.exe
```

### What You Should See:

```
1. Double-click EXE
    ?
2. Prompt: "Install ItemManager v1.0.0?"
   ? Click "OK"
    ?
3. Extraction Dialog:
   "Extracting ItemManager Setup..."
   "Extracting to temporary folder..."
   [Shows progress bar]
    ?
4. PowerShell Window:
   "ItemManager Auto-Installer"
   [Installation proceeds automatically]
    ?
5. Success!
   "Would you like to launch ItemManager now?"
    ?
6. ? Done!
```

### What Should NOT Happen:

? Files extracted to Downloads folder  
? Need to manually click AutoInstall.ps1  
? Leftover files after installation  

---

## ?? Verify Clean Installation

### Check 1: No Clutter in Downloads

```powershell
# Should only show the EXE (if you ran from Downloads)
ls ~\Downloads\ItemManager*

# Expected output:
# ItemManager_Setup_v1.0.0.exe (original EXE only)
```

### Check 2: Temp Folder Cleaned

```powershell
# Should be empty (cleaned up automatically)
ls $env:TEMP\ItemManager_Setup*

# Expected output:
# Nothing (folder deleted)
```

### Check 3: App Installed

```powershell
# Should exist
ls $env:LOCALAPPDATA\ItemManager

# Expected output:
# Directory with ItemManager.exe and files
```

### Check 4: Desktop Shortcut

```powershell
# Should exist
Test-Path "$([Environment]::GetFolderPath('Desktop'))\ItemManager.lnk"

# Expected output:
# True
```

---

## ? Success Indicators

**Installation was successful if:**
- ? Only clicked twice (double-click + OK)
- ? AutoInstall.ps1 ran automatically
- ? ItemManager installed to `%LOCALAPPDATA%\ItemManager`
- ? Desktop shortcut created
- ? No files left in Downloads (except original EXE)
- ? No files left in TEMP
- ? Clean system!

---

## ?? Before vs After

### Old Behavior:
```
1. Double-click EXE
2. Files extract to Downloads folder ?
3. Manually find and click AutoInstall.ps1 ?
4. Wait for installation
5. Manually delete extracted files ?
```

### New Behavior:
```
1. Double-click EXE
2. Click "OK"
3. ? Done!
```

---

## ?? Result

**Your installer now:**
- ? Extracts to TEMP (not current folder)
- ? Runs AutoInstall.ps1 automatically
- ? Cleans up after itself
- ? No folder clutter
- ? TRUE one-click experience!

**Test it and enjoy!** ??

---

**Quick Commands:**

```powershell
# Build installer
.\CreateSingleFileInstaller_Clean.ps1

# Test installer
.\PortableInstaller\ItemManager_Setup_v1.0.0.exe

# Check cleanup
ls $env:TEMP\ItemManager_Setup*  # Should be empty

# Check installation
ls $env:LOCALAPPDATA\ItemManager  # Should have files
```

**Status:** ? Ready to distribute!
