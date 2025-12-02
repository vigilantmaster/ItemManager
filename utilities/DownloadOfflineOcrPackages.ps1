# Downloads Python OCR packages for offline installation
# Run this on a machine with internet, then copy to target machine

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  OCR Offline Package Downloader" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$offlinePackagesDir = ".\ItemManager\Resources\PythonPackages"

# Create directory
if (-not (Test-Path $offlinePackagesDir)) {
    New-Item -Path $offlinePackagesDir -ItemType Directory -Force | Out-Null
    Write-Host "Created: $offlinePackagesDir" -ForegroundColor Green
} else {
    Write-Host "Directory exists: $offlinePackagesDir" -ForegroundColor Yellow
}

# Check Python
Write-Host "`nChecking Python..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "? Python found: $pythonVersion" -ForegroundColor Green
    } else {
        Write-Host "? Python not found!" -ForegroundColor Red
        Write-Host "Please install Python 3.10+ from https://www.python.org/downloads/" -ForegroundColor Yellow
        pause
        exit 1
    }
} catch {
    Write-Host "? Python not found!" -ForegroundColor Red
    Write-Host "Please install Python 3.10+ from https://www.python.org/downloads/" -ForegroundColor Yellow
    pause
    exit 1
}

# Check pip
Write-Host "`nChecking pip..." -ForegroundColor Yellow
try {
    $pipVersion = python -m pip --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "? pip found: $pipVersion" -ForegroundColor Green
    } else {
        Write-Host "? pip not found!" -ForegroundColor Red
        Write-Host "Installing pip..." -ForegroundColor Yellow
        python -m ensurepip --upgrade
    }
} catch {
    Write-Host "? pip not found!" -ForegroundColor Red
    pause
    exit 1
}

# Upgrade pip
Write-Host "`nUpgrading pip..." -ForegroundColor Yellow
python -m pip install --upgrade pip

# Download packages
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Downloading OCR Packages" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$packages = @(
    "easyocr",
    "Pillow",
    "pytesseract",
    "torch",
    "torchvision",
    "opencv-python-headless",
    "numpy",
    "scipy"
)

Write-Host "Downloading packages for offline installation..." -ForegroundColor Yellow
Write-Host "Target directory: $offlinePackagesDir`n" -ForegroundColor Gray

$totalPackages = $packages.Count
$currentPackage = 0

foreach ($pkg in $packages) {
    $currentPackage++
    Write-Host "[$currentPackage/$totalPackages] Downloading $pkg..." -ForegroundColor Cyan
    
    try {
        # Download package and all dependencies
        # Use --only-binary=:all: to satisfy pip requirements when using platform constraints
        python -m pip download $pkg --dest $offlinePackagesDir --only-binary=:all: --platform win_amd64 --python-version 3.10
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  ? $pkg downloaded successfully" -ForegroundColor Green
        } else {
            Write-Host "  ? $pkg download had warnings" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "  ? Failed to download $pkg" -ForegroundColor Red
        Write-Host "  Error: $_" -ForegroundColor Gray
    }
    
    Write-Host ""
}

# Calculate total size
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Download Summary" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$downloadedFiles = Get-ChildItem -Path $offlinePackagesDir -File -Recurse
$totalSize = ($downloadedFiles | Measure-Object -Property Length -Sum).Sum / 1MB

Write-Host "Files downloaded: $($downloadedFiles.Count)" -ForegroundColor Green
Write-Host "Total size: $([math]::Round($totalSize, 2)) MB" -ForegroundColor Green
Write-Host "Location: $offlinePackagesDir" -ForegroundColor Cyan

# Create installation script
Write-Host "`nCreating offline installation script..." -ForegroundColor Yellow

$installScript = @"
# Offline OCR Package Installer
# Run this on the target machine (no internet required)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Offline OCR Package Installer" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

`$packageDir = "`$PSScriptRoot\PythonPackages"

