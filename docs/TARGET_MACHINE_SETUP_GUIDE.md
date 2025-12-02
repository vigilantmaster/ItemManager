# ?? SETUP LLAMA 11B VISION ON TARGET MACHINE

## ?? CURRENT SITUATION:

**You're installing on a different machine!**

This means:
- ? You have the installer
- ? You have the model files
- ? Model is not in the expected location on target machine
- ? App shows "Python/Model not found"

---

## ?? WHERE THE APP LOOKS FOR THE MODEL:

The app checks these locations **IN ORDER**:

### **1. Environment Variable** (Highest Priority)
```
LLAMA_MODEL_PATH=C:\YourPath\LlamaModel
```

### **2. C:\llama\LlamaModel** ? **EASIEST**
```
C:\llama\LlamaModel\
```

### **3. Installed App Directory**
```
C:\Users\{User}\AppData\Local\ItemManager\Resources\LlamaModel\
```

### **4. HuggingFace Download** (Fallback)
```
Downloads from internet if none of above found
```

---

## ? RECOMMENDED SETUP FOR TARGET MACHINE:

### **Option 1: C:\llama\LlamaModel (EASIEST)**

**Step 1: Create folder structure on target machine:**
```powershell
# On target machine:
New-Item -Path "C:\llama" -ItemType Directory -Force
```

**Step 2: Copy model to target machine:**
```
Source (your dev machine): 
  C:\Users\vigil\OneDrive\Projects\ItemManager\ItemManager\Resources\LlamaModel\
  
OR: C:\llama\LlamaModel\

Destination (target machine):
  C:\llama\LlamaModel\
```

**Step 3: Verify structure:**
```
C:\llama\LlamaModel\
??? config.json          ? Must exist!
??? model-*.safetensors  ? 5 files
??? tokenizer files
??? other files
```

**Step 4: Install and run ItemManager**

---

### **Option 2: Use Environment Variable (FLEXIBLE)**

**If you want the model in a different location:**

**Step 1: Put model wherever you want:**
```
Example: D:\MyModels\Llama11B\
```

**Step 2: Set environment variable on target machine:**
```powershell
# Temporary (this session only):
$env:LLAMA_MODEL_PATH = "D:\MyModels\Llama11B"

# Permanent (all sessions):
[System.Environment]::SetEnvironmentVariable(
    'LLAMA_MODEL_PATH', 
    'D:\MyModels\Llama11B', 
    'User'
)
```

**Step 3: Restart ItemManager to pick up variable**

---

## ?? COMPLETE TRANSFER CHECKLIST:

### **What to Copy to Target Machine:**

**1. The Installer:**
```
C:\Users\vigil\OneDrive\Projects\ItemManager\SimpleNSIS\ItemManager_Setup_v1.1.0.exe
? Copy to target machine
```

**2. The Model (Choose ONE location):**

**Option A - C:\llama\LlamaModel (Recommended):**
```
Source: Your dev machine model files
Destination: C:\llama\LlamaModel\ on target machine
```

**Option B - With installer (Larger installer):**
```
Put model in: ItemManager\Resources\LlamaModel\
Rebuild installer (will be ~15GB larger)
Copy installer to target machine
```

**3. Python Environment (if offline machine):**
```
Target machine needs:
- Python 3.10+
- torch
- transformers
- PIL (Pillow)
```

---

## ?? SETUP STEPS ON TARGET MACHINE:

### **Step 1: Install Python Dependencies**

**If target has internet:**
```powershell
pip install torch transformers pillow
```

**If target is OFFLINE:**
```
1. On dev machine:
   pip download torch transformers pillow -d .\python_packages\

2. Copy python_packages\ folder to target machine

3. On target machine:
   pip install --no-index --find-links=.\python_packages\ torch transformers pillow
```

---

### **Step 2: Copy Model Files**

**Via USB Drive:**
```
1. Copy model folder to USB (need ~15GB free)
   Source: C:\llama\LlamaModel\
   
2. On target machine:
   Create: C:\llama\
   Copy from USB to: C:\llama\LlamaModel\
```

**Via Network Share:**
```powershell
# On target machine:
New-Item -Path "C:\llama" -ItemType Directory -Force
Copy-Item "\\DevMachine\Share\LlamaModel" -Destination "C:\llama\" -Recurse
```

---

### **Step 3: Verify Model Location**

**On target machine:**
```powershell
# Check if model exists
Test-Path "C:\llama\LlamaModel\config.json"
# Should return: True

# Check model files
Get-ChildItem "C:\llama\LlamaModel\" | Measure-Object -Property Length -Sum
# Should show: ~15GB total
```

---

### **Step 4: Install ItemManager**

```
1. Copy ItemManager_Setup_v1.1.0.exe to target
2. Run installer
3. Complete installation
```

---

### **Step 5: Test**

```
1. Open ItemManager
2. Check dropdown: "Llama 11B Vision - Available" ?
3. Try OCR scan
4. Should work!
```

---

## ?? TROUBLESHOOTING ON TARGET MACHINE:

### **"Python/Model not found"**

**Check 1: Model location**
```powershell
Test-Path "C:\llama\LlamaModel\config.json"
```
**Should return:** True ?

**Check 2: Python installed**
```powershell
python --version
```
**Should return:** Python 3.x ?

**Check 3: Python packages**
```powershell
pip list | Select-String "torch|transformers"
```
**Should show:** Both installed ?

