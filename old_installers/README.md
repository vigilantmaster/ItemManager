# ??? Old Installer Scripts

# ?? ARCHIVED INSTALLERS - DO NOT USE

## ? These scripts are deprecated and archived for reference only

---

## ?? Current Active Installer Location

**Please use:** `.\Installers\App\` ?

All current, maintained installers are located there:
- `CreateAppInstaller.ps1` - Standard installer with OCR
- `CreateInstallerWithoutOCR.ps1` - Lightweight without OCR  
- `CreateSimpleNSISInstaller.ps1` - Professional NSIS installer

**See:** [INSTALLER_DOCUMENTATION.md](../INSTALLER_DOCUMENTATION.md) for complete details

---

## Why These Were Deprecated:

**Archived Scripts in this directory:**
- `CreateCompleteSingleFile.ps1` - Complex, difficult to maintain
- `CreateIExpressInstaller.ps1` - Windows IExpress limitations
- `CreateSelfExtractingInstaller.ps1` - Overly complicated
- `CreateSimpleInstaller.ps1` - Superseded by NSIS version
- `CreateSingleEXE_IExpress.ps1` - IExpress issues
- `CreateSingleFileBatch.ps1` - Too basic
- `CreateSingleFileInstaller.ps1` - Maintenance nightmare
- `CreateSingleFileInstaller_Clean.ps1` - Still too complex
- `CreateTrueSingleFileInstaller.ps1` - Failed approach
- `CreatePackage.ps1` - Replaced by NSIS
- `CreatePortableInstaller.ps1` - Portable version deprecated
- `AutoInstall.ps1` - Auto-install not needed
- `Deploy.ps1` - Deployment automated differently
- `PrepareCompleteDeployment.ps1` - No longer used
- `VerifyInstaller.ps1` - Manual verification not needed
- `Deploy.bat` - Batch deployment deprecated
- `DeployOcrFix.bat` - OCR fixes integrated
- `Install.bat` - Replaced by NSIS installer

---

## ?? Lessons Learned:

1. **Simple is Better** - Complex installers are hard to maintain
2. **Use Established Tools** - NSIS is industry standard for a reason
3. **Avoid IExpress** - Windows built-in tool has too many limitations
4. **Don't Reinvent the Wheel** - Use proven solutions
5. **Centralize Installer Scripts** - Keep all active installers in one location

---

## ? Current Recommendation:

**Always use installers from `.\Installers\App\`**

### Standard Installation
```powershell
.\Installers\App\CreateAppInstaller.ps1
```

### Lightweight (No OCR)
```powershell
.\Installers\App\CreateInstallerWithoutOCR.ps1
```

### Professional NSIS
```powershell
.\Installers\App\CreateSimpleNSISInstaller.ps1
```

These provide:
- ? Professional installer
- ? .NET 8 auto-download/bundled
- ? Clean uninstall
- ? Registry integration
- ? Desktop shortcuts
- ? Easy to maintain
- ? Version managed from Directory.Build.props

---

## ? Can These Be Deleted?

**Yes, eventually.** They're kept for now in case we need to reference the approaches tried.

After a few months of successful use with the NSIS installer, these can be safely deleted.

---

**DO NOT USE THESE SCRIPTS - They are archived for historical reference only**
