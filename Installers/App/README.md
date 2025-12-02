# ItemManager Installer Options

## Available Installers

ItemManager provides two installer options to meet different user needs:

### 1. Standard Installer (CreateAppInstaller.ps1)
**File Output:** `ItemManager_App_v1.4.0.exe`

**Includes:**
- ? ItemManager v1.4.0 application
- ? .NET 8 Desktop Runtime
- ? OCR dependency checker (CheckAndInstallOcrDependencies.ps1)
- ? Optional: EasyOCR models (~100 MB if downloaded)
- ? Optional: Offline Python packages (if available)
- ? Full OCR text recognition capabilities

**Size:** Larger (~150-250 MB with OCR components)

**Best For:**
- Users who need OCR text scanning from product labels
- Users who want the complete feature set
- Environments where OCR functionality is required

**Usage:**
```powershell
.\Installers\App\CreateAppInstaller.ps1
```

---

### 2. No-OCR Installer (CreateInstallerWithoutOCR.ps1) ? NEW
**File Output:** `ItemManager_NoOCR_v1.4.0.exe`

**Includes:**
- ? ItemManager v1.4.0 application (core features)
- ? .NET 8 Desktop Runtime
- ? No OCR dependency checker
- ? No EasyOCR models
- ? No Python packages
- ? No OCR setup or checks during installation

**Size:** Smaller (~50-80 MB)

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

## Feature Comparison

| Feature | Standard Installer | No-OCR Installer |
|---------|-------------------|------------------|
| Item Management | ? | ? |
| Image Capture | ? | ? |
| Webcam Support | ? | ? |
| Image Cropping | ? | ? |
| Excel Integration | ? | ? |
| Inventory Tracking | ? | ? |
| Search & Filter | ? | ? |
| Autocomplete | ? | ? |
| OCR Text Scanning | ? | ? |
| Python/EasyOCR | ? | ? |
| Installer Size | Larger | Smaller |
| Installation Speed | Slower | Faster |
| OCR Setup Required | Yes | No |

---

## Installation Instructions

### Prerequisites
- Windows 10/11
- NSIS installed ([Download NSIS](https://nsis.sourceforge.io/))
- PowerShell 5.1 or higher

### Building Standard Installer
1. Open PowerShell in the project root
2. Run: `.\Installers\App\CreateAppInstaller.ps1`
3. Installer will be created: `.\Installers\App\ItemManager_App_v1.4.0.exe`

### Building No-OCR Installer
1. Open PowerShell in the project root
2. Run: `.\Installers\App\CreateInstallerWithoutOCR.ps1`
3. Installer will be created: `.\Installers\App\ItemManager_NoOCR_v1.4.0.exe`

---

## Which Installer Should I Choose?

### Choose **Standard Installer** if you:
- Need to scan product labels or text from images
- Want the complete feature set
- Don't mind a larger download size
- Are okay with additional OCR setup steps

### Choose **No-OCR Installer** if you:
- Don't need text scanning capabilities
- Want a quick, lightweight installation
- Prefer to manually enter item information
- Want to avoid Python/OCR dependencies
- Need a faster deployment

---

## Post-Installation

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

---

## Uninstallation

Both installers create standard Windows uninstallers:
- **Control Panel** ? Programs ? Uninstall ItemManager
- **Start Menu** ? ItemManager ? Uninstall
- Run `Uninstall.exe` from installation directory

---

## Technical Details

### Standard Installer Build Process
1. Builds application in Release mode
2. Copies all application files
3. Includes OCR dependency checker
4. Optionally includes EasyOCR models
5. Optionally includes Python packages
6. Creates NSIS installer with OCR references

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