**Check 4: extract_text.py exists**
```powershell
# Find where ItemManager is installed
$installPath = (Get-Process ItemManager -ErrorAction SilentlyContinue).Path
if ($installPath) {
    $dir = Split-Path $installPath
    Test-Path "$dir\extract_text.py"
}
```
**Should return:** True ?

---

### **"Model not available" but files exist**

**Possible causes:**

**1. Incomplete model copy:**
```powershell
# Check for all required files
Get-ChildItem "C:\llama\LlamaModel\" -Filter "*.safetensors"
# Should show 5 files: model-00001 through model-00005
```

**2. Python path issue:**
```powershell
# Check if Python is in PATH
python --version
# If fails, Python not in PATH
```

**3. Missing Python packages:**
```powershell
# Install missing packages
pip install torch transformers pillow
```

---

## ?? QUICK SETUP SCRIPT FOR TARGET MACHINE:

Save this as `SetupLlama.ps1` on target machine:

```powershell
# SetupLlama.ps1 - Quick setup for target machine

Write-Host "Setting up Llama 11B Vision..." -ForegroundColor Cyan

# 1. Create directory
Write-Host "`n1. Creating C:\llama directory..." -ForegroundColor Yellow
New-Item -Path "C:\llama" -ItemType Directory -Force | Out-Null

# 2. Check if model exists
Write-Host "`n2. Checking for model..." -ForegroundColor Yellow
if (Test-Path "C:\llama\LlamaModel\config.json") {
    Write-Host "   ? Model found!" -ForegroundColor Green
    
    # Count model files
    $modelFiles = Get-ChildItem "C:\llama\LlamaModel\" -Filter "*.safetensors"
    Write-Host "   ? Model files: $($modelFiles.Count)" -ForegroundColor Green
    
    if ($modelFiles.Count -lt 5) {
        Write-Host "   ? Expected 5 model files, found $($modelFiles.Count)" -ForegroundColor Yellow
    }
} else {
    Write-Host "   ? Model NOT found!" -ForegroundColor Red
    Write-Host "   ? Copy model to: C:\llama\LlamaModel\" -ForegroundColor Yellow
}

# 3. Check Python
Write-Host "`n3. Checking Python..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    Write-Host "   ? $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "   ? Python not found!" -ForegroundColor Red
    Write-Host "   ? Install Python 3.10+" -ForegroundColor Yellow
}

# 4. Check packages
Write-Host "`n4. Checking Python packages..." -ForegroundColor Yellow
$packages = @("torch", "transformers", "pillow")
foreach ($pkg in $packages) {
    try {
        $installed = pip show $pkg 2>&1 | Select-String "Version"
        if ($installed) {
            Write-Host "   ? $pkg installed" -ForegroundColor Green
        } else {
            Write-Host "   ? $pkg NOT installed" -ForegroundColor Red
        }
    } catch {
        Write-Host "   ? $pkg NOT installed" -ForegroundColor Red
    }
}

Write-Host "`n5. Summary:" -ForegroundColor Cyan
Write-Host "   Model location: C:\llama\LlamaModel\" -ForegroundColor Gray
Write-Host "   After copying model, run ItemManager" -ForegroundColor Gray

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
```

**Run on target machine:**
```powershell
.\SetupLlama.ps1
```

---

## ? FINAL CHECKLIST FOR TARGET MACHINE:

- [ ] Python 3.10+ installed
- [ ] pip packages installed (torch, transformers, pillow)
- [ ] Model copied to C:\llama\LlamaModel\
- [ ] config.json exists in model folder
- [ ] 5 .safetensors files exist
- [ ] ItemManager installed
- [ ] ItemManager shows "Llama 11B Vision - Available"
- [ ] OCR scan works

---

## ?? EXPECTED FILE STRUCTURE ON TARGET MACHINE:

```
C:\
??? llama\
?   ??? LlamaModel\
?       ??? config.json
?       ??? model-00001-of-00005.safetensors
?       ??? model-00002-of-00005.safetensors
?       ??? model-00003-of-00005.safetensors
?       ??? model-00004-of-00005.safetensors
?       ??? model-00005-of-00005.safetensors
?       ??? [other files]
?
??? Users\
    ??? {TargetUser}\
        ??? AppData\
            ??? Local\
                ??? ItemManager\
                    ??? ItemManager.exe
                    ??? extract_text.py
                    ??? [other files]
```

---

## ?? PRO TIPS:

**1. Model Transfer:**
- Use USB 3.0 for faster transfer (15GB takes time!)
- Or use network share if available
- Verify file integrity after copy

**2. Python Setup:**
- Use same Python version as dev machine
- Or use `requirements.txt` to ensure same packages

**3. Testing:**
- Test with simple image first
- Check debug output
- Verify model loads without errors

**4. Offline Operation:**
- Once model is in place, internet not needed
- Python packages must be pre-installed
- Model cached locally

---

## ?? QUICK HELP:

**Model not found?**
```powershell
# Verify exact path
Test-Path "C:\llama\LlamaModel\config.json"
```

**Python errors?**
```powershell
# Reinstall packages
pip install --upgrade torch transformers pillow
```

**Still not working?**
```powershell
# Check app location
Get-Process ItemManager | Select-Object Path
# Then check if extract_text.py is there
```

---

**Created:** November 27, 2025  
**For:** Target machine setup  
**Model Location:** C:\llama\LlamaModel\  
**Status:** Complete setup guide
