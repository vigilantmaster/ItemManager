# CreatePortableInstaller.ps1
# Creates a complete portable installer package for ItemManager with .NET 8 Runtime

param(
    [string]$OutputPath = ".\PortableInstaller",
    [switch]$SkipBuild,
    [switch]$AutoOpen
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager Portable Installer Creator" -ForegroundColor Cyan
Write-Host "  (with .NET 8 Runtime Support)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Get version from project file
$version = "1.0.0"
try {
    $csprojPath = "ItemManager\ItemManager.csproj"
    if (Test-Path $csprojPath) {
        [xml]$csproj = Get-Content $csprojPath
        $versionNode = $csproj.Project.PropertyGroup.Version
        if ($versionNode) {
            $version = $versionNode
        }
    }
} catch {
    Write-Host "??  Could not read version, using default: $version" -ForegroundColor Yellow
}

$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$packageName = "ItemManager_Portable_v${version}_${timestamp}"
$packagePath = Join-Path $OutputPath $packageName

Write-Host "?? Package: $packageName" -ForegroundColor Green
Write-Host ""

# Step 1: Build if needed
if (-not $SkipBuild) {
    Write-Host "[1/9] Building ItemManager..." -ForegroundColor Cyan
    
    $buildOutput = & dotnet build ItemManager\ItemManager.csproj -c Release 2>&1
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "? Build failed!" -ForegroundColor Red
        Write-Host $buildOutput
        exit 1
    }
    
    Write-Host "  ? Build successful" -ForegroundColor Green
} else {
    Write-Host "[1/9] Skipping build (using existing binaries)..." -ForegroundColor Yellow
}

# Step 2: Create package structure
Write-Host "[2/9] Creating package structure..." -ForegroundColor Cyan

if (Test-Path $packagePath) {
    Remove-Item -Path $packagePath -Recurse -Force
}

$folders = @(
    "$packagePath\ItemManager",
    "$packagePath\Prerequisites"
)

foreach ($folder in $folders) {
    New-Item -ItemType Directory -Path $folder -Force | Out-Null
}

Write-Host "  ? Package structure created" -ForegroundColor Green

# Step 3: Copy application files
Write-Host "[3/9] Copying application files..." -ForegroundColor Cyan

$binPath = "ItemManager\bin\Release\net8.0-windows"

if (-not (Test-Path $binPath)) {
    Write-Host "? Build output not found: $binPath" -ForegroundColor Red
    exit 1
}

# Copy all files
Copy-Item -Path "$binPath\*" -Destination "$packagePath\ItemManager\" -Recurse -Force

Write-Host "  ? Application files copied" -ForegroundColor Green

# Step 4: Copy/Download Tesseract data
Write-Host "[4/9] Setting up Tesseract OCR..." -ForegroundColor Cyan

$tessDataDest = "$packagePath\ItemManager\tessdata"
New-Item -ItemType Directory -Path $tessDataDest -Force | Out-Null

# Check multiple possible locations for eng.traineddata
$tessDataLocations = @(
    "$env:USERPROFILE\Pictures\Item manager\tessdata\eng.traineddata",
    "ItemManager\bin\Release\net8.0-windows\tessdata\eng.traineddata",
    "tessdata\eng.traineddata"
)

$tessDataFound = $false

foreach ($location in $tessDataLocations) {
    if (Test-Path $location) {
        Copy-Item -Path $location -Destination "$tessDataDest\eng.traineddata" -Force
        $tessDataFound = $true
        Write-Host "  ? Tesseract data copied from: $location" -ForegroundColor Green
        break
    }
}

