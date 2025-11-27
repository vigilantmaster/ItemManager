# ? LLAMA MODEL PATH FIXED!

## ?? PROBLEM SOLVED:

**Issue:** Script was looking in wrong location for Llama model
- Was trying: `meta-llama/Llama-3.2-3B-Vision-Instruct` (wrong!)
- Should use: `C:\llama\LlamaModel` (correct!)

**Fix:** Updated path detection with proper priority order ?

---

## ?? NEW MODEL SEARCH ORDER:

The script now checks these locations **in priority order**:

### **1. Environment Variable** (Highest Priority)
```
LLAMA_MODEL_PATH=C:\your\custom\path
```
Use this to override any location

### **2. C:\llama\LlamaModel** ? **YOUR LOCATION** ?
```
C:\llama\LlamaModel\
```
**This is where you should place your model!**

### **3. Resources\LlamaModel** (Portable)
```
{AppDirectory}\Resources\LlamaModel\
```
For portable installations with bundled model

### **4. HuggingFace Download** (Fallback)
```
meta-llama/Llama-3.2-11B-Vision-Instruct
```
Only if no local model found

---

## ?? WHAT YOU NEED TO DO NOW:

### **Place Your Model Here:**
```
C:\llama\LlamaModel\
```

### **Required Structure:**
```
C:\llama\LlamaModel\
??? config.json          ? Must exist!
??? generation_config.json
??? model-00001-of-00005.safetensors
??? model-00002-of-00005.safetensors
??? model-00003-of-00005.safetensors
??? model-00004-of-00005.safetensors
??? model-00005-of-00005.safetensors
??? model.safetensors.index.json
??? preprocessor_config.json
??? special_tokens_map.json
??? tokenizer.json
??? tokenizer_config.json
??? [other model files...]
```

---

## ?? TO DOWNLOAD MODEL TO C:\llama\LlamaModel:

### **Option 1: Update Download Script** (Recommended)

Edit `utilities\DownloadLlamaModel.ps1`:

Change line 5:
```powershell
# OLD:
$resourcesPath = "ItemManager\Resources\LlamaModel"

# NEW:
$resourcesPath = "C:\llama\LlamaModel"
```

Then run:
```powershell
.\utilities\DownloadLlamaModel.ps1
```

### **Option 2: Manual Download**

Create `download_to_llama.py`:
```python
from transformers import AutoProcessor, MllamaForConditionalGeneration
import torch

model_name = "meta-llama/Llama-3.2-11B-Vision-Instruct"
save_path = r"C:\llama\LlamaModel"

print(f"Downloading to: {save_path}")

processor = AutoProcessor.from_pretrained(model_name)
processor.save_pretrained(save_path)

model = MllamaForConditionalGeneration.from_pretrained(
    model_name,
    torch_dtype=torch.bfloat16,
    device_map='cpu'
)
model.save_pretrained(save_path)

print("Done!")
```

Run:
```powershell
python download_to_llama.py
```

### **Option 3: Move Existing Model**

If you already downloaded to `ItemManager\Resources\LlamaModel`:
```powershell
# Create directory
New-Item -Path "C:\llama" -ItemType Directory -Force

# Move model
Move-Item "ItemManager\Resources\LlamaModel" "C:\llama\LlamaModel" -Force
```

---

## ? VERIFY IT WORKS:

### **Test Script:**
```powershell
# Build application
dotnet build ItemManager\ItemManager.csproj -c Release

# Run application
.\ItemManager\bin\Release\net8.0-windows\ItemManager.exe
```

### **Check Debug Output:**
When you try a scan, you should see:
```
Using local model from: C:\llama\LlamaModel
(Offline mode - no internet required)
Confirmed: Using local model from C:\llama\LlamaModel
```

**If you see this, it's working!** ?

---

## ?? TROUBLESHOOTING:

### **Still shows "meta-llama/..." path:**

Check:
1. Model exists at `C:\llama\LlamaModel\`
2. `config.json` exists in that folder
3. You rebuilt the application after the fix
4. You're running the newly built version

### **"No local model found" message:**

Check:
1. Path is exactly: `C:\llama\LlamaModel\` (not `C:\llama\Llama-3.2-11B-Vision-Instruct`)
2. Folder contains all model files
3. `config.json` is present
4. No typos in folder name (case-sensitive!)

### **Want to use different location:**

Set environment variable:
```powershell
# Temporary (this session only)
$env:LLAMA_MODEL_PATH = "D:\MyModels\Llama11B"

# Permanent (all sessions)
[System.Environment]::SetEnvironmentVariable('LLAMA_MODEL_PATH', 'D:\MyModels\Llama11B', 'User')
```

---

## ?? WHAT WAS CHANGED:

### **File:** `python/extract_text.py`

**Before:**
- Only checked relative path
- Path construction was wrong
- Tried to use HuggingFace ID when local model present

**After:**
- Checks 4 locations in priority order
- Proper path validation
- Clear debug output
- Works with your C:\llama\LlamaModel location

---

## ?? NEXT STEPS:

1. **Download model** to `C:\llama\LlamaModel\` (or move existing)
2. **Rebuild app** (already done ?)
3. **Test scan** - should use local model
4. **Verify** debug output shows correct path

---

## ? STATUS:

| Item | Status |
|------|--------|
| Path detection fixed | ? Complete |
| Build updated | ? Complete |
| Committed & pushed | ? Complete |
| Ready to test | ? YES! |

---

**Just place your model at `C:\llama\LlamaModel\` and it will work!** ??

**Created:** November 26, 2025  
**Commits:** a3e9b26, c1062b3  
**Status:** ? Fixed and pushed!
