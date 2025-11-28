# CheckAndInstallOcrDependencies.ps1
# Smart installer that checks for YOLO/EasyOCR and installs if needed

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  ItemManager OCR Setup" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$hasInternet = $false
$needsInstall = $false

# Function to check if package is installed
function Test-PythonPackage {
    param([string]$packageName)
    try {
        $result = python -c "import $packageName; print('installed')" 2>$null
        return $result -eq "installed"
    } catch {
        return $false
    }
}

# Function to test internet connectivity
function Test-InternetConnection {
    try {
        $response = Test-Connection -ComputerName google.com -Count 1 -Quiet -ErrorAction SilentlyContinue
        return $response
    } catch {
        return $false
    }
}

# Check Python
Write-Host "Checking Python..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "? Python found: $pythonVersion" -ForegroundColor Green
    } else {
        Write-Host "? Python not found!" -ForegroundColor Red
        Write-Host "`nPython is required for OCR functionality." -ForegroundColor Yellow
        Write-Host "Download from: https://www.python.org/downloads/" -ForegroundColor Cyan
        Write-Host "After installing Python, run this script again." -ForegroundColor Gray
        pause
        exit 1
    }
} catch {
    Write-Host "? Python not found!" -ForegroundColor Red
    Write-Host "`nPython is required for OCR functionality." -ForegroundColor Yellow
    Write-Host "Download from: https://www.python.org/downloads/" -ForegroundColor Cyan
    Write-Host "After installing Python, run this script again." -ForegroundColor Gray
    pause
    exit 1
}

# Check existing packages
Write-Host "`nChecking installed OCR packages..." -ForegroundColor Yellow

$packages = @{
    "easyocr" = $false
    "PIL" = $false
    "pytesseract" = $false
}

# Create array copy of keys to avoid "Collection was modified" error
$packageKeys = @($packages.Keys)
foreach ($pkg in $packageKeys) {
    $installed = Test-PythonPackage $pkg
    $packages[$pkg] = $installed
    if ($installed) {
        Write-Host "  ? $pkg installed" -ForegroundColor Green
    } else {
        Write-Host "  ? $pkg not installed" -ForegroundColor Yellow
        $needsInstall = $true
    }
}

# If all packages are installed, we're done
if (-not $needsInstall) {
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "  All OCR Dependencies Installed!" -ForegroundColor Green
    Write-Host "========================================`n" -ForegroundColor Green
    
    Write-Host "Your system is ready for:" -ForegroundColor Cyan
    Write-Host "  ? YOLO + EasyOCR (Fast, accurate)" -ForegroundColor Green
    Write-Host "  ? Tesseract (Fallback)" -ForegroundColor Green
    
    Write-Host "`nPress any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 0
}

# Check for offline packages
$offlinePackagesDir = Join-Path $PSScriptRoot "Resources\PythonPackages"
$hasOfflinePackages = $false

if (Test-Path $offlinePackagesDir) {
    $offlineFiles = Get-ChildItem -Path $offlinePackagesDir -Filter "*.whl" -ErrorAction SilentlyContinue
    if ($offlineFiles -and $offlineFiles.Count -gt 0) {
        $hasOfflinePackages = $true
        Write-Host "`n? Offline packages found! ($($offlineFiles.Count) files)" -ForegroundColor Green
        Write-Host "  No internet connection required for installation." -ForegroundColor Cyan
    }
}

# Check internet connection
Write-Host "`nChecking internet connection..." -ForegroundColor Yellow
$hasInternet = Test-InternetConnection

if ($hasInternet) {
    Write-Host "? Internet connection available" -ForegroundColor Green
} elseif ($hasOfflinePackages) {
    Write-Host "? No internet connection detected" -ForegroundColor Yellow
    Write-Host "? But offline packages are available!" -ForegroundColor Green
    Write-Host "  Will use offline installation method." -ForegroundColor Cyan
} else {
    Write-Host "? No internet connection detected" -ForegroundColor Red
    Write-Host "`nOCR packages require internet to download, or offline packages." -ForegroundColor Yellow
    Write-Host "Please connect to the internet and run this script again." -ForegroundColor Gray
    Write-Host "`nAlternatively, run DownloadOfflineOcrPackages.ps1 on a machine with internet," -ForegroundColor Cyan
    Write-Host "then copy the Resources folder to this machine." -ForegroundColor Cyan
    Write-Host "`nNote: After initial installation, OCR works offline." -ForegroundColor Cyan
    pause
    exit 1
}

# Ask user if they want to install
Write-Host "`n========================================" -ForegroundColor Yellow
Write-Host "  Installation Required" -ForegroundColor Yellow
Write-Host "========================================`n" -ForegroundColor Yellow

