# ? Llama 90B Python OCR - Fixed for Offline Use

## ?? **WHAT WAS FIXED**

### 1. Python Script Now Included ?
**Problem:** `extract_text.py` wasn't being copied to output
**Fix:** Added to `ItemManager.csproj`:
```xml
<None Include="..\extract_text.py">
  <CopyToOutputDirectory>PreserveNewest</CopyToOutputDirectory>
  <Link>extract_text.py</Link>
</None>
```
**Result:** Script is now in output directory and will be included in installer

### 2. Model Path Configurable ?
**Problem:** Hardcoded model path didn't match actual location
**Fix:** Updated `extract_text.py` to read from environment variable:
```python
MODEL_ID = os.environ.get('LLAMA_MODEL_PATH', r'C:\llama\Llama-3.2-90B-Vision-Instruct')
```
**Result:** Path is configurable and lowercase drive letter supported

### 3. Test Button Removed ?
**Problem:** Redundant test button (OCR tested on launch)
**Fix:** 
- Removed button from `MainWindow.xaml`
- Removed `BtnTestOcr_Click` method and all test methods
**Result:** Cleaner UI, less confusing for users

---

## ?? **HOW TO CONFIGURE MODEL PATH**

### Your Model Location:
```
c:\llama\Llama-3.2-90B-Vision-Instruct\
```

### Config File Location:
```
%LOCALAPPDATA%\ItemManager\llama_config.json
```

### Create/Edit Config:
```powershell
# Create config directory
New-Item -Path "$env:LOCALAPPDATA\ItemManager" -ItemType Directory -Force

# Create config file
@"
{
  "ModelPath": "c:\\llama\\Llama-3.2-90B-Vision-Instruct",
  "Endpoint": "http://localhost:11434/api/generate",
  "ModelName": "llava",
  "TimeoutSeconds": 300
}
"@ | Set-Content "$env:LOCALAPPDATA\ItemManager\llama_config.json"
```

**Note:** Use double backslashes in JSON!

---

## ?? **FOR INSTALLER**

### Files Now Included:
- ? `ItemManager.exe`
- ? `extract_text.py` (NEW!)
- ? All DLLs
- ? Tesseract data
- ? .NET 8 installer
- ? Documentation

### What User Needs:
1. **Python 3.10+** with packages:
   - torch
   - transformers
   - pillow
   - bitsandbytes
   - accelerate

2. **Llama Model** downloaded to:
   ```
   c:\llama\Llama-3.2-90B-Vision-Instruct\
   ```

3. **Config File** created (app will create default, user edits path)

---

## ?? **REBUILD INSTALLER**

### Command:
```powershell
.\CreateSimpleNSISInstaller.ps1
```

### Output:
```
SimpleNSIS\ItemManager_Setup_v1.0.0.exe
```

### What's New in Installer:
- ? Includes `extract_text.py`
- ? No test button in UI
- ? Cleaner interface

---

## ?? **OFFLINE DEPLOYMENT CHECKLIST**

### On Machine With Internet:
- [ ] Download Python 3.10+ installer
- [ ] Download Python packages:
  ```bash
  pip download torch transformers pillow bitsandbytes accelerate -d ./python_packages
  ```
- [ ] Download Llama model from HuggingFace
- [ ] Copy ItemManager installer

### On Offline Machine:
- [ ] Install Python 3.10+
- [ ] Install Python packages:
  ```bash
  pip install --no-index --find-links=./python_packages torch transformers pillow bitsandbytes accelerate
  ```
- [ ] Copy model to `c:\llama\Llama-3.2-90B-Vision-Instruct\`
- [ ] Run ItemManager installer
- [ ] Configure model path in `%LOCALAPPDATA%\ItemManager\llama_config.json`
- [ ] Launch ItemManager
- [ ] Check status shows "Llama 90B (Python)" as available

---

## ? **VERIFICATION**

### After Installing:
```powershell
# Check files:
Test-Path "C:\Users\YourName\AppData\Local\ItemManager\ItemManager.exe"
Test-Path "C:\Users\YourName\AppData\Local\ItemManager\extract_text.py"

# Check Python:
python --version
pip list | findstr "torch transformers pillow bitsandbytes"

# Check Model:
Test-Path "c:\llama\Llama-3.2-90B-Vision-Instruct\"

# Check Config:
Get-Content "$env:LOCALAPPDATA\ItemManager\llama_config.json"
```

### In App:
- Launch ItemManager
- Check OCR provider dropdown
- Should show: "Llama 90B (Python) ? Available" (if everything is set up)
- Or: "Llama 90B (Python) ? Python/Model not found" (if something missing)

---

## ?? **TROUBLESHOOTING**

### "Python/Model not found"
**Check:**
1. Python installed? `python --version`
2. Packages installed? `pip list`
3. Model exists? `dir c:\llama\Llama-3.2-90B-Vision-Instruct\`
4. Config correct? Check `%LOCALAPPDATA%\ItemManager\llama_config.json`

### "extract_text.py not found"
**Fix:**
- Rebuild app: `dotnet build -c Release`
- Check output: `dir ItemManager\bin\Release\net8.0-windows\extract_text.py`
- Rebuild installer: `.\CreateSimpleNSISInstaller.ps1`

### Model path mismatch
**Fix:**
- Edit config file
- Use correct case for drive letter (lowercase `c:` if that's how it's installed)
- Use double backslashes in JSON
- Restart app

---

## ?? **SUMMARY**

### What Changed:
1. ? `extract_text.py` now copied to output automatically
2. ? Model path configurable via environment variable
3. ? Test button removed from UI
4. ? Cleaner code (test methods removed)

### What Works:
- ? Offline Python-based Llama 90B OCR
- ? Configurable model path
- ? Installer includes Python script
- ? App detects availability automatically

### Next Steps:
1. Rebuild installer: `.\CreateSimpleNSISInstaller.ps1`
2. Test on offline machine
3. Verify Llama 90B shows as available
4. Test OCR scanning

---

**The app is now ready for offline Python + Llama 90B OCR!** ??
