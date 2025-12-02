# ?? Python Llama 90B - Quick Setup Guide

## ? 5-Step Setup

### Step 1: Install Python (2 min)
```bash
winget install Python.Python.3.11
```
OR download from: https://python.org

### Step 2: Install Dependencies (5 min)
```bash
pip install torch transformers pillow bitsandbytes
```

### Step 3: Place Model (Already Done!)
? Model should be at: `C:\llama\Llama-3.2-90B-Vision-Instruct`

### Step 4: Verify Script (1 min)
? `extract_text.py` should be in solution folder (already there!)

### Step 5: Test in ItemManager (1 min)
1. Open ItemManager
2. Select "Llama 90B (Python)" from dropdown
3. Click "?? Test" button
4. Should see "? Available"

---

## ?? Checklist

```
[ ] Python installed? Run: python --version
[ ] Packages installed? Run: pip list | findstr torch
[ ] Model exists? Check: C:\llama\Llama-3.2-90B-Vision-Instruct
[ ] Script exists? Check solution folder for extract_text.py
[ ] Test passed? Click Test button in ItemManager
```

---

## ?? Quick Test

### Manual Test:
```bash
# Save a test image as C:\test.jpg
# Then run:
python extract_text.py "C:\test.jpg"

# Should output extracted text
```

### In ItemManager:
1. Load any image with text
2. Select "Llama 90B (Python)"
3. Click "?? Scan"
4. Text extracted!

---

## ?? Requirements

### System:
- **RAM:** 64GB+ recommended
- **GPU:** Optional but helpful (64GB+ VRAM)
- **Disk:** ~180GB for model
- **OS:** Windows 10/11

### Software:
- **Python:** 3.8 or newer
- **Packages:** See Step 2

---

## ?? Quick Troubleshoot

| Problem | Solution |
|---------|----------|
| "Python not found" | Add Python to PATH |
| "torch not found" | Run: `pip install torch` |
| "Model not found" | Check model location |
| "Out of memory" | Need 64GB+ RAM |

---

## ?? More Help

- **Full Guide:** OCR_REFACTORING_COMPLETE.md
- **Provider Selection:** OCR_PROVIDER_SELECTOR_COMPLETE.md
- **Gemini Setup:** WHERE_TO_PUT_API_KEY.md

---

**Ready to use!** ??
