# ?? Llama 90B Python OCR - Offline Setup Fix

## ? **ISSUES IDENTIFIED**

### 1. Python Script Not Copied to Output ?
**Problem:** `extract_text.py` is not being copied when building the app
- The script is in project root
- But NOT included in `.csproj`
- Result: Installed app doesn't have the Python script
- Error: "Python/Model not found"

### 2. Model Path Not Configurable ?
**Problem:** Hardcoded path doesn't match actual installation
- Code expects: `C:\llama\Llama-3.2-90B-Vision-Instruct\`
- Actual location: `c:\llama\Llama-3.2-90B-Vision-Instruct\` (lowercase c)
- No way to configure from UI

### 3. Test Button Not Needed ?
**Problem:** Redundant test button
- OCR providers are tested on app launch
- Test button clutters UI
- Not necessary since status shows availability

---

## ? **FIXES APPLIED**

### 1. Python Script Now Included in Build ?
**File:** `ItemManager\ItemManager.csproj`

**Added:**
```xml
<!-- Include Python OCR script -->
<None Include="..\extract_text.py">
  <CopyToOutputDirectory>PreserveNewest</CopyToOutputDirectory>
  <Link>extract_text.py</Link>
</None>
```

**Result:**
- `extract_text.py` now copied to output directory
- Installed app will have the Python script
- Script will be in same folder as ItemManager.exe

---

### 2. Model Path Now Configurable ?
**File:** `extract_text.py`

**Changed:**
```python
# OLD:
MODEL_ID = "meta-llama/Llama-3.2-90B-Vision-Instruct"

# NEW:
MODEL_ID = os.environ.get('LLAMA_MODEL_PATH', r'C:\llama\Llama-3.2-90B-Vision-Instruct')
if os.path.isdir(MODEL_ID):
    print_err(f"Using local model from: {MODEL_ID}")
else:
    print_err(f"Using HuggingFace model ID: {MODEL_ID}")
```

**Result:**
- Python script reads from environment variable `LLAMA_MODEL_PATH`
- C# code already passes this via `LlamaConfig.GetModelPath()`
- Falls back to default path if not set
- Handles both directory paths and HuggingFace model IDs

---

### 3. Model Path Configuration Already Works ?
**File:** `ItemManager\PythonLlamaOcrClient.cs`

**Already has:**
```csharp
// Set environment variable for model path
processInfo.EnvironmentVariables["LLAMA_MODEL_PATH"] = _modelPath;
```

**And:**
```csharp
_modelPath = LlamaConfig.GetModelPath() ?? DefaultModelPath;
```

**Configuration file location:**
```
%LOCALAPPDATA%\ItemManager\llama_config.json
```

**To configure:**
1. Run app once (creates default config)
2. Close app
3. Edit `%LOCALAPPDATA%\ItemManager\llama_config.json`
4. Set `ModelPath` to your actual path
5. Restart app

---

## ?? **HOW TO FIX "Python/Model not found"**

### Step 1: Check Model Path ?
Your model is at: `c:\llama\Llama-3.2-90B-Vision-Instruct\`

### Step 2: Configure App ?
```json
// File: %LOCALAPPDATA%\ItemManager\llama_config.json
{
  "ModelPath": "c:\\llama\\Llama-3.2-90B-Vision-Instruct"
}
```

**Note:** Use lowercase `c:` to match your actual path!

### Step 3: Rebuild and Test ?
```powershell
# Rebuild the app:
dotnet build ItemManager\ItemManager.csproj -c Release

# Check that extract_text.py was copied:
Test-Path "ItemManager\bin\Release\net8.0-windows\extract_text.py"
# Should return: True

# Run the app and check debug output
```

---

## ?? **TEST BUTTON REMOVAL**

### Should We Remove It?
**Recommendation:** YES ?

**Reasons:**
1. OCR providers are tested automatically on launch
2. Status already shows if provider is available
3. Test button is redundant
4. Clutters the UI unnecessarily

### How to Remove:

**File:** `ItemManager\MainWindow.xaml` (around line 417-423)
```xml
<!-- REMOVE THIS: -->
<Button x:Name="BtnTestOcr" 
        Grid.Column="2"
        Content="?? Test" 
        Width="60" 
        Height="32"
        Click="BtnTestOcr_Click"
        ToolTip="Test if selected OCR provider is working"/>
