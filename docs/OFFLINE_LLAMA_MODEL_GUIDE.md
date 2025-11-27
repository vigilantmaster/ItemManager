# ?? OFFLINE LLAMA MODEL SETUP GUIDE

## ?? OVERVIEW:

This guide explains how to:
1. Download Llama 11B model on device with internet
2. Test the model locally
3. Transfer to offline device
4. Configure app to use local model

---

## ?? SCENARIO:

**Problem:** Offline device has no internet, can't auto-download model  
**Solution:** Download model on online device, copy to offline device

---

## ?? REQUIREMENTS:

### Online Device (Download Station):
- ? Internet connection
- ? Python 3.8+
- ? 20GB free disk space
- ? HuggingFace account with Llama license accepted

### Offline Device (Target):
- ? 20GB free disk space
- ? 16GB+ RAM
- ? Python 3.8+ (no internet needed after setup)

---

## ?? STEP-BY-STEP PROCESS:

### PART 1: Download Model (Online Device)

#### Step 1: Prepare Environment
```powershell
# Install dependencies (one-time)
pip install torch transformers huggingface_hub bitsandbytes pillow

# Authenticate with HuggingFace
python python\HuggingFaceLogin.py
```

#### Step 2: Download Model
```powershell
# Run download script
.\utilities\DownloadLlamaModel.ps1
```

**What happens:**
- Downloads Llama 3.2 11B Vision (~8GB)
- Saves to: `ItemManager\Resources\LlamaModel\`
- Takes 10-20 minutes
- Creates ~15GB folder after extraction

**Output:**
```
? Model Downloaded Successfully!
Location: ItemManager\Resources\LlamaModel
Files: 150+
Size: 14.5 GB
```

#### Step 3: Test Model
```powershell
# Verify model works
.\utilities\TestLocalModel.ps1
```

**Expected:**
```
? Processor loaded
? Model loaded successfully!
? Model Test Successful!
```

---

### PART 2: Test in Application (Online Device)

#### Step 4: Build Application
```powershell
# Build with local model
dotnet build ItemManager\ItemManager.csproj -c Release
```

#### Step 5: Test OCR
```powershell
# Run application
.\ItemManager\bin\Release\net8.0-windows\ItemManager.exe

# Test scan:
# 1. Load image
# 2. Click "Scan"
# 3. Draw green box
# 4. Click "Scan Selected Area"
# 5. Should use local model (fast!)
```

**Check Debug Output:**
```
Using local model from: C:\...\ItemManager\Resources\LlamaModel
(Offline mode - no internet required)
```

---

### PART 3: Transfer to Offline Device

#### Step 6: Package Model
```powershell
# Compress model folder (optional but recommended)
Compress-Archive -Path "ItemManager\Resources\LlamaModel" -DestinationPath "LlamaModel.zip"
```

**File Sizes:**
- Uncompressed: ~15 GB
- Compressed: ~8-10 GB (ZIP)

#### Step 7: Transfer Files

**Option A: USB Drive**
```
Copy to USB:
- LlamaModel.zip (or full LlamaModel folder)
- ItemManager installer or build

Copy from USB on offline device:
- Extract to: C:\...\ItemManager\Resources\LlamaModel\
```

**Option B: Network Transfer** (if available)
```
Use shared folder or network drive to copy:
ItemManager\Resources\LlamaModel ? Offline device same location
```

---

### PART 4: Setup on Offline Device

#### Step 8: Place Model
```
On offline device:
1. Install ItemManager (or copy build)
2. Create: ItemManager\Resources\LlamaModel\
3. Copy model files to that folder
4. Verify config.json exists in the folder
```

**Structure:**
```
C:\Users\{user}\AppData\Local\ItemManager\
??? ItemManager.exe
??? extract_text.py
??? Resources\
    ??? LlamaModel\
        ??? config.json          ? Must exist!
        ??? model-00001-of-*.safetensors
        ??? model-00002-of-*.safetensors
        ??? ...
        ??? tokenizer.json
        ??? [other model files]
```

#### Step 9: Test on Offline Device
```powershell
# Disconnect internet (to verify offline works)
# Run application
.\ItemManager.exe

# Try scan:
# Should see: "Using local model from: ..."
# Should work without internet!
```

---

## ?? CONFIGURATION OPTIONS:

### Automatic Detection (Recommended):
```
App automatically checks:
1. ItemManager\Resources\LlamaModel\  ? Checks here first
2. LLAMA_MODEL_PATH environment variable
3. HuggingFace download (if online)
```

**No configuration needed!** Just place model in Resources folder.

### Manual Path (Advanced):
```powershell
# Set environment variable
$env:LLAMA_MODEL_PATH = "D:\MyModels\Llama11B"

