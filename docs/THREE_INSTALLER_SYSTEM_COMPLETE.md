# ?? THREE-INSTALLER SYSTEM - COMPLETE SOLUTION!

## ? OVERVIEW:

We've created a **professional three-installer system** that overcomes NSIS limitations and provides maximum flexibility!

---

## ?? THE THREE INSTALLERS:

### **1. App Installer** (NSIS - 75 MB)
- **File:** `Installers\App\ItemManager_App_v1.1.0.exe`
- **Technology:** NSIS
- **Contents:** ItemManager app + .NET 8 Runtime
- **Use:** Quick app deployment, updates

### **2. Model Installer** (WiX - 20 GB)
- **File:** `Installers\Model\ItemManager_Model_v1.1.0.msi`
- **Technology:** WiX Toolset (handles files >4GB!)
- **Contents:** Llama 11B Vision Model
- **Use:** Model deployment, shared installations

### **3. Combined Launcher** (Interactive)
- **File:** `Installers\Combined\Setup.bat`
- **Technology:** Batch script launcher
- **Contents:** Both installers + smart menu
- **Use:** One-click complete setup

---

## ?? BUILDING INSTALLERS:

### **Quick Start:**
```powershell
# Build all three at once
.\Installers\BuildAllInstallers.ps1

# Choose option 1 (All three installers)
```

### **Individual Builds:**
```powershell
# App only (quick)
.\Installers\App\CreateAppInstaller.ps1

# Model only (takes time)
.\Installers\Model\CreateModelInstaller.ps1

# Combined launcher
.\Installers\Combined\CreateCombinedLauncher.ps1
```

---

## ?? INSTALLER SIZES:

| Installer | Size | Build Time | Transfer Time |
|-----------|------|------------|---------------|
| **App** | 75 MB | ~30 sec | ~10 sec (USB 3.0) |
| **Model** | ~20 GB | ~5 min | ~3-5 min (USB 3.0) |
| **Combined** | ~20 GB | N/A | ~5 min |

---

## ?? DEPLOYMENT SCENARIOS:

### **Scenario 1: Complete Setup (Single Machine)**

**Best for:** Offline machines, complete installations

**Steps:**
1. Copy `Installers\Combined\` folder to target
2. Run `Setup.bat`
3. Choose option 1 (Complete Setup)
4. Done! (~10-15 minutes)

**Result:** Fully functional ItemManager with model

---

### **Scenario 2: Quick App Deployment**

**Best for:** Fast deployment, network share model

**Steps:**
1. Copy `ItemManager_App_v1.1.0.exe` to target (75 MB)
2. Run installer
3. Set `LLAMA_MODEL_PATH` to network share
4. Done! (~2 minutes)

**Result:** App installed, uses shared model

---

### **Scenario 3: Multiple Machines**

**Best for:** Office/lab with multiple workstations

**Steps:**
1. Install app on each machine (75 MB each)
2. Install model once on file server
3. Set environment variable on each machine:
   ```powershell
   [System.Environment]::SetEnvironmentVariable(
       'LLAMA_MODEL_PATH',
       '\\Server\Share\LlamaModel',
       'User'
   )
   ```

**Result:** All machines use one shared model

---

### **Scenario 4: App Update**

**Best for:** Updating app without touching model

**Steps:**
1. Copy new `ItemManager_App_v1.1.0.exe`
2. Run installer (overwrites app)
3. Model remains untouched

**Result:** Updated app, same model

---

## ?? KEY ADVANTAGES:

### **vs Single Large Installer:**
? **App updates** without re-transferring 20 GB  
? **Quick deployment** with network share  
? **Flexible** for different scenarios  
? **No 4GB NSIS limit** (WiX handles large files)  

### **vs Manual Copy:**
? **Professional** MSI installer  
? **Proper uninstall** support  
? **Registry entries** for tracking  
? **User-friendly** with Setup.bat  

---

## ?? TECHNICAL DETAILS:

### **App Installer (NSIS):**
- **Installs to:** `%LOCALAPPDATA%\ItemManager\`
- **Includes:** App, .NET 8, Python script
- **Registry:** `HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager`
- **Shortcuts:** Desktop, Start Menu
- **Size limit:** No problem (75 MB << 4GB)

### **Model Installer (WiX):**
- **Installs to:** `%LOCALAPPDATA%\llama\LlamaModel\`
- **Includes:** All 5 model files + configs
- **Technology:** WiX 3.11 (handles files >4GB)
- **Format:** MSI (Windows Installer)
- **Compression:** None (faster, model already compressed)

### **Combined Launcher:**
- **Detects:** Existing installations
- **Smart:** Can skip components
- **Progress:** Shows installation steps
- **Interactive:** User chooses what to install

---

## ?? PREREQUISITES:

### **For Building:**
- **NSIS:** https://nsis.sourceforge.io/
- **WiX Toolset:** https://wixtoolset.org/
- Or: `choco install nsis wixtoolset`

### **For Using:**
- **Target machine:** Windows 10/11
- **Disk space:** 25 GB free (for complete install)
- **.NET 8:** Included in app installer
- **Python:** Required for model usage (torch, transformers, Pillow)

---

## ?? BUILD WORKFLOW:

```
Dev Machine:
  1. Run BuildAllInstallers.ps1
     ?
  2. Choose build option
     ?
  3. Wait for build
     ?
  4. Verify installers created
     ?
  5. Copy Combined\ folder to USB/network
     
