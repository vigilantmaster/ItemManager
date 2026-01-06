# ?? INSTALLER LOCATION NOTICE

## Use This Installer Script

**? CORRECT:** `Installers\App\CreateSimpleNSISInstaller.ps1`

This is the **official, maintained** installer script for ItemManager.

## Do NOT Use

**? WRONG:** `CreateSimpleNSISInstaller.ps1` (in root directory)

The root copy is kept for backwards compatibility only and may be outdated.

---

## How to Create Installer

### Option 1: Run from Installers\App
```powershell
cd Installers\App
.\CreateSimpleNSISInstaller.ps1
```

### Option 2: Run from Root with Full Path
```powershell
.\Installers\App\CreateSimpleNSISInstaller.ps1
```

---

## Current Version

**Version:** 1.6.1  
**Updated:** January 2025  
**Output:** `SimpleNSIS\ItemManager_Setup_v1.6.1.exe`

---

## What This Script Does

1. ? Builds ItemManager in Release mode
2. ? Downloads/includes .NET 8 Desktop Runtime
3. ? Copies all application files
4. ? Includes Tesseract OCR data
5. ? Creates NSIS installer with:
   - App close detection
   - Desktop shortcut
   - Start Menu shortcuts
   - Uninstaller
   - Registry entries
6. ? Opens Explorer to show the installer

---

## Directory Structure

```
ItemManager/
??? Installers/
?   ??? App/
?       ??? CreateSimpleNSISInstaller.ps1  ? USE THIS ONE ?
?
??? CreateSimpleNSISInstaller.ps1  ? OLD (backwards compat only) ?
```

---

## Version History

- **1.6.1** - Fixed Gemini API endpoint, Find Value crop fixes
- **1.6.0** - Added Gemini value search feature
- **1.5.0** - Previous stable release

---

## See Also

- `Installers\App\README.md` - Detailed installer documentation
- `INSTALLER_DOCUMENTATION.md` - Complete installer guide
- `VERSION_1.6.1_RELEASE_NOTES.md` - Release notes

---

**Always use the installer in `Installers\App\` for releases!** ?
