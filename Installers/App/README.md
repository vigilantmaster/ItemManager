# ItemManager Installer Options
**Version 1.6.0** | **Official Installer Directory**

---

## ?? Overview

This directory (`.\Installers\App\`) is the **official location** for all ItemManager production installers. All installer scripts and executables should be built and stored here.

**For complete installer documentation, see: `..\..\INSTALLER_DOCUMENTATION.md`**

---

## ? Available Installers

### 1. **Standard App Installer** ? **RECOMMENDED**
**Script:** `CreateAppInstaller.ps1`  
**Output:** `ItemManager_App_v1.6.0.exe` (6.88 MB)

**Includes:**
- ? ItemManager v1.6.0 application
- ? .NET 8 Desktop Runtime
- ? OCR dependency checker (CheckAndInstallOcrDependencies.ps1)
- ? Optional: EasyOCR models (~100 MB if downloaded)
- ? Optional: Offline Python packages (if available)
- ? Full OCR text recognition capabilities

**Size:** Varies (7 MB base + optional OCR components)

**Best For:**
- Users who need OCR text scanning from product labels
- Users who want the complete feature set
- Environments where OCR functionality is required

**Usage:**
```powershell
.\Installers\App\CreateAppInstaller.ps1
```

---

### 2. **No-OCR Installer**
**Script:** `CreateInstallerWithoutOCR.ps1`  
**Output:** `ItemManager_NoOCR_v1.6.0.exe` (6.88 MB)

**Includes:**
- ? ItemManager v1.6.0 application (core features)
- ? .NET 8 Desktop Runtime
- ? No OCR dependency checker
- ? No EasyOCR models
- ? No Python packages
- ? No OCR setup or checks during installation

**Size:** Smaller (~7 MB)

**Best For:**
- Users who don't need OCR text scanning
- Faster, lightweight installations
- Environments where OCR is not required
- Quick deployments without extra dependencies
- Users who prefer minimal installations

**Usage:**
```powershell
.\Installers\App\CreateInstallerWithoutOCR.ps1
```

---

### 3. **Simple NSIS Installer** (New)
**Script:** `CreateSimpleNSISInstaller.ps1`  
**Output:** `..\SimpleNSIS\ItemManager_Setup_v1.6.0.exe` (16.86 MB)

**Includes:**
- ? ItemManager v1.6.0 application
- ? .NET 8 Desktop Runtime (bundled - 55.79 MB)
- ? User-friendly NSIS UI with modern interface
- ? Desktop and Start Menu shortcuts
- ? Uninstaller with option to keep user data
- ? No Llama Model (exceeds NSIS 4GB limit)

**Size:** Larger (~17 MB with bundled .NET)

**Best For:**
- Professional-looking installer with modern UI
- Single-file deployment with no separate .NET download
- Users who prefer GUI-based installers
- Distribution to non-technical users

**Usage:**
```powershell
.\Installers\App\CreateSimpleNSISInstaller.ps1
```

---

## ?? Feature Comparison

| Feature | Standard Installer | No-OCR Installer | Simple NSIS |
|---------|-------------------|------------------|-------------|
| Item Management | ? | ? | ? |
| Image Capture | ? | ? | ? |
| Webcam Support | ? | ? | ? |
| Image Cropping | ? | ? | ? |
| Excel Integration | ? | ? | ? |
| Inventory Tracking | ? | ? | ? |
| Search & Filter | ? | ? | ? |
| Autocomplete | ? | ? | ? |
| Gemini Value Search | ? | ? | ? |
| OCR Text Scanning | ? | ? | ? |
| Python/EasyOCR | ? | ? | ? |
| .NET 8 Bundled | ? | ? | ? |
| Modern UI | ?? Basic | ?? Basic | ? |
| Installer Size | ~7 MB | ~7 MB | ~17 MB |
| Installation Speed | Fast | Fastest | Medium |
| OCR Setup Required | Yes | No | Yes |

---

## ?? Installation Instructions

### Prerequisites
- Windows 10/11
- NSIS installed ([Download NSIS](https://nsis.sourceforge.io/))
- PowerShell 5.1 or higher

### Building Standard Installer
1. Open PowerShell in the project root
2. Run: `.\Installers\App\CreateAppInstaller.ps1`
3. Installer will be created: `.\Installers\App\ItemManager_App_v1.6.0.exe`

### Building No-OCR Installer
1. Open PowerShell in the project root
2. Run: `.\Installers\App\CreateInstallerWithoutOCR.ps1`
3. Installer will be created: `.\Installers\App\ItemManager_NoOCR_v1.6.0.exe`

### Building Simple NSIS Installer
1. Open PowerShell in the project root
2. Run: `.\Installers\App\CreateSimpleNSISInstaller.ps1`
3. Installer will be created: `..\SimpleNSIS\ItemManager_Setup_v1.6.0.exe`
4. Explorer will open showing the installer file

---

## ?? Which Installer Should I Choose?

### Choose **Standard Installer** if you:
- Need to scan product labels or text from images
- Want the complete feature set
- Don't mind a larger download size (with OCR models)
- Are okay with additional OCR setup steps

### Choose **No-OCR Installer** if you:
- Don't need text scanning capabilities
- Want a quick, lightweight installation
- Prefer to manually enter item information
- Want to avoid Python/OCR dependencies
- Need a faster deployment

### Choose **Simple NSIS Installer** if you:
- Want a professional installer with modern UI
- Need to distribute to non-technical users
- Want to include .NET 8 in a single file
- Prefer no separate .NET download/installation

---

## ?? Post-Installation

### Standard Installer
After installation:
1. Launch ItemManager from Start Menu or Desktop
2. Go to **Tools** tab to set up OCR (if desired)
3. Follow prompts to install Python packages if needed
4. Start managing your inventory!

### No-OCR Installer
After installation:
1. Launch ItemManager from Start Menu or Desktop
2. Start managing your inventory immediately!
3. OCR features will not be available (this is expected)

### Simple NSIS Installer
After installation:
1. Launch ItemManager from Start Menu or Desktop
2. .NET 8 is already installed (bundled in installer)
3. Set up OCR if desired via Tools tab
4. Start managing your inventory!

---

## ??? Uninstallation

All installers create standard Windows uninstallers:
- **Control Panel** ? Programs ? Uninstall ItemManager
- **Start Menu** ? ItemManager ? Uninstall
- Run `Uninstall.exe` from installation directory

**Note:** Simple NSIS installer will ask if you want to keep user data during uninstallation.

---

## ??? Technical Details

### Installation Location
All installers install to: `%LOCALAPPDATA%\ItemManager`
- No admin privileges required
- Per-user installation

### Version Management
- Version is read from `Directory.Build.props`
- Update `<AppVersion>` to change version for all installers

### .NET 8 Runtime
- **Standard/No-OCR:** Downloads if not present on target machine
- **Simple NSIS:** Bundled in installer (55.79 MB)

### OCR Components
- **EasyOCR Models:** ~100 MB, optional
- **Python Packages:** Varies, optional for offline installations
- Can be pre-downloaded with: `.\utilities\DownloadEasyOcrModels.ps1`

---

## ?? Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.6.0 | Jan 2025 | Fixed Find Value image display, UI improvements |
| 1.5.0 | Dec 2024 | Added Gemini value search feature |
| 1.4.1 | Nov 2024 | OCR enhancements, bug fixes |
| 1.4.0 | Oct 2024 | Added No-OCR installer option |

---

## ?? Additional Documentation

- **Complete Installer Docs:** `..\..\INSTALLER_DOCUMENTATION.md`
- **Release Notes:** `..\..\VERSION_1.6.0_RELEASE_NOTES.md`
- **Quick Start:** `..\..\QUICK_START_VALUE_SEARCH.md`

---

## ?? Support

For issues or questions:
1. Check `..\..\INSTALLER_DOCUMENTATION.md` for comprehensive documentation
2. Review `..\..\docs\` for feature-specific documentation
3. Check release notes for known issues

### No-OCR Installer Build Process
1. Builds application in Release mode
2. Copies all application files
3. **Explicitly excludes** OCR-related files:
   - `Resources\EasyOCR\*`
   - `Resources\PythonPackages\*`
   - `CheckAndInstallOcrDependencies.ps1`
   - `InstallOfflineOcrPackages.ps1`
4. Creates NSIS installer without OCR references
5. Installation message excludes OCR setup instructions

---

## Troubleshooting

### NSIS Not Found
If you see "NSIS not found" error:
1. Download NSIS from https://nsis.sourceforge.io/
2. Install with default options
3. Restart PowerShell
4. Try building installer again

### Build Failed
If application build fails:
1. Ensure .NET 8 SDK is installed
2. Run `dotnet build ItemManager\ItemManager.csproj -c Release` manually
3. Check for any compilation errors
4. Fix errors and try again

---

## Version Information

- **Application Version:** 1.4.0
- **Target Framework:** .NET 8
- **Installer Technology:** NSIS
- **Created:** January 2025
