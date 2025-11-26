# ========================================
#  Download and Setup .NET 8 Installer
#  Stores it in project resources
# ========================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  .NET 8 Installer Resource Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$resourcesPath = "ItemManager\Resources\Prerequisites"
$dotnetInstaller = "$resourcesPath\windowsdesktop-runtime-8.0.11-win-x64.exe"

# Ensure directory exists
if (-not (Test-Path $resourcesPath)) {
    New-Item -Path $resourcesPath -ItemType Directory -Force | Out-Null
}

# Check if already downloaded
if (Test-Path $dotnetInstaller) {
    $existingSize = (Get-Item $dotnetInstaller).Length / 1MB
    Write-Host "? .NET 8 installer already exists:" -ForegroundColor Green
    Write-Host "   Location: $dotnetInstaller" -ForegroundColor Gray
    Write-Host "   Size: $([math]::Round($existingSize, 2)) MB" -ForegroundColor Gray
    Write-Host ""
    $response = Read-Host "Do you want to re-download it? (y/N)"
    if ($response -ne "y" -and $response -ne "Y") {
        Write-Host ""
        Write-Host "Using existing installer." -ForegroundColor Green
        Write-Host ""
        Write-Host "Press any key to exit..."
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        exit 0
    }
    Write-Host ""
}

# Download .NET 8 Desktop Runtime
Write-Host "Downloading .NET 8 Desktop Runtime..." -ForegroundColor Cyan
Write-Host "  Source: Microsoft evergreen link" -ForegroundColor Gray
Write-Host "  Target: $dotnetInstaller" -ForegroundColor Gray
Write-Host ""
Write-Host "This may take a few minutes (~55 MB)..." -ForegroundColor Yellow
Write-Host ""

try {
    $url = "https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe"
    
    # Download with progress
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest -Uri $url -OutFile $dotnetInstaller -UseBasicParsing -MaximumRedirection 10
    $ProgressPreference = 'Continue'
    
    if (Test-Path $dotnetInstaller) {
        $fileSize = (Get-Item $dotnetInstaller).Length / 1MB
        
        # Verify it's a valid file (should be at least 40 MB)
        if ($fileSize -gt 40) {
            Write-Host "? Downloaded successfully!" -ForegroundColor Green
            Write-Host ""
            Write-Host "File Details:" -ForegroundColor White
            Write-Host "  Location: $dotnetInstaller" -ForegroundColor Gray
            Write-Host "  Size: $([math]::Round($fileSize, 2)) MB" -ForegroundColor Gray
            Write-Host ""
            
            # Get file version
            try {
                $versionInfo = (Get-Item $dotnetInstaller).VersionInfo
                Write-Host "  Product: $($versionInfo.ProductName)" -ForegroundColor Gray
                Write-Host "  Version: $($versionInfo.FileVersion)" -ForegroundColor Gray
            } catch {}
            
            Write-Host ""
            Write-Host "========================================" -ForegroundColor Green
            Write-Host "  Setup Complete!" -ForegroundColor Green
            Write-Host "========================================" -ForegroundColor Green
            Write-Host ""
            Write-Host "The .NET 8 installer is now:" -ForegroundColor White
            Write-Host "  ? Stored in project resources" -ForegroundColor Green
            Write-Host "  ? Will be included in installers" -ForegroundColor Green
            Write-Host "  ? No need to re-download" -ForegroundColor Green
            Write-Host ""
            Write-Host "Next Steps:" -ForegroundColor White
            Write-Host "  1. Build your installer (NSIS or 7-Zip)" -ForegroundColor Gray
            Write-Host "  2. .NET 8 will be automatically included" -ForegroundColor Gray
            Write-Host "  3. Users get automatic .NET 8 installation" -ForegroundColor Gray
            Write-Host ""
            
        } else {
            Write-Host "? Downloaded file is too small ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Red
            Write-Host ""
            Write-Host "This usually means:" -ForegroundColor Yellow
            Write-Host "  - Download was interrupted" -ForegroundColor Gray
            Write-Host "  - Network error occurred" -ForegroundColor Gray
            Write-Host "  - File is corrupted" -ForegroundColor Gray
            Write-Host ""
            Remove-Item $dotnetInstaller -Force
            throw "Downloaded file is invalid"
        }
    } else {
        throw "Download failed - file not created"
    }
    
} catch {
    Write-Host "? Download failed!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Yellow
    Write-Host "  Manual Download Instructions" -ForegroundColor Yellow
    Write-Host "========================================" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Please download manually:" -ForegroundColor White
    Write-Host ""
    Write-Host "1??  Go to:" -ForegroundColor Cyan
    Write-Host "   https://dotnet.microsoft.com/download/dotnet/8.0" -ForegroundColor White
    Write-Host ""
    Write-Host "2??  Download:" -ForegroundColor Cyan
    Write-Host "   'Desktop Runtime' ? 'x64' (Windows)" -ForegroundColor White
    Write-Host ""
    Write-Host "3??  Save as:" -ForegroundColor Cyan
    Write-Host "   $dotnetInstaller" -ForegroundColor White
    Write-Host ""
    Write-Host "4??  Or place any .NET 8 installer in:" -ForegroundColor Cyan
    Write-Host "   $resourcesPath" -ForegroundColor White
    Write-Host ""
}

Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
