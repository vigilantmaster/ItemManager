# ItemManager Installer Documentation
**Version 1.6.0**  
**Last Updated:** January 2025

---

## ?? Table of Contents
1. [Overview](#overview)
2. [Current Active Installers](#current-active-installers)
3. [Installer Comparison](#installer-comparison)
4. [Directory Structure](#directory-structure)
5. [Usage Instructions](#usage-instructions)
6. [Version History](#version-history)
7. [Legacy Installers](#legacy-installers)

---

## ?? Overview

ItemManager provides multiple installer options to accommodate different deployment scenarios. This document describes all available installers and identifies which ones are currently active and recommended for use.

---

## ? Current Active Installers

### **PRIMARY INSTALLER LOCATION: `.\Installers\App\`**

This is the **official installer directory** for ItemManager. All production installers should be built and stored here.

### 1. **Standard App Installer** ? **RECOMMENDED**
- **Script:** `.\Installers\App\CreateAppInstaller.ps1`
- **Output:** `ItemManager_App_v{VERSION}.exe`
- **Latest:** `ItemManager_App_v1.6.0.exe` (6.88 MB)
- **Status:** ? **ACTIVE - PRIMARY INSTALLER**

**Includes:**
- ? ItemManager v1.6.0 application
- ? .NET 8 Desktop Runtime (auto-installs if missing)
- ? OCR dependency checker (CheckAndInstallOcrDependencies.ps1)
- ? Optional: EasyOCR models (~100 MB if pre-downloaded)
- ? Optional: Offline Python packages (if available)
- ? Full OCR text recognition capabilities with YOLO

**Best For:**
- Standard deployments with OCR support
- Users who need text scanning from product labels
- Complete feature set installations

**Build Command:**
```powershell
.\Installers\App\CreateAppInstaller.ps1
```

---

### 2. **No-OCR App Installer**
- **Script:** `.\Installers\App\CreateInstallerWithoutOCR.ps1`
- **Output:** `ItemManager_NoOCR_v{VERSION}.exe`
- **Latest:** `ItemManager_NoOCR_v1.6.0.exe` (6.88 MB)
- **Status:** ? **ACTIVE - LIGHTWEIGHT OPTION**

**Includes:**
- ? ItemManager v1.6.0 application (core features)
- ? .NET 8 Desktop Runtime (auto-installs if missing)
- ? No OCR dependency checker
- ? No EasyOCR models
- ? No Python packages

**Best For:**
- Lightweight installations
- Users who don't need OCR functionality
- Quick deployments
- Environments without Python requirements

**Build Command:**
```powershell
.\Installers\App\CreateInstallerWithoutOCR.ps1
```

---

### 3. **Simple NSIS Installer** (Alternative)
- **Script:** `.\CreateSimpleNSISInstaller.ps1` (root directory)
- **Output:** `.\SimpleNSIS\ItemManager_Setup_v{VERSION}.exe`
- **Latest:** `ItemManager_Setup_v1.6.0.exe` (16.86 MB)
- **Status:** ? **ACTIVE - ALTERNATIVE INSTALLER**

**Includes:**
- ? ItemManager v1.6.0 application
- ? .NET 8 Desktop Runtime (55.79 MB - embedded)
- ? User-friendly NSIS UI with modern interface
- ? Desktop and Start Menu shortcuts
- ? Uninstaller with option to keep user data
- ? No Llama Model (exceeds NSIS 4GB limit)

**Best For:**
- Professional-looking installer with modern UI
- Includes bundled .NET 8 runtime (no separate download)
- Single-file deployment
- Users who prefer GUI-based installers

**Build Command:**
```powershell
.\CreateSimpleNSISInstaller.ps1
```

---

## ?? Installer Comparison

| Feature | Standard App | No-OCR App | Simple NSIS |
|---------|--------------|------------|-------------|
| **Location** | `.\Installers\App\` | `.\Installers\App\` | `.\SimpleNSIS\` |
| **Size** | ~7 MB | ~7 MB | ~17 MB |
| **OCR Support** | ? Yes | ? No | ? Yes |
| **.NET 8 Bundled** | ? Downloads if needed | ? Downloads if needed | ? Included |
| **Modern UI** | ?? Basic | ?? Basic | ? NSIS MUI2 |
| **EasyOCR Models** | Optional | ? No | ? No |
| **Python Packages** | Optional | ? No | ? No |
| **Uninstaller** | ? Yes | ? Yes | ? Yes |
| **Shortcuts** | ? Yes | ? Yes | ? Yes |
| **Install Location** | `%LOCALAPPDATA%` | `%LOCALAPPDATA%` | `%LOCALAPPDATA%` |
| **Admin Required** | ? No | ? No | ? No |
| **Build Tool** | NSIS | NSIS | NSIS |
| **Status** | ? Primary | ? Active | ? Active |

---

## ?? Directory Structure

```
ItemManager/
?
??? Installers/
?   ??? App/                                    ? PRIMARY INSTALLER LOCATION
?       ??? CreateAppInstaller.ps1              ? Build standard installer
?       ??? CreateInstallerWithoutOCR.ps1       ? Build no-OCR installer
?       ??? ItemManager_App_v1.6.0.exe          ? Latest standard installer
?       ??? ItemManager_NoOCR_v1.6.0.exe        ? Latest no-OCR installer
?       ??? README.md                           ? Directory-specific docs
?
??? CreateSimpleNSISInstaller.ps1               ? Alternative NSIS installer
?
??? SimpleNSIS/                                 ? Output directory for Simple NSIS
?   ??? ItemManager_Setup_v1.6.0.exe            ? Generated installer
?   ??? installer.nsi                           ? Generated NSIS script
?   ??? Files/                                  ? Temporary build files
?   ??? museum.ico                              ? App icon
?
??? NSISInstaller/                              ?? LEGACY - DO NOT USE
?   ??? ItemManager.nsi                         ? Old NSIS script
?
??? old_installers/                             ?? ARCHIVED - REFERENCE ONLY
?   ??? CreateIExpressInstaller.ps1
?   ??? CreatePortableInstaller.ps1
?   ??? CreateSelfExtractingInstaller.ps1
?   ??? CreateSimpleInstaller.ps1
?   ??? CreateSingleFileInstaller.ps1
?   ??? CreateSingleFileInstaller_Clean.ps1
?   ??? CreateTrueSingleFileInstaller.ps1
?   ??? VerifyInstaller.ps1
?
??? utilities/                                  ??? BUILD UTILITIES
    ??? BuildCompleteInstaller.ps1              ? Legacy: Build with Llama model
    ??? SetupDotNet8Resource.ps1                ? Download .NET 8 runtime
    ??? CheckAndInstallOcrDependencies.ps1      ? OCR dependency checker
```

---

## ?? Usage Instructions

### Building Standard App Installer (Recommended)

1. **Prepare Build Environment:**
   ```powershell
   # Ensure you're in the project root
   cd C:\Users\vigil\OneDrive\Projects\ItemManager
   
   # Verify NSIS is installed
   Test-Path "C:\Program Files (x86)\NSIS\makensis.exe"
   ```

2. **Optional: Download EasyOCR Models** (for offline OCR support)
   ```powershell
   .\utilities\DownloadEasyOcrModels.ps1
   ```

3. **Build Installer:**
   ```powershell
   .\Installers\App\CreateAppInstaller.ps1
   ```

4. **Output Location:**
   ```
   .\Installers\App\ItemManager_App_v1.6.0.exe
   ```

---

### Building No-OCR Installer (Lightweight)

1. **Navigate to Project Root:**
   ```powershell
   cd C:\Users\vigil\OneDrive\Projects\ItemManager
   ```

2. **Build Installer:**
   ```powershell
   .\Installers\App\CreateInstallerWithoutOCR.ps1
   ```

3. **Output Location:**
   ```
   .\Installers\App\ItemManager_NoOCR_v1.6.0.exe
   ```

---

### Building Simple NSIS Installer (Alternative)

1. **Navigate to Project Root:**
   ```powershell
   cd C:\Users\vigil\OneDrive\Projects\ItemManager
   ```

2. **Build Installer:**
   ```powershell
   .\CreateSimpleNSISInstaller.ps1
   ```
   
   - Script automatically downloads .NET 8 if not present
   - Creates installer with bundled runtime
   - Opens Explorer to show output file

3. **Output Location:**
   ```
   .\SimpleNSIS\ItemManager_Setup_v1.6.0.exe
   ```

---

## ?? Version History

### v1.6.0 (Current)
- **Release Date:** January 2025
- **Changes:**
  - Fixed image display in Find Value tab
  - Updated all installers to version 1.6.0
  - Improved Gemini value search feature
  - Enhanced UI encoding
- **Installers:**
  - ? `ItemManager_App_v1.6.0.exe` (6.88 MB)
  - ? `ItemManager_NoOCR_v1.6.0.exe` (6.88 MB)
  - ? `ItemManager_Setup_v1.6.0.exe` (16.86 MB)

### v1.5.0
- **Changes:**
  - Added Gemini value search feature
  - Improved crop selection persistence
  - Enhanced autocomplete functionality
- **Installers:**
  - ? `ItemManager_App_v1.5.0.exe` (5.46 MB)
  - ? `ItemManager_NoOCR_v1.5.0.exe` (5.46 MB)

### v1.4.1
- **Changes:**
  - Bug fixes and stability improvements
  - OCR enhancements
- **Installers:**
  - ? `ItemManagerv1.4.1.exe` (5.46 MB)

---

## ??? Legacy Installers

### ?? Old Installer Scripts (`old_installers/`)

These scripts are **ARCHIVED** and should **NOT** be used for production builds. They are kept for reference only.

| Script | Status | Reason Deprecated |
|--------|--------|-------------------|
| CreateIExpressInstaller.ps1 | ? Deprecated | Replaced by NSIS installers |
| CreatePortableInstaller.ps1 | ? Deprecated | Not maintained |
| CreateSelfExtractingInstaller.ps1 | ? Deprecated | NSIS provides better compression |
| CreateSimpleInstaller.ps1 | ? Deprecated | Superseded by CreateAppInstaller.ps1 |
| CreateSingleFileInstaller.ps1 | ? Deprecated | Multiple versions, outdated |
| CreateSingleFileInstaller_Clean.ps1 | ? Deprecated | Superseded by CreateAppInstaller.ps1 |
| CreateTrueSingleFileInstaller.ps1 | ? Deprecated | Superseded by CreateAppInstaller.ps1 |
| VerifyInstaller.ps1 | ?? Reference Only | For testing old installers |

### ?? NSISInstaller Directory

- **Location:** `.\NSISInstaller\`
- **Status:** ? **LEGACY - DO NOT USE**
- **Reason:** Replaced by `.\Installers\App\` and `.\CreateSimpleNSISInstaller.ps1`
- **Contents:** Old NSIS script (`ItemManager.nsi`) that is no longer maintained

---

## ?? Deployment Recommendations

### For Standard Users
? **Use:** `.\Installers\App\CreateAppInstaller.ps1`
- Full feature set including OCR
- Professional installation experience
- Automatic dependency management

### For Lightweight Deployments
? **Use:** `.\Installers\App\CreateInstallerWithoutOCR.ps1`
- Smaller download size
- Faster installation
- No OCR dependencies

### For Professional Distributions
? **Use:** `.\CreateSimpleNSISInstaller.ps1`
- Modern NSIS installer UI
- Bundled .NET 8 runtime
- Single-file distribution
- Best end-user experience

---

## ??? Build Prerequisites

### Required Software
1. **NSIS (Nullsoft Scriptable Install System)**
   - Version: 3.x or higher
   - Download: https://nsis.sourceforge.io/
   - Install Location: `C:\Program Files (x86)\NSIS\`

2. **.NET 8 SDK**
   - Required for building the application
   - Download: https://dotnet.microsoft.com/download/dotnet/8.0

3. **PowerShell**
   - Version: 5.1 or higher
   - Included with Windows 10/11

### Optional Components
- **EasyOCR Models:** Download with `.\utilities\DownloadEasyOcrModels.ps1`
- **Python Packages:** For offline OCR installations

---

## ?? Support

For issues or questions about installers:
1. Check this documentation first
2. Review `.\Installers\App\README.md` for specific installer details
3. Check `.\docs\` for feature-specific documentation

---

## ?? Notes

### NSIS 4GB File Size Limit
- NSIS has a maximum file size limit of 4GB per file
- Large AI models (Llama) cannot be included directly
- Workaround: Models are downloaded on first use or deployed separately

### Version Management
- All installer versions are managed through `Directory.Build.props`
- Update `<AppVersion>` in `Directory.Build.props` to update all installers
- Build scripts automatically read version from this file

### Cleanup
To clean up old build artifacts:
```powershell
Remove-Item .\SimpleNSIS\Files -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item .\Installers\App\Temp -Recurse -Force -ErrorAction SilentlyContinue
```

---

**Document Version:** 1.0  
**Last Updated:** January 2025  
**Maintained By:** ItemManager Development Team