if (-not $tessDataFound) {
    Write-Host "  ??  Tesseract data not found locally, downloading..." -ForegroundColor Yellow
    
    try {
        $tessUrl = "https://github.com/tesseract-ocr/tessdata/raw/main/eng.traineddata"
        Invoke-WebRequest -Uri $tessUrl -OutFile "$tessDataDest\eng.traineddata" -UseBasicParsing
        
        if (Test-Path "$tessDataDest\eng.traineddata") {
            $fileSize = (Get-Item "$tessDataDest\eng.traineddata").Length / 1MB
            Write-Host "  ? Downloaded eng.traineddata ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
        }
    } catch {
        Write-Host "  ? Failed to download Tesseract data: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "  ??  Package will be created without OCR support" -ForegroundColor Yellow
    }
}

# NEW Step 4.5: Copy help documentation
Write-Host "[4.5/9] Copying help documentation..." -ForegroundColor Cyan

$docsDest = "$packagePath\ItemManager\Documentation"
New-Item -ItemType Directory -Path $docsDest -Force | Out-Null

$helpDocs = @(
    "HELP_TAB_COMPLETE.md",
    "HELP_TAB_VISUAL_GUIDE.md",
    "OFFLINE_DOTNET8_QUICKSTART.md",
    "OFFLINE_DOTNET8_INSTALLER_COMPLETE.md",
    "OCR_QUICKSTART.md",
    "OCR_THREADING_FINAL_FIX.md",
    "README.md"
)

$docsCopied = 0
foreach ($doc in $helpDocs) {
    if (Test-Path $doc) {
        Copy-Item -Path $doc -Destination "$docsDest\" -Force
        $docsCopied++
    }
}

Write-Host "  ? Copied $docsCopied help documents" -ForegroundColor Green

# Step 5: Check for .NET 8 Runtime installer (with auto-download option)
Write-Host "[5/9] Checking for .NET 8 Runtime installer..." -ForegroundColor Cyan

$dotnetInstallerPattern = "windowsdesktop-runtime-8.0.*.exe"
$dotnetInstallerFound = $false
$dotnetInstallerPath = $null

# Check current directory
$installers = Get-ChildItem -Path . -Filter $dotnetInstallerPattern -File -ErrorAction SilentlyContinue

if ($installers) {
    $dotnetInstallerPath = $installers[0].FullName
    $dotnetInstallerFound = $true
}

