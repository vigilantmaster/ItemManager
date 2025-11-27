# ?? NSIS 4GB FILE SIZE LIMIT - MODEL CANNOT BE INCLUDED

## ?? THE PROBLEM:

**NSIS cannot handle files larger than 4GB!**

The Llama model files are each ~4-5 GB, which exceeds NSIS's maximum file size limit.

**Error:**
```
File: failed creating mmap of "model-00001-of-00005.safetensors"
```

This is a **known limitation** of NSIS - it cannot compress or include individual files larger than 4GB.

---

## ? SOLUTION OPTIONS:

### **Option 1: Two-Part Installation (RECOMMENDED)**

**Installer:** Small (75 MB) - Application + .NET 8  
**Model:** Manual copy to C:\llama\LlamaModel\

**Steps:**
1. Build small installer (no model)
2. Install app on target machine
3. Copy model folder separately
4. App automatically finds model

**Benefits:**
- ? Small installer (easy to transfer)
- ? Model reusable (copy once, use on multiple machines)
- ? Flexible (model can be on network share)

---

### **Option 2: Model on Network Share**

**For multiple target machines:**

1. Put model on accessible network location
2. Set environment variable on each machine:
   ```powershell
   [System.Environment]::SetEnvironmentVariable(
       'LLAMA_MODEL_PATH',
       '\\Server\Share\LlamaModel',
       'User'
   )
   ```
3. All machines use shared model

**Benefits:**
- ? One model, many machines
- ? Save disk space
- ? Easy updates
- ? Centralized management

---

### **Option 3: Use Different Installer Technology**

**InnoSetup** or **WiX Toolset** can handle large files.

**Pros:**
- ? Can include large files
- ? More professional
- ? Better features

**Cons:**
- ? More complex setup
- ? Longer build time
- ? Still results in ~95 GB installer

---

## ?? RECOMMENDED APPROACH:

### **Small Installer + Manual Model Copy**

**This is the most practical solution for your use case.**

**Installer (75 MB):**
- ItemManager v1.1.0
- .NET 8 Runtime
- Python OCR script
- All dependencies

**Model (19.87 GB):**
- Copy separately to C:\llama\LlamaModel\
- Or use network share with env variable

---

## ?? DEPLOYMENT WORKFLOW:

### **Step 1: Build Small Installer**

Revert CreateSimpleNSISInstaller.ps1 to not copy model:

```powershell
# Remove model copying section
# Build installer (will be 75 MB)
.\CreateSimpleNSISInstaller.ps1
```

**Result:** `ItemManager_Setup_v1.1.0.exe` (75 MB)

---

### **Step 2: Transfer Files to Target**

**Option A - USB Drive:**
```
USB:\
??? ItemManager_Setup_v1.1.0.exe (75 MB)
??? LlamaModel\                  (19.87 GB)
    ??? model-00001-of-00005.safetensors
    ??? model-00002-of-00005.safetensors
    ??? model-00003-of-00005.safetensors
    ??? model-00004-of-00005.safetensors
    ??? model-00005-of-00005.safetensors
    ??? [config files]
```

**Option B - Network Share:**
```
\\Server\Share\ItemManagerDeployment\
??? ItemManager_Setup_v1.1.0.exe
??? LlamaModel\
```

---

### **Step 3: Install on Target**

```powershell
# 1. Run installer
.\ItemManager_Setup_v1.1.0.exe

# 2. Create model directory
New-Item -Path "C:\llama" -ItemType Directory -Force

# 3. Copy model
Copy-Item "USB:\LlamaModel" -Destination "C:\llama\" -Recurse

# 4. Verify
.\utilities\TestLlamaSetup_TargetMachine.ps1
```

---

## ?? REVERT INSTALLER SCRIPT:

To build the small installer (without model), edit `CreateSimpleNSISInstaller.ps1`:

**Remove or comment out the model copying section:**

```powershell
# Copy application files
Copy-Item -Path "ItemManager\bin\Release\net8.0-windows\*" -Destination "$outputPath\Files\ItemManager\" -Recurse -Force

# Model NOT included - too large for NSIS (4GB file size limit)
# Users must copy C:\llama\LlamaModel\ separately
Write-Host "  ? Llama Model NOT included (NSIS 4GB limit)" -ForegroundColor Yellow
Write-Host "    Copy model manually to target machine" -ForegroundColor Gray

# Copy .NET installer from Resources or current directory
```

---

## ?? REVISED DEPLOYMENT CHECKLIST:

### **On Dev Machine:**
- [x] Model in ItemManager\Resources\LlamaModel (19.87 GB)
- [x] Model verified (5 files present)
- [ ] Build small installer (75 MB)
- [ ] Copy model to USB/network location
- [ ] Prepare deployment package

### **On Target Machine:**
- [ ] Run installer (75 MB, quick!)
- [ ] Copy model to C:\llama\LlamaModel\
- [ ] Run TestLlamaSetup_TargetMachine.ps1
- [ ] Verify "Llama 11B Vision - Available"
- [ ] Test OCR scan

---

## ?? WHY THIS IS BETTER:

### **Smaller Installer (75 MB):**
- ? Quick to transfer
- ? Email-able if needed
- ? Easy to update app without re-transferring model
- ? Works with any file transfer method

### **Separate Model (19.87 GB):**
- ? Copy once, use on multiple machines
- ? Can put on network share
- ? Easy to update model independently
- ? No installer size limits

### **Flexibility:**
- ? Environment variable support
- ? Multiple path options
- ? Network share capability
- ? Offline operation

---

## ?? ALTERNATIVE: SELF-EXTRACTING ARCHIVE

If you really want a single file, create a 7-Zip self-extracting archive:

```powershell
# Requires 7-Zip
$7zip = "C:\Program Files\7-Zip\7z.exe"

# Create archive
& $7zip a -t7z -mx=1 ItemManager_Complete.7z ItemManager_Setup_v1.1.0.exe C:\llama\LlamaModel\

# Create self-extracting
& $7zip a -sfx7z.sfx ItemManager_Complete.exe ItemManager_Complete.7z

# Result: Single ~20 GB self-extracting EXE
```

**Note:** Still ~20 GB to transfer, but it's one file.

---

## ?? COMPARISON:

| Method | Transfer Size | Ease | Speed | Flexibility |
|--------|---------------|------|-------|-------------|
| **Small Installer + Model** | 75 MB + 20 GB | Easy | Fast | High ? |
| NSIS with Model | ? Cannot do | - | - | - |
| Self-Extracting | ~20 GB | Medium | Slow | Low |
| InnoSetup | ~95 GB | Hard | Slow | Medium |

**Winner:** Small installer + separate model copy ?

---

## ? NEXT STEPS:

1. **Revert CreateSimpleNSISInstaller.ps1** (remove model copying)
2. **Build small installer** (75 MB)
3. **Prepare deployment package:**
   - Installer (75 MB)
   - Model folder (19.87 GB)
   - Instructions
4. **Deploy to target:**
   - Run installer
   - Copy model
   - Test

---

## ?? UPDATED DEPLOYMENT INSTRUCTIONS:

Will create a new guide: `DEPLOYMENT_WITHOUT_MODEL_IN_INSTALLER.md`

---

**The NSIS 4GB limit means we can't include the model in the installer.**  
**Solution: Build small installer + copy model separately - simpler and more flexible!** ?

**Created:** November 27, 2025  
**Issue:** NSIS 4GB file size limit  
**Solution:** Two-part installation (app + model)  
**Status:** Recommended approach documented