```

**File:** `ItemManager\MainWindow.xaml.cs` or `MainWindow.Actions.cs`
```csharp
// REMOVE the BtnTestOcr_Click method
```

---

## ?? **INSTALLER UPDATES NEEDED**

### Files That Need to Be Included:

1. **extract_text.py** ?
   - Now automatically copied by build
   - Will be in output directory
   - NSIS/7-Zip installers will include it

2. **Python Requirements** ?
   - Does user have Python installed?
   - Do they have required packages?
   - Should we document this?

### Python Requirements for Offline Use:
```txt
torch
transformers
pillow
bitsandbytes
accelerate
```

**Installation:**
```bash
pip install torch transformers pillow bitsandbytes accelerate
```

---

## ?? **VERIFICATION CHECKLIST**

### After Rebuild:
- [ ] `extract_text.py` in output directory
- [ ] App finds the Python script
- [ ] Model path configurable via config file
- [ ] Error message is clear if model not found

### For Installer:
- [ ] NSIS installer includes `extract_text.py`
- [ ] 7-Zip installer includes `extract_text.py`
- [ ] Documentation mentions Python requirements

### For Offline Machine:
- [ ] Python 3.10+ installed
- [ ] Required packages installed
- [ ] Model downloaded to correct path
- [ ] Config file points to correct path
- [ ] App shows "Llama 90B (Python)" as available

---

## ?? **OFFLINE DEPLOYMENT GUIDE**

### What User Needs on Offline Machine:

1. **Python 3.10 or newer**
   ```
   Download: https://www.python.org/downloads/
   ```

2. **Python Packages**
   ```bash
   # On a machine with internet:
   pip download torch transformers pillow bitsandbytes accelerate -d ./python_packages
   
   # On offline machine:
   pip install --no-index --find-links=./python_packages torch transformers pillow bitsandbytes accelerate
   ```

3. **Llama Model**
   ```
   Download from HuggingFace: meta-llama/Llama-3.2-90B-Vision-Instruct
   Place in: c:\llama\Llama-3.2-90B-Vision-Instruct\
   ```

4. **ItemManager App**
   - Install using NSIS installer
   - `extract_text.py` will be copied automatically

5. **Configure Model Path**
   ```
   Edit: %LOCALAPPDATA%\ItemManager\llama_config.json
   Set: "ModelPath": "c:\\llama\\Llama-3.2-90B-Vision-Instruct"
   ```

---

## ?? **QUICK FIX COMMANDS**

### Rebuild with Python Script Included:
```powershell
# Build the app:
dotnet build ItemManager\ItemManager.csproj -c Release

# Verify Python script is there:
Get-Item "ItemManager\bin\Release\net8.0-windows\extract_text.py"
```

### Create Updated Installer:
```powershell
# NSIS installer (includes extract_text.py automatically):
.\CreateSimpleNSISInstaller.ps1

# Output: SimpleNSIS\ItemManager_Setup_v1.0.0.exe
```

### Configure Model Path:
```powershell
# Create/edit config:
$configPath = "$env:LOCALAPPDATA\ItemManager\llama_config.json"
@{
    ModelPath = "c:\llama\Llama-3.2-90B-Vision-Instruct"
    Endpoint = "http://localhost:11434/api/generate"
    ModelName = "llava"
    TimeoutSeconds = 300
} | ConvertTo-Json | Set-Content $configPath

# Restart ItemManager
```

---

## ? **SUMMARY OF CHANGES**

### Files Modified:
1. ? `ItemManager\ItemManager.csproj` - Added extract_text.py to build
2. ? `extract_text.py` - Made model path configurable via environment variable
3. ? `ItemManager\MainWindow.xaml` - Need to remove test button
4. ? `ItemManager\MainWindow.xaml.cs` or `.Actions.cs` - Need to remove test button handler

### Files Already Correct:
- ? `ItemManager\PythonLlamaOcrClient.cs` - Already passes model path
- ? `ItemManager\LlamaConfig.cs` - Already supports configuration

### What Works Now:
- ? Python script will be copied to output
- ? Model path is configurable
- ? Installer will include Python script
- ? Test button still there (should remove)

---

## ?? **NEXT STEPS**

### Immediate:
1. Remove test button from XAML
2. Remove test button click handler
3. Rebuild the app
4. Test Python OCR with correct model path

### For Distribution:
1. Create updated installer with Python script
2. Document Python requirements
3. Document model path configuration
4. Test on offline machine

### Documentation Needed:
- Python installation guide
- Package installation for offline use
- Model download instructions
- Configuration file location and format