if ($dotnetInstallerFound) {
    $fileSize = (Get-Item $dotnetInstallerPath).Length / 1MB
    Write-Host "  ? Found: $($installers[0].Name) ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
    
    # Copy to Prerequisites folder
    Copy-Item -Path $dotnetInstallerPath -Destination "$packagePath\Prerequisites\" -Force
    Write-Host "  ? .NET 8 Runtime included in package" -ForegroundColor Green
} else {
    Write-Host "  ??  .NET 8 Runtime installer not found locally" -ForegroundColor Yellow
    Write-Host ""
    
    $response = Read-Host "Would you like to download .NET 8 Desktop Runtime now? (~55 MB) [Y/n]"
    
    if ($response -eq "" -or $response -eq "Y" -or $response -eq "y") {
        Write-Host "  ??  Downloading .NET 8 Desktop Runtime (x64)..." -ForegroundColor Yellow
        Write-Host "     This may take a few minutes..." -ForegroundColor Yellow
        
        $downloadSuccess = $false
        $dotnetFile = "$packagePath\Prerequisites\windowsdesktop-runtime-8.0-win-x64.exe"
        
        # Use Microsoft's evergreen link (always points to latest version)
        try {
            Write-Host "     Downloading from Microsoft..." -ForegroundColor Gray
            
            # Use aka.ms link which is Microsoft's permanent redirect link
            $url = "https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe"
            
            # Use Invoke-WebRequest with proper settings
            $ProgressPreference = 'SilentlyContinue'  # Faster download
            Invoke-WebRequest -Uri $url -OutFile $dotnetFile -UseBasicParsing -MaximumRedirection 10
            $ProgressPreference = 'Continue'
            
            if (Test-Path $dotnetFile) {
                $fileSize = (Get-Item $dotnetFile).Length / 1MB
                if ($fileSize -gt 40) {
                    Write-Host "  ? Downloaded .NET 8 Runtime ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
                    $downloadSuccess = $true
                    $dotnetInstallerFound = $true
                } else {
                    Remove-Item $dotnetFile -Force
                }
            }
        } catch {
            Write-Host "  ? Download failed: $($_.Exception.Message)" -ForegroundColor Red
        }
        
        if (-not $downloadSuccess) {
            Write-Host ""
            Write-Host "  Please download manually:" -ForegroundColor Yellow
            Write-Host "  https://dotnet.microsoft.com/download/dotnet/8.0" -ForegroundColor Cyan
            Write-Host ""
        }
    }
    
    if (-not $dotnetInstallerFound) {
        Write-Host ""
        Write-Host "  To make this installer fully offline-capable:" -ForegroundColor Yellow
        Write-Host "  1. Download .NET 8 Desktop Runtime (x64):" -ForegroundColor Yellow
        Write-Host "     https://dotnet.microsoft.com/download/dotnet/8.0" -ForegroundColor Yellow
        Write-Host "  2. Look for: 'Desktop Runtime x64' installer" -ForegroundColor Yellow
        Write-Host "  3. Save as: windowsdesktop-runtime-8.0-win-x64.exe" -ForegroundColor Yellow
        Write-Host "  4. Place in this folder and run script again" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "  Package will be created but will require internet to install .NET 8" -ForegroundColor Yellow
        
        # Create a download helper script
        $downloadHelper = @"
@echo off
echo ===============================================
echo  .NET 8 Desktop Runtime Download Helper
echo ===============================================
echo.
echo Opening download page in your browser...
echo.
echo Please download: "Desktop Runtime x64"
echo Save it to this folder and run the script again.
echo.
timeout /t 2
start https://dotnet.microsoft.com/download/dotnet/8.0
"@
        
        Set-Content -Path "$packagePath\Prerequisites\DOWNLOAD_DOTNET_HERE.bat" -Value $downloadHelper -Force
        Write-Host "  ??  Created download helper: Prerequisites\DOWNLOAD_DOTNET_HERE.bat" -ForegroundColor Cyan
    }
}

# Step 6: Copy installer scripts
Write-Host "[6/9] Copying installer scripts..." -ForegroundColor Cyan

$scriptsToCopy = @{
    "Install.bat" = "$packagePath\Install.bat"
    "CheckDotNet.ps1" = "$packagePath\CheckDotNet.ps1"
}

foreach ($script in $scriptsToCopy.GetEnumerator()) {
    if (Test-Path $script.Key) {
        Copy-Item -Path $script.Key -Destination $script.Value -Force
        Write-Host "  ? Copied: $($script.Key)" -ForegroundColor Green
    } else {
        Write-Host "  ??  Not found: $($script.Key)" -ForegroundColor Yellow
    }
}

# Step 7: Create README
Write-Host "[7/9] Creating README..." -ForegroundColor Cyan

$readme = @"
========================================
  ItemManager Portable Installer
  Version: $version
========================================

SYSTEM REQUIREMENTS:
-------------------
• Windows 10 or later (x64)
• .NET 8 Desktop Runtime (included!)
• ~200 MB free disk space

INSTALLATION:
------------
1. Right-click "Install.bat"
2. Select "Run as Administrator" (recommended)
3. Follow the on-screen prompts

The installer will:
? Check for .NET 8 (install if needed)
? Copy application files
? Install Tesseract OCR
? Create desktop shortcut
? Preserve existing data (if any)

MANUAL INSTALLATION:
------------------
If automatic installation fails:

1. Install .NET 8 Desktop Runtime:
   Prerequisites\windowsdesktop-runtime-8.0.x-win-x64.exe
   
2. Copy ItemManager folder to:
   %USERPROFILE%\Pictures\Item manager\
   
3. Run: ItemManager\ItemManager.exe

FEATURES:
--------
? Inventory management with Excel backend
? Webcam integration for item photos
? OCR text recognition (Tesseract)
? Category organization
? Image thumbnail view
? Export to Excel
? Backup and restore tools