# Run app
.\ItemManager.exe
```

---

## ?? FOLDER STRUCTURE:

### Development (Online):
```
ItemManager/
??? python/
?   ??? extract_text.py          ? Updated to check local first
??? utilities/
?   ??? DownloadLlamaModel.ps1   ? Download script
?   ??? TestLocalModel.ps1       ? Test script
??? ItemManager/
    ??? Resources/
        ??? LlamaModel/          ? Model stored here
            ??? config.json
            ??? model files...
            ??? tokenizer files...
```

### Installed Application:
```
C:\Users\{user}\AppData\Local\ItemManager\
??? ItemManager.exe
??? extract_text.py
??? Resources\
    ??? LlamaModel\
        ??? [model files]
```

---

## ? VERIFICATION CHECKLIST:

### On Online Device:
- [ ] Python and dependencies installed
- [ ] HuggingFace authenticated
- [ ] Model downloaded successfully
- [ ] Test script passes
- [ ] Application test passes
- [ ] Debug shows "Using local model"

### For Transfer:
- [ ] Model folder complete (~15GB)
- [ ] config.json present
- [ ] Compressed (optional)
- [ ] USB/network ready
- [ ] Destination path planned

### On Offline Device:
- [ ] ItemManager installed
- [ ] Model folder copied
- [ ] Correct folder structure
- [ ] config.json in place
- [ ] Internet disconnected (test)
- [ ] Scan works offline!

---

## ?? TROUBLESHOOTING:

### "Model not found" on offline device:
```
Check:
1. Folder exists: ItemManager\Resources\LlamaModel\
2. config.json exists in that folder
3. Path in debug output matches actual location
```

### "No such file or directory":
```
Verify folder structure:
- Must be: Resources\LlamaModel\
- Not: Resources\LlamaModel\LlamaModel\
```

### Still tries to download:
```
Check debug output:
If doesn't show "Using local model", check:
1. config.json exists
2. Folder path is correct
3. Environment variable not overriding
```

### Model loads but inference fails:
```
Check:
1. All model files copied (150+ files)
2. No corruption during transfer
3. Disk space sufficient
4. RAM sufficient (need 12GB+)
```

---

## ?? DISK SPACE REQUIREMENTS:

| Location | Space Needed | Purpose |
|----------|--------------|---------|
| **Download Station** | 20 GB | Download + extraction |
| **Transfer Media** | 15 GB | Uncompressed folder |
| **Transfer Media** | 10 GB | Compressed ZIP |
| **Offline Device** | 15 GB | Model storage |

**Total for process:** ~35-40 GB temporary space

---

## ?? ADVANTAGES:

### Local Model Benefits:
1. ? **Offline Operation** - No internet required
2. ? **Fast Loading** - No download wait
3. ? **Privacy** - Model runs locally
4. ? **Consistent** - Same model version always
5. ? **No Authentication** - No HuggingFace token needed

### Drawbacks:
1. ? **Manual Updates** - Must re-download for new versions
2. ? **Large Size** - 15GB disk space
3. ? **Transfer Time** - Initial copy takes time

---

## ?? UPDATING MODEL:

When new model version is released:

```powershell
# 1. On online device:
Remove-Item "ItemManager\Resources\LlamaModel" -Recurse -Force
.\utilities\DownloadLlamaModel.ps1

# 2. Test new version
.\utilities\TestLocalModel.ps1

# 3. Transfer to offline device
# (Same process as initial setup)
```

---

## ?? QUICK REFERENCE:

### Download:
```powershell
.\utilities\DownloadLlamaModel.ps1
```

### Test:
```powershell
.\utilities\TestLocalModel.ps1
```

### Location:
```
ItemManager\Resources\LlamaModel\
```

### Check in App:
```
Debug output should show:
"Using local model from: ..."
"(Offline mode - no internet required)"
```

---

## ?? SUCCESS INDICATORS:

**You know it's working when:**
1. ? Model folder is ~15GB
2. ? config.json exists
3. ? Test script passes
4. ? App shows "Using local model"
5. ? Scan works without internet
6. ? No download messages

**Ready for offline use!** ??

---

**Created:** November 26, 2025  
**Model:** Llama 3.2 11B Vision Instruct  
**Size:** ~15 GB  
**Use Case:** Offline devices without internet
