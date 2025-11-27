# ?? PILLOW/PIL IMPORT FIX

## ?? THE PROBLEM:

**Pillow shows as installed but import fails!**

```powershell
pip install pillow
# Shows: Requirement already satisfied

python -c "import PIL"
# ERROR: No module named PIL
```

---

## ?? COMMON CAUSES:

### **1. Wrong Python Environment**
- Multiple Python installations
- pip installs to different Python than you're running

### **2. Package Name Confusion**
- pip package name: `Pillow` (capital P)
- Import name: `PIL` (all caps)
- Old package name: `PIL` (deprecated)

### **3. Conflicting Installations**
- Old PIL and new Pillow both installed
- Corrupted package

---

## ? SOLUTIONS:

### **Solution 1: Verify Python/pip Match**

```powershell
# Check which Python
python --version
Get-Command python

# Check which pip
Get-Command pip

# They should point to same Python installation!
```

**If mismatched:**
```powershell
# Use python -m pip instead
python -m pip install --upgrade Pillow
```

---

### **Solution 2: Clean Reinstall**

```powershell
# Uninstall both old and new
pip uninstall PIL Pillow -y

# Clear pip cache
pip cache purge

# Reinstall Pillow
pip install --upgrade Pillow

# Test
python -c "from PIL import Image; print('OK')"
```

---

### **Solution 3: Force Reinstall**

```powershell
pip install --force-reinstall --no-cache-dir Pillow
```

---

### **Solution 4: Use Python Module**

```powershell
# Instead of pip command, use:
python -m pip install --upgrade Pillow

# This ensures you're installing to the correct Python
```

---

## ?? VERIFICATION:

**Test 1: Check installation**
```powershell
pip show Pillow
# Should show: Name: Pillow, Version: x.x.x
```

**Test 2: Check import**
```powershell
python -c "import PIL; print(PIL.__version__)"
# Should print version number
```

**Test 3: Check Image module**
```powershell
python -c "from PIL import Image; print('Image module OK')"
# Should print: Image module OK
```

**Test 4: Full test**
```powershell
python -c "from PIL import Image; import io; img = Image.new('RGB', (10,10)); print('Pillow working!')"
# Should print: Pillow working!
```

---

## ?? COMPLETE FIX SCRIPT:

Save as `FixPillow.ps1`:

```powershell
Write-Host "Fixing Pillow/PIL installation..." -ForegroundColor Cyan

# 1. Check Python
Write-Host "`n1. Checking Python..." -ForegroundColor Yellow
$pythonPath = (Get-Command python).Source
Write-Host "   Python: $pythonPath" -ForegroundColor Gray

# 2. Uninstall old versions
Write-Host "`n2. Removing old versions..." -ForegroundColor Yellow
python -m pip uninstall PIL Pillow -y 2>$null

# 3. Clear cache
Write-Host "`n3. Clearing pip cache..." -ForegroundColor Yellow
python -m pip cache purge

# 4. Install Pillow
Write-Host "`n4. Installing Pillow..." -ForegroundColor Yellow
python -m pip install --upgrade Pillow

# 5. Test
Write-Host "`n5. Testing..." -ForegroundColor Yellow
$test = python -c "from PIL import Image; print('OK')" 2>&1
if ($test -match "OK") {
    Write-Host "   ? Pillow installed successfully!" -ForegroundColor Green
} else {
    Write-Host "   ? Test failed: $test" -ForegroundColor Red
}

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
```

**Run:**
```powershell
.\FixPillow.ps1
```

---

## ?? DIAGNOSTIC COMMANDS:

**Check all Python installations:**
```powershell
Get-Command python -All
```

**Check all pip installations:**
```powershell
Get-Command pip -All
```

**List installed packages:**
```powershell
pip list | Select-String "Pillow|PIL"
```

**Check site-packages location:**
```powershell
python -c "import site; print(site.getsitepackages())"
```

**Manual check in site-packages:**
```powershell
# Get site-packages path
$sitePath = python -c "import site; print(site.getsitepackages()[0])"
# Look for PIL folder
Test-Path "$sitePath\PIL"
```

---

## ?? WHY THIS HAPPENS:

**History:**
1. Old package was called `PIL` (Python Imaging Library)
2. Project abandoned, forked as `Pillow`
3. Pillow maintained compatibility, imports as `PIL`
4. But pip package is called `Pillow`

**So:**
- Install: `pip install Pillow` ?
- Import: `import PIL` or `from PIL import Image` ?
- Don't: `pip install PIL` (old, broken) ?

---

## ? FINAL VERIFICATION:

After fixing, run this:

```powershell
# Complete test
python -c "
from PIL import Image
import io

# Create test image
img = Image.new('RGB', (100, 100), color='red')

# Save to bytes
buf = io.BytesIO()
img.save(buf, format='PNG')

print('? Pillow fully functional!')
"
```

**Should output:** `? Pillow fully functional!`

---

## ?? FOR TARGET MACHINE:

**Quick fix on target machine:**

```powershell
# Run as administrator (if needed)
python -m pip install --upgrade --force-reinstall Pillow

# Test
python -c "from PIL import Image; print('OK')"
```

**Then test Llama setup:**
```powershell
.\TestLlamaSetup_TargetMachine.ps1
```

---

**Created:** November 27, 2025  
**For:** Pillow/PIL import issues  
**Quick Fix:** `python -m pip install --force-reinstall Pillow`
