# ?? Python Scripts

This folder contains Python scripts used by ItemManager for OCR functionality.

## Files

### `extract_text.py`
**Purpose:** OCR text extraction using Llama Vision model  
**Used by:** `PythonLlamaOcrClient.cs`  
**Runtime:** Copied to application directory during build  

**Features:**
- Uses Llama 3.2 11B Vision model
- 4-bit quantization for laptop compatibility
- Extracts text from images
- Auto-downloads model on first use (~8GB)

**Requirements:**
- Python 3.8+
- PyTorch
- Transformers
- HuggingFace Hub
- PIL (Pillow)

**Setup:**
See `docs/HUGGINGFACE_AUTH_COMPLETE.md` for authentication setup.

---

### `HuggingFaceLogin.py`
**Purpose:** Helper script for HuggingFace authentication  
**Usage:** `python HuggingFaceLogin.py`  

**What it does:**
- Checks if already authenticated
- Prompts for HuggingFace token
- Saves credentials for Llama model access

**When to run:**
- First time using Llama OCR
- If authentication expires
- After HuggingFace token reset

---

## Build Integration

The Python files are automatically handled:

1. **During Build:**
   - `extract_text.py` is copied from `python/` to build output
   - See `ItemManager.csproj` for configuration

2. **During Installation:**
   - Installer includes all build output files
   - Python script ends up in application directory

3. **At Runtime:**
   - Application looks for `extract_text.py` in its own directory
   - Calls Python as subprocess for OCR

---

## Modifying Python Scripts

### To update `extract_text.py`:
```powershell
# 1. Edit the file
notepad python\extract_text.py

# 2. Rebuild application
dotnet build ItemManager\ItemManager.csproj -c Release

# 3. Test changes
.\ItemManager\bin\Release\net8.0-windows\ItemManager.exe
```

### To add new Python scripts:
```xml
<!-- In ItemManager.csproj -->
<ItemGroup>
  <None Include="..\python\your_script.py">
    <CopyToOutputDirectory>PreserveNewest</CopyToOutputDirectory>
    <Link>your_script.py</Link>
  </None>
</ItemGroup>
```

---

## Troubleshooting

### Script not found error:
```
Check:
1. File exists in python/ folder
2. ItemManager.csproj includes the file
3. Build output contains the file
4. Application directory has the script
```

### Python module errors:
```powershell
# Install requirements
pip install torch transformers pillow huggingface_hub bitsandbytes
```

### HuggingFace authentication:
```powershell
# Run helper script
python python\HuggingFaceLogin.py
```

---

## Documentation

- **Full OCR Setup:** `docs/LLAMA_11B_LAPTOP_SWITCH.md`
- **Authentication:** `docs/HUGGINGFACE_AUTH_COMPLETE.md`
- **Python Fix:** `docs/PYTHON_LLAMA_FIX_COMPLETE.md`

---

**Last Updated:** November 26, 2025
