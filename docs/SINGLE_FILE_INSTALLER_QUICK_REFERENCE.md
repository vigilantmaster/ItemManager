# ?? Single-File Installer - Quick Reference

## ? Status: COMPLETE AND WORKING

---

## ?? Quick Build

```powershell
# From project root:
.\CreateSingleFileInstaller_Clean.ps1

# Output:
# PortableInstaller\ItemManager_Setup_v1.0.0.exe
```

That's it! One command creates the complete installer.

---

## ?? What Gets Created

### Single EXE File Contains:
```
ItemManager_Setup_v1.0.0.exe  (~70-130 MB)
??? ItemManager app files      (~10-15 MB)
??? .NET 8 Desktop Runtime     (~55 MB)
??? Tesseract OCR data         (~10 MB)
??? Help documentation         (~1 MB)
??? AutoInstall.ps1            (~10 KB)
??? 7-Zip SFX module           (~100 KB)
```

---

## ?? User Experience

```
1. User downloads: ItemManager_Setup_v1.0.0.exe
2. User double-clicks file
3. Prompt appears: "Install ItemManager v1.0.0?"
4. User clicks OK
5. Everything installs automatically:
   ? .NET 8 (if needed)
   ? ItemManager files
   ? Desktop shortcut
6. Prompt: "Launch ItemManager now?"
7. Done!
```

**Total user clicks: 2** (OK to install, Yes to launch)

---

## ?? Key Files

### CreateSingleFileInstaller_Clean.ps1
**Purpose:** Builds the installer package

**What it does:**
1. Builds ItemManager (Release mode)
2. Creates package folder structure
3. Copies application files
4. Copies documentation
5. Includes Tesseract OCR data
6. Downloads/includes .NET 8 Runtime
7. Creates self-extracting EXE with 7-Zip

**Run time:** 2-5 minutes (depends on .NET download)

---

### AutoInstall.ps1
**Purpose:** Runs automatically after extraction

**What it does:**
1. Checks for .NET 8
2. Installs .NET 8 if missing
3. Copies files to %LOCALAPPDATA%\ItemManager
4. Creates desktop shortcut
5. Cleans up temp files
6. Launches app (optional)

**Run time:** 2-5 minutes (mostly .NET installation if needed)

---

## ?? File Flow

```
CreateSingleFileInstaller_Clean.ps1
  ?
Builds ItemManager
  ?
Creates package folder
  ?
Copies all files
  ?
Uses 7-Zip to create SFX EXE
  ?
ItemManager_Setup_v1.0.0.exe

When user runs EXE:
  ?
7-Zip extracts to TEMP folder
  ?
Runs: powershell.exe -File AutoInstall.ps1
  ?
AutoInstall.ps1 does everything
  ?
Cleans up TEMP folder
  ?
Done!
```

---

## ??? Prerequisites

### Build Machine Needs:
- ? .NET 8 SDK (to build ItemManager)
- ? 7-Zip (to create SFX)
- ? PowerShell 5.1+ (built into Windows)

### User's Machine Needs:
- ? Windows 10/11
- ? PowerShell 5.1+ (built into Windows)
- ? Nothing else! (installer handles everything)

---

## ??? Customization

### Change Version:
```powershell
# In CreateSingleFileInstaller_Clean.ps1, line 34:
$version = "1.0.0"  # ? Change this
```

### Change Install Location:
```powershell
# In AutoInstall.ps1, line 74:
$installDir = "$env:LOCALAPPDATA\ItemManager"  # ? Change this
```

### Add Files to Package:
```powershell
# In CreateSingleFileInstaller_Clean.ps1, after line 62:
Copy-Item -Path "YourFile.txt" -Destination "$packagePath\" -Force
```

---

## ?? Common Issues

### "7-Zip not found"
**Fix:** Install 7-Zip from https://www.7-zip.org/

### ".NET 8 download failed"
**Fix:** Download manually from:
https://dotnet.microsoft.com/download/dotnet/8.0
(Get "Windows x64 Desktop Runtime")
Place file in project root, re-run script.

### "Build failed"
**Fix:** Ensure .NET 8 SDK installed:
```powershell
dotnet --version  # Should show 8.x.x
```

---

## ? Testing Checklist

Before distributing:
```
[ ] Build script completes without errors
[ ] EXE file created in PortableInstaller folder
[ ] EXE size is 70-130 MB
[ ] Test on clean VM (no .NET 8)
[ ] .NET 8 installs automatically
[ ] ItemManager installs correctly
[ ] Desktop shortcut works
[ ] Application launches
[ ] Temp files cleaned up
```

---

## ?? Distribution

### What to Upload:
**Only this file:**
```
ItemManager_Setup_v1.0.0.exe
```

### Where to Upload:
- GitHub Releases
- Your website
- Cloud storage (Dropbox, Google Drive, etc.)
- Direct download link

### What Users Need to Know:
```
1. Download ItemManager_Setup_v1.0.0.exe
2. Double-click to install
3. Click OK when prompted
4. Wait for installation
5. Launch ItemManager
```

**That's it!** No technical knowledge required.

---

## ?? Update Process

### For New Version:

1. **Update version number**
   ```powershell
   # CreateSingleFileInstaller_Clean.ps1, line 34:
   $version = "1.0.1"  # New version
   ```

2. **Make code changes** (if any)

3. **Build new installer**
   ```powershell
   .\CreateSingleFileInstaller_Clean.ps1
   ```

4. **Test thoroughly**

5. **Upload new EXE**
   ```
   ItemManager_Setup_v1.0.1.exe
   ```

6. **Update download links**

---

## ?? How It Works

### The Magic:
1. **7-Zip SFX module** = Creates single-file EXE
2. **SFX Configuration** = Tells it to run PowerShell after extraction
3. **AutoInstall.ps1** = Does all the actual installation work

### Why This Works:
- ? 7-Zip SFX can execute commands after extraction
- ? PowerShell can install software programmatically
- ? Windows allows per-user installs (no admin for main app)
- ? .NET installer runs with elevated permissions when needed

### The Result:
**Professional, one-click installation experience!**

---

## ?? Full Documentation

- **Complete Guide:** `SINGLE_FILE_INSTALLER_PROCESSING_GUIDE.md`
- **Technical Details:** Comments in both .ps1 files
- **User Instructions:** Include with download

---

## ?? Key Points

### ? What Works:
- Single EXE file for distribution
- Fully automatic installation
- No user technical knowledge needed
- Professional installer experience
- Clean, maintainable code

### ?? Remember:
- Test on clean machine before distributing
- Include .NET 8 installer in package
- Check EXE file size (should be ~70-130 MB)
- Update version number for each release
- Keep 7-Zip installed on build machine

### ?? Best Practice:
- Build on dedicated build machine
- Test every release thoroughly
- Keep build scripts in version control
- Document any customizations
- Maintain user instructions

---

**Single-file installer is production-ready!** ??

*Last Updated: 2024*
*Status: ? COMPLETE*
*Version: 1.0.0*