OFFLINE SUPPORT:
--------------
This package includes everything needed:
• .NET 8 Desktop Runtime (~55 MB)
• Tesseract OCR English data (~23 MB)
• All application files

No internet connection required for installation!

DATA LOCATION:
-------------
• Application: %USERPROFILE%\Pictures\Item manager\
• Excel Database: %USERPROFILE%\Pictures\Item manager\Inventory.xlsx
• Images: %USERPROFILE%\Pictures\Item manager\Images\

TROUBLESHOOTING:
--------------
If ItemManager doesn't start:

1. Verify .NET 8 is installed:
   • Run: CheckDotNet.ps1
   • Or manually install from Prerequisites folder

2. Check error logs:
   • %USERPROFILE%\Pictures\Item manager\error_log.txt

3. Try running as Administrator

4. Ensure antivirus isn't blocking ItemManager.exe

SUPPORT:
-------
• GitHub: https://github.com/vigilantmaster/ItemManager
• Issues: https://github.com/vigilantmaster/ItemManager/issues

========================================
  Created: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
========================================
"@

Set-Content -Path "$packagePath\README.txt" -Value $readme -Force
Write-Host "  ? README created" -ForegroundColor Green

# Step 8: Create ZIP package
Write-Host "[8/9] Creating ZIP archive..." -ForegroundColor Cyan

$zipPath = "$OutputPath\$packageName.zip"

if (Test-Path $zipPath) {
    Remove-Item -Path $zipPath -Force
}

try {
    Add-Type -Assembly "System.IO.Compression.FileSystem"
    [System.IO.Compression.ZipFile]::CreateFromDirectory($packagePath, $zipPath, "Optimal", $false)
    
    $zipSize = (Get-Item $zipPath).Length / 1MB
    Write-Host "  ? ZIP created: $([math]::Round($zipSize, 2)) MB" -ForegroundColor Green
} catch {
    Write-Host "  ? Failed to create ZIP: $($_.Exception.Message)" -ForegroundColor Red
}

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Package Created Successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "?? Package Name: $packageName" -ForegroundColor Cyan
Write-Host "?? Location: $packagePath" -ForegroundColor Cyan

if (Test-Path $zipPath) {
    Write-Host "?? ZIP Archive: $zipPath" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "Package Contents:" -ForegroundColor Yellow
Write-Host "  ? ItemManager application" -ForegroundColor Green
Write-Host "  ? Tesseract OCR with English data" -ForegroundColor Green

if ($dotnetInstallerFound) {
    Write-Host "  ? .NET 8 Desktop Runtime (offline installer)" -ForegroundColor Green
} else {
    Write-Host "  ? .NET 8 Runtime NOT included (download required)" -ForegroundColor Yellow
}

Write-Host "  ? Auto-installer (Install.bat)" -ForegroundColor Green
Write-Host "  ? .NET detection script (CheckDotNet.ps1)" -ForegroundColor Green
Write-Host "  ? README with instructions" -ForegroundColor Green

Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "  1. Test the installer on a clean system" -ForegroundColor White
Write-Host "  2. Distribute: $packageName.zip" -ForegroundColor White

if (-not $dotnetInstallerFound) {
    Write-Host "  3. OR download .NET 8 Runtime and recreate package for true offline support" -ForegroundColor White
}

Write-Host ""

# Always open the output folder to show results
Write-Host "Opening output folder..." -ForegroundColor Cyan

if (Test-Path $zipPath) {
    # Select the ZIP file in Explorer
    Start-Process explorer.exe -ArgumentList "/select,`"$zipPath`""
    Write-Host "? Selected: $($packageName).zip" -ForegroundColor Green
} elseif (Test-Path $packagePath) {
    # Fallback: just open the package folder
    Start-Process explorer.exe -ArgumentList $packagePath
    Write-Host "? Opened: $packagePath" -ForegroundColor Green
}

Write-Host ""
Write-Host "Done! ??" -ForegroundColor Green
