# Quick Installer Test - Options

## Current Status:
? NSIS installed
? WiX Toolset NOT installed
? Model ready (5 files)

## Option 1: Test App Installer Only (READY NOW)

This will work immediately since NSIS is installed.

**Build app installer:**
```powershell
.\Installers\App\CreateAppInstaller.ps1
```

**Result:**
- ItemManager_App_v1.1.0.exe (75 MB)
- Works without WiX
- Can test right away

**Then test:**
1. Run the installer
2. Install on your machine
3. Verify it works

---

## Option 2: Install WiX Then Build All Three

**Install WiX Toolset:**

**Method A - Chocolatey (easiest):**
```powershell
choco install wixtoolset
```

**Method B - Manual Download:**
1. Go to: https://wixtoolset.org/releases/
2. Download: WiX Toolset v3.11.2
3. Run installer
4. Restart PowerShell

**Then build all three:**
```powershell
.\Installers\BuildAllInstallers.ps1
```

---

## Recommendation:

**For quick testing: Use Option 1**
- Build app installer now (works immediately)
- Test installation
- Install WiX later for full system

**For complete system: Use Option 2**
- Install WiX first
- Build all three installers
- Full deployment package

---

## What would you like to do?

1. Test app installer now (no WiX needed)
2. Install WiX first, then build all three
3. Skip for now
