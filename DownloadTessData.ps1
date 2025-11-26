# DownloadTessData.ps1
# Downloads Tesseract trained data files for portable deployment

Write-Host "=======================================" -ForegroundColor Cyan
Write-Host "  Tesseract Data Downloader" -ForegroundColor Cyan
Write-Host "=======================================" -ForegroundColor Cyan
Write-Host ""

$tessDataUrl = "https://github.com/tesseract-ocr/tessdata/raw/main/eng.traineddata"
$outputDir = ".\tessdata"
$outputFile = Join-Path $outputDir "eng.traineddata"

# Create tessdata directory
if (-not (Test-Path $outputDir)) {
    Write-Host "[1/3] Creating tessdata directory..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
    Write-Host "      ? Directory created" -ForegroundColor Green
} else {
    Write-Host "[1/3] tessdata directory already exists" -ForegroundColor Green
}

# Check if file already exists
if (Test-Path $outputFile) {
    $fileSize = (Get-Item $outputFile).Length / 1MB
    Write-Host "[2/3] eng.traineddata already exists ($($fileSize.ToString('F2')) MB)" -ForegroundColor Green
    
    $response = Read-Host "      Do you want to re-download? (y/n)"
    if ($response -ne 'y') {
        Write-Host ""
        Write-Host "=======================================" -ForegroundColor Cyan
        Write-Host "  Tesseract data is ready!" -ForegroundColor Green
        Write-Host "=======================================" -ForegroundColor Cyan
        exit 0
    }
}

# Download the file
Write-Host "[2/3] Downloading eng.traineddata..." -ForegroundColor Yellow
Write-Host "      Source: $tessDataUrl" -ForegroundColor Gray
Write-Host "      This may take a few minutes (file is ~10 MB)..." -ForegroundColor Gray

try {
    # Use WebClient for progress reporting
    $webClient = New-Object System.Net.WebClient
    
    # Register progress event
    Register-ObjectEvent -InputObject $webClient -EventName DownloadProgressChanged -SourceIdentifier WebClient.DownloadProgressChanged -Action {
        $percent = $EventArgs.ProgressPercentage
        Write-Progress -Activity "Downloading eng.traineddata" -Status "$percent% Complete" -PercentComplete $percent
    } | Out-Null
    
    # Download the file
    $webClient.DownloadFile($tessDataUrl, $outputFile)
    
    # Unregister event
    Unregister-Event -SourceIdentifier WebClient.DownloadProgressChanged -ErrorAction SilentlyContinue
    
    $fileSize = (Get-Item $outputFile).Length / 1MB
    Write-Host "      ? Downloaded successfully ($($fileSize.ToString('F2')) MB)" -ForegroundColor Green
    
} catch {
    Write-Host "      ? Download failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Manual download instructions:" -ForegroundColor Yellow
    Write-Host "1. Open: $tessDataUrl" -ForegroundColor White
    Write-Host "2. Save the file as 'eng.traineddata'" -ForegroundColor White
    Write-Host "3. Place it in: $outputDir" -ForegroundColor White
    exit 1
}

# Verify the file
Write-Host "[3/3] Verifying downloaded file..." -ForegroundColor Yellow

if (Test-Path $outputFile) {
    $fileInfo = Get-Item $outputFile
    $fileSizeMB = $fileInfo.Length / 1MB
    
    if ($fileSizeMB -lt 1) {
        Write-Host "      ? File is too small ($($fileSizeMB.ToString('F2')) MB)" -ForegroundColor Red
        Write-Host "      The download may have failed. Please try again." -ForegroundColor Red
        exit 1
    }
    
    Write-Host "      ? File verified ($($fileSizeMB.ToString('F2')) MB)" -ForegroundColor Green
} else {
    Write-Host "      ? File not found after download" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "=======================================" -ForegroundColor Cyan
Write-Host "  Download Complete!" -ForegroundColor Green
Write-Host "=======================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Tesseract OCR data is ready for deployment." -ForegroundColor Green
Write-Host "The tessdata folder will be included in your installer." -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "• Run CreatePortableInstaller.ps1 to build your package" -ForegroundColor White
Write-Host "• The tessdata folder will be automatically included" -ForegroundColor White
Write-Host ""
