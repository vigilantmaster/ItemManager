# Install Python Dependencies for ItemManager OCR

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Install ItemManager OCR Dependencies" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Check Python
Write-Host "Checking Python..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    Write-Host "? Python found: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "? Python not found!" -ForegroundColor Red
    Write-Host "  Install Python from: https://www.python.org/downloads/" -ForegroundColor Gray
    pause
    exit 1
}

Write-Host "`nInstalling OCR packages..." -ForegroundColor Yellow

# Install EasyOCR (for YOLO OCR)
Write-Host "`n1. Installing EasyOCR (for YOLO)..." -ForegroundColor Cyan
python -m pip install easyocr

# Install Pillow (for image processing)
Write-Host "`n2. Installing Pillow..." -ForegroundColor Cyan
python -m pip install Pillow

# Install pytesseract (for Tesseract fallback)
Write-Host "`n3. Installing pytesseract..." -ForegroundColor Cyan
python -m pip install pytesseract

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  Installation Complete!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "Installed packages:" -ForegroundColor Yellow
Write-Host "  ? easyocr - Fast, accurate OCR" -ForegroundColor Green
Write-Host "  ? Pillow - Image processing" -ForegroundColor Green
Write-Host "  ? pytesseract - Tesseract fallback" -ForegroundColor Green

Write-Host "`nNote:" -ForegroundColor Yellow
Write-Host "  First run of EasyOCR will download models (~100 MB)" -ForegroundColor Gray
Write-Host "  This is normal and only happens once" -ForegroundColor Gray

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