Target Machine:
  1. Run Setup.bat
     ?
  2. Choose installation option
     ?
  3. Wait for installation
     ?
  4. Launch ItemManager
     ?
  5. ? Done!
```

---

## ? VERIFICATION:

### **After Building:**
```powershell
# Check all installers exist
Test-Path ".\Installers\App\ItemManager_App_v1.1.0.exe"
Test-Path ".\Installers\Model\ItemManager_Model_v1.1.0.msi"
Test-Path ".\Installers\Combined\Setup.bat"

# Check sizes
(Get-Item ".\Installers\App\ItemManager_App_v1.1.0.exe").Length / 1MB
(Get-Item ".\Installers\Model\ItemManager_Model_v1.1.0.msi").Length / 1GB
```

### **After Installing:**
```powershell
# On target machine
# Check app
Test-Path "$env:LOCALAPPDATA\ItemManager\ItemManager.exe"

# Check model
Test-Path "$env:LOCALAPPDATA\llama\LlamaModel\config.json"

# Run test
.\utilities\TestLlamaSetup_TargetMachine.ps1
```

---

## ?? FILES CREATED:

```
Installers\
??? BuildAllInstallers.ps1              (Master build script)
?
??? App\
?   ??? CreateAppInstaller.ps1         (App installer builder)
?   ??? ItemManager_App_v1.1.0.exe     (Generated)
?
??? Model\
?   ??? CreateModelInstaller.ps1       (Model installer builder)
?   ??? ModelInstaller.wxs             (WiX source)
?   ??? ItemManager_Model_v1.1.0.msi   (Generated)
?
??? Combined\
    ??? CreateCombinedLauncher.ps1     (Launcher builder)
    ??? Setup.bat                       (Generated)
    ??? ItemManager_App_v1.1.0.exe     (Copied)
    ??? ItemManager_Model_v1.1.0.msi   (Copied)
    ??? README.txt                      (Generated)
```

---

## ?? TROUBLESHOOTING:

### **NSIS not found:**
```powershell
# Install NSIS
choco install nsis
# Or download: https://nsis.sourceforge.io/
```

### **WiX not found:**
```powershell
# Install WiX
choco install wixtoolset
# Or download: https://wixtoolset.org/
```

### **Model installer fails:**
- Check disk space (need ~40 GB free for build)
- Try building without compression (already done)
- Verify all model files present

### **Combined launcher doesn't work:**
- Run individual installers manually
- Check file paths in Setup.bat
- Verify installers were copied correctly

---

## ?? BENEFITS SUMMARY:

? **Overcomes NSIS 4GB limit** with WiX  
? **Professional MSI installer** for model  
? **Flexible deployment** options  
? **Quick app updates** without model  
? **Network share support** built-in  
? **User-friendly** interactive setup  
? **No manual copying** required  
? **Proper Windows integration** (uninstall, registry)  

---

## ?? READY TO USE:

**Build all three installers:**
```powershell
.\Installers\BuildAllInstallers.ps1
```

**Deploy to target:**
1. Copy `Installers\Combined\` folder
2. Run `Setup.bat`
3. Choose installation option
4. Done!

---

**This is a complete, professional, flexible solution!** ??

**Three installers, maximum flexibility, no limitations!**

---

**Created:** November 27, 2025  
**Version:** 1.1.0  
**Status:** ? Ready for production  
**Technologies:** NSIS + WiX + Batch  
**Result:** Professional multi-installer system