Write-Host "The following packages need to be installed:" -ForegroundColor Cyan
if (-not $packages["easyocr"]) {
    Write-Host "  • EasyOCR (~100 MB + models)" -ForegroundColor White
}
if (-not $packages["PIL"]) {
    Write-Host "  • Pillow (image processing)" -ForegroundColor White
}
if (-not $packages["pytesseract"]) {
    Write-Host "  • pytesseract (Tesseract support)" -ForegroundColor White
}

if ($hasOfflinePackages) {
    Write-Host "`nInstallation method: Offline (from bundled packages)" -ForegroundColor Green
    Write-Host "Installation time: ~1-2 minutes" -ForegroundColor Gray
} else {
    Write-Host "`nInstallation method: Online (download from PyPI)" -ForegroundColor Yellow
    Write-Host "Estimated download: ~150-200 MB" -ForegroundColor Gray
    Write-Host "Installation time: ~5-10 minutes" -ForegroundColor Gray
}

Write-Host "`n" -NoNewline
$response = Read-Host "Do you want to install these packages now? (Y/N)"

if ($response -ne 'Y' -and $response -ne 'y') {
    Write-Host "`nInstallation cancelled." -ForegroundColor Yellow
    Write-Host "Note: OCR features will not work without these packages." -ForegroundColor Gray
    pause
    exit 0
}

# Install packages
Write-Host "`n========================================" -ForegroundColor Cyan
if ($hasOfflinePackages) {
    Write-Host "  Installing OCR Packages (Offline)" -ForegroundColor Cyan
} else {
    Write-Host "  Installing OCR Packages (Online)" -ForegroundColor Cyan
}
Write-Host "========================================`n" -ForegroundColor Cyan

$packagesToInstall = @()
if (-not $packages["easyocr"]) { $packagesToInstall += "easyocr" }
if (-not $packages["PIL"]) { $packagesToInstall += "Pillow" }
if (-not $packages["pytesseract"]) { $packagesToInstall += "pytesseract" }

$totalPackages = $packagesToInstall.Count
$currentPackage = 0

foreach ($pkg in $packagesToInstall) {
    $currentPackage++
    Write-Host "[$currentPackage/$totalPackages] Installing $pkg..." -ForegroundColor Cyan
    
    try {
        if ($hasOfflinePackages) {
            # Install from offline cache
            python -m pip install --no-index --find-links="$offlinePackagesDir" $pkg --no-warn-script-location
        } else {
            # Install from online PyPI
            python -m pip install $pkg --no-warn-script-location
        }
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  ? $pkg installed successfully" -ForegroundColor Green
        } else {
            Write-Host "  ? $pkg installation had warnings" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "  ? Failed to install $pkg" -ForegroundColor Red
        Write-Host "  Error: $_" -ForegroundColor Gray
    }
    
    Write-Host ""
}

# Verify installation
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Verifying Installation" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$allInstalled = $true
# Create array copy of keys to avoid "Collection was modified" error
$packageKeys = @($packages.Keys)
foreach ($pkg in $packageKeys) {
    $installed = Test-PythonPackage $pkg
    if ($installed) {
        Write-Host "  ? $pkg verified" -ForegroundColor Green
    } else {
        Write-Host "  ? $pkg verification failed" -ForegroundColor Red
        $allInstalled = $false
    }
}

Write-Host ""

# Final status
if ($allInstalled) {
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  Installation Complete!" -ForegroundColor Green
    Write-Host "========================================`n" -ForegroundColor Green
    
    Write-Host "Your system is now ready for:" -ForegroundColor Cyan
    Write-Host "  ? YOLO + EasyOCR (Fast, accurate OCR)" -ForegroundColor Green
    Write-Host "  ? Tesseract (Offline fallback)" -ForegroundColor Green
    
    Write-Host "`nNote:" -ForegroundColor Yellow
    Write-Host "  • First OCR scan will download models (~100 MB)" -ForegroundColor Gray
    Write-Host "  • This only happens once" -ForegroundColor Gray
    Write-Host "  • After that, OCR works completely offline" -ForegroundColor Gray
} else {
    Write-Host "========================================" -ForegroundColor Yellow
    Write-Host "  Installation Incomplete" -ForegroundColor Yellow
    Write-Host "========================================`n" -ForegroundColor Yellow
    
    Write-Host "Some packages failed to install." -ForegroundColor Red
    Write-Host "Please check the error messages above." -ForegroundColor Gray
    Write-Host "`nYou can try running this script again." -ForegroundColor Cyan
}

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
