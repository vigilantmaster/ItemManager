# ?? Quick Installer Guide

**ItemManager v1.6.0** | **Quick Reference**

---

## ? Recommended: Standard App Installer

### Build Command
```powershell
.\Installers\App\CreateAppInstaller.ps1
```

### Output
- **File:** `.\Installers\App\ItemManager_App_v1.6.0.exe`
- **Size:** ~7 MB (base) + optional OCR components
- **Includes:** Full features with OCR support

---

## ?? All Active Installers Location

**Primary Directory:** `.\Installers\App\`

All production installers are built and stored here:

| Installer | Script | Output |
|-----------|--------|--------|
| ? **Standard** | `CreateAppInstaller.ps1` | `ItemManager_App_v1.6.0.exe` |
| **No-OCR** | `CreateInstallerWithoutOCR.ps1` | `ItemManager_NoOCR_v1.6.0.exe` |
| **Simple NSIS** | `CreateSimpleNSISInstaller.ps1` | `..\SimpleNSIS\ItemManager_Setup_v1.6.0.exe` |

---

## ?? Complete Documentation

For detailed information about all installers, see:

**[INSTALLER_DOCUMENTATION.md](./INSTALLER_DOCUMENTATION.md)**

This document includes:
- ? Complete installer comparison
- ? Directory structure explanation
- ? Build instructions for all installers
- ? Version history
- ? Legacy installer information
- ? Deployment recommendations

---

## ?? Prerequisites

1. **NSIS:** https://nsis.sourceforge.io/
2. **.NET 8 SDK:** https://dotnet.microsoft.com/download/dotnet/8.0
3. **PowerShell:** 5.1 or higher (included in Windows 10/11)

---

## ?? Which Installer to Use?

### Standard App Installer ?
**Use when:** You need full OCR text scanning capabilities
```powershell
.\Installers\App\CreateAppInstaller.ps1
```

### No-OCR Installer
**Use when:** You want lightweight installation without OCR
```powershell
.\Installers\App\CreateInstallerWithoutOCR.ps1
```

### Simple NSIS Installer
**Use when:** You want professional UI with bundled .NET 8
```powershell
.\Installers\App\CreateSimpleNSISInstaller.ps1
```

---

## ?? Important Notes

### Do NOT Use:
- ? `.\NSISInstaller\` - Legacy, outdated
- ? `.\old_installers\` - Archived, reference only

### Always Use:
- ? `.\Installers\App\` - Current, maintained installers

---

## ?? Version Management

Version is managed in: `Directory.Build.props`

Update this to change version for all installers:
```xml
<AppVersion>1.6.0</AppVersion>
```

---

**Last Updated:** January 2025  
**Current Version:** 1.6.0