if (-not (Test-Path `$packageDir)) {
    Write-Host "? Package directory not found: `$packageDir" -ForegroundColor Red
    Write-Host "Please ensure you copied the PythonPackages folder." -ForegroundColor Yellow
    pause
    exit 1
}

Write-Host "Installing OCR packages from offline cache..." -ForegroundColor Yellow
Write-Host "Package directory: `$packageDir`n" -ForegroundColor Gray

try {
    python -m pip install --no-index --find-links="`$packageDir" easyocr Pillow pytesseract
    
    if (`$LASTEXITCODE -eq 0) {
        Write-Host "`n========================================" -ForegroundColor Green
        Write-Host "  Installation Complete!" -ForegroundColor Green
        Write-Host "========================================`n" -ForegroundColor Green
        
        Write-Host "Verifying installation..." -ForegroundColor Yellow
        
        `$easyocr = python -c "import easyocr; print('OK')" 2>`$null
        `$pil = python -c "import PIL; print('OK')" 2>`$null
        `$pytesseract = python -c "import pytesseract; print('OK')" 2>`$null
        
        if (`$easyocr -eq "OK" -and `$pil -eq "OK" -and `$pytesseract -eq "OK") {
            Write-Host "? All packages installed successfully!" -ForegroundColor Green
            Write-Host "`nYour system is ready for offline OCR!" -ForegroundColor Cyan
        } else {
            Write-Host "? Some packages may not have installed correctly" -ForegroundColor Yellow
        }
    } else {
        Write-Host "`n? Installation failed" -ForegroundColor Red
    }
} catch {
    Write-Host "`n? Installation error: `$_" -ForegroundColor Red
}

Write-Host "`nPress any key to exit..."
`$null = `$Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
"@

$installScriptPath = Join-Path $offlinePackagesDir "..\InstallOfflineOcrPackages.ps1"
$installScript | Out-File -FilePath $installScriptPath -Encoding UTF8
Write-Host "? Installation script created: $installScriptPath" -ForegroundColor Green

# Create README
$readme = @"
# Offline OCR Package Installation

## What's Included:
- EasyOCR + dependencies
- Pillow (PIL)
- pytesseract
- PyTorch (CPU version)
- All required dependencies

## Total Size: $([math]::Round($totalSize, 2)) MB

## Installation Instructions:

### On Target Machine (No Internet Required):

1. **Ensure Python 3.10+ is installed**
   - Download from: https://www.python.org/downloads/
   - Make sure to check "Add Python to PATH" during installation

2. **Copy these files to target machine:**
   - The entire `ItemManager\Resources` folder
   - This includes `PythonPackages\` subfolder

3. **Run the installer:**
   ```powershell
   cd ItemManager\Resources
   .\InstallOfflineOcrPackages.ps1
   ```

4. **Done!** OCR will work completely offline.

## What This Provides:

? **Offline OCR Installation**
- No internet needed after initial download
- Fast installation (no downloads)
- All dependencies included

? **Complete Package**
- EasyOCR models (in EasyOCR folder)
- Python packages (in PythonPackages folder)
- Installation script

? **Fully Offline Operation**
- First OCR scan: Loads models from Resources/EasyOCR
- No internet required at any time
- Perfect for air-gapped or restricted networks

## File Structure:
```
ItemManager\Resources\
??? EasyOCR\                    (Models - ~100 MB)
?   ??? model\
?       ??? craft_mlt_25k.pth
?       ??? english_g2.pth
??? PythonPackages\             (Python wheels - ~$([math]::Round($totalSize, 2)) MB)
?   ??? easyocr-*.whl
?   ??? Pillow-*.whl
?   ??? pytesseract-*.whl
?   ??? torch-*.whl
?   ??? ... (all dependencies)
??? InstallOfflineOcrPackages.ps1
```

## Troubleshooting:

### "Python not found"
- Install Python 3.10 or newer
- Make sure Python is in PATH

### "No module named 'easyocr'"
- Run the InstallOfflineOcrPackages.ps1 script
- Check that PythonPackages folder exists

### "Model files not found"
- Ensure EasyOCR folder is in Resources
- Check that .pth model files are present

---

**Generated on:** $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
**Package Count:** $($downloadedFiles.Count) files
**Total Size:** $([math]::Round($totalSize, 2)) MB
"@

$readmePath = Join-Path $offlinePackagesDir "README.txt"
$readme | Out-File -FilePath $readmePath -Encoding UTF8
Write-Host "? README created: $readmePath" -ForegroundColor Green

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  Download Complete!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "Next Steps:" -ForegroundColor Cyan
Write-Host "1. Copy the entire ItemManager\Resources folder to target machine" -ForegroundColor White
Write-Host "2. On target machine, run: .\ItemManager\Resources\InstallOfflineOcrPackages.ps1" -ForegroundColor White
Write-Host "3. Build installer with: .\Installers\App\CreateAppInstaller.ps1" -ForegroundColor White
Write-Host "`nThe installer will include all offline packages!" -ForegroundColor Green

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
