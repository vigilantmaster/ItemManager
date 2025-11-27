# ?? Utility Scripts

This folder contains utility scripts for development and maintenance tasks.

## PowerShell Scripts

### `SetupDotNet8Resource.ps1`
**Purpose:** Download .NET 8 Desktop Runtime for installer  
**Usage:** `.\utilities\SetupDotNet8Resource.ps1`

**What it does:**
- Downloads .NET 8 runtime (~56 MB)
- Saves to: `ItemManager\Resources\Prerequisites\`
- Used by installer for offline .NET installation

**When to run:**
- Before building installer for distribution
- If .NET runtime is missing
- To update to newer .NET 8 version

---

### `CheckDotNet.ps1`
**Purpose:** Verify .NET 8 installation  
**Usage:** `.\utilities\CheckDotNet.ps1`

**What it does:**
- Checks if .NET 8 is installed
- Shows installed versions
- Verifies Desktop Runtime availability

**When to run:**
- Troubleshooting runtime issues
- Before building project
- After .NET updates

---

### `CleanRepoWithBFG.ps1`
**Purpose:** Automated repository cleanup with BFG  
**Usage:** `.\utilities\CleanRepoWithBFG.ps1`

**What it does:**
- Downloads BFG tool
- Removes large files from history
- Cleans git repository
- Reduces repo size

**When to run:**
- Repository too large
- Need to remove accidentally committed files
- Git push fails due to size

**?? Warning:** Creates backup before running!

---

### `DownloadTessData.ps1`
**Purpose:** Download Tesseract OCR language data  
**Usage:** `.\utilities\DownloadTessData.ps1`

**What it does:**
- Downloads Tesseract eng.traineddata
- Places in correct directory
- Enables Tesseract OCR (deprecated)

**Status:** ?? Deprecated (Llama OCR is now primary)

---

## Batch Files

### `CheckInstallerTools.bat`
**Purpose:** Verify NSIS installer is available  
**Usage:** Double-click or `.\utilities\CheckInstallerTools.bat`

**What it does:**
- Checks if NSIS is installed
- Shows NSIS location
- Verifies makensis.exe exists

**When to run:**
- Before building installer
- Troubleshooting installer build

---

### `CheckOcrStatus.bat`
**Purpose:** Check OCR provider availability  
**Usage:** Double-click or `.\utilities\CheckOcrStatus.bat`

**What it does:**
- Checks Python installation
- Verifies Llama model location
- Shows OCR provider status

**When to run:**
- OCR not working
- After Python setup
- Before first scan

---

## Quick Reference

### Most Common Commands:

```powershell
# Download .NET 8 for installer
.\utilities\SetupDotNet8Resource.ps1

# Check if .NET 8 is installed
.\utilities\CheckDotNet.ps1

# Clean up repository
.\utilities\CleanRepoWithBFG.ps1

# Verify NSIS is ready
.\utilities\CheckInstallerTools.bat

# Check OCR status
.\utilities\CheckOcrStatus.bat
```

---

## Usage from Main Scripts

### From `CreateSimpleNSISInstaller.ps1`:
```powershell
# Error message references:
Write-Host "You can manually run: .\utilities\SetupDotNet8Resource.ps1"
```

The installer script auto-downloads .NET 8, but suggests running the utility script if it fails.

---

## Adding New Utilities

To add a new utility script:

1. **Create the script:**
   ```powershell
   # Save to utilities/YourScript.ps1
   Write-Host "Your utility here"
   ```

2. **Document it:**
   - Add section to this README
   - Describe purpose and usage

3. **Reference it:**
   - Update main scripts if needed
   - Add to documentation

---

## File Locations

```
utilities/
??? SetupDotNet8Resource.ps1    ? .NET 8 download
??? CheckDotNet.ps1             ? .NET verification
??? CleanRepoWithBFG.ps1        ? Git cleanup
??? DownloadTessData.ps1        ? Tesseract data (deprecated)
??? CheckInstallerTools.bat     ? NSIS check
??? CheckOcrStatus.bat          ? OCR status
??? README.md                   ? This file
```

---

## Related Documentation

- **Installer Guide:** `docs/NSIS_QUICK_START.md`
- **.NET 8 Setup:** `docs/DOTNET8_AUTO_DOWNLOAD_COMPLETE.md`
- **Git Cleanup:** `docs/BFG_QUICK_START.md`
- **OCR Setup:** `docs/LLAMA_11B_LAPTOP_SWITCH.md`

---

## Troubleshooting

### PowerShell execution policy:
```powershell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Script not found:
```
Make sure you're in the project root directory when running scripts.
Use relative paths: .\utilities\ScriptName.ps1
```

### Permission errors:
```
Run PowerShell as Administrator if needed.
```

---

**These utilities keep your development workflow smooth and organized!** ??

**Last Updated:** November 26, 2025
