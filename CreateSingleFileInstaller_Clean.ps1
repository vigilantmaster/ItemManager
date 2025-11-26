# ========================================
#  ItemManager Single-File Installer Creator
#  (Auto-downloads .NET 8, Creates SFX EXE)
# ========================================
#
# PURPOSE:
#   Creates a single .EXE file that users can double-click to:
#   1. Extract files to temp folder (automatic)
#   2. Check/install .NET 8 Desktop Runtime (automatic)
#   3. Install ItemManager to %LOCALAPPDATA%\ItemManager
#   4. Create desktop shortcut
#   5. Clean up temp files
#
# REQUIREMENTS:
#   - .NET 8 SDK (to build ItemManager)
#   - 7-Zip (to create self-extracting EXE)
#   - PowerShell 5.1+ (built into Windows)
#
# OUTPUT:
#   - PortableInstaller\ItemManager_Setup_v1.0.0.exe (single file)
#   - This EXE contains: app files, .NET 8 installer, docs, and auto-installer script
#
# USAGE:
#   .\CreateSingleFileInstaller_Clean.ps1
#
# ========================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager Single-File Installer Creator" -ForegroundColor Cyan
Write-Host "  (Auto-downloads .NET 8, Creates SFX EXE)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# ========================================
# CONFIGURATION
# ========================================
# Change version number here for new releases
$version = "1.0.0"

# Package naming - automatically includes version
$packageName = "ItemManager_Setup_v$version"

# Output paths
$OutputPath = ".\PortableInstaller"  # Root output folder
$packagePath = "$OutputPath\$packageName"  # Specific version folder

Write-Host "?? Package: $packageName" -ForegroundColor Cyan
Write-Host "?? Version: $version" -ForegroundColor Yellow
Write-Host ""

# ========================================
# STEP 1: BUILD ITEMMANAGER
# ========================================
# Compiles the C# application in Release mode
# - Optimized for performance
# - No debug symbols (smaller size)
# - Production-ready binaries
Write-Host "[1/7] Building ItemManager..." -ForegroundColor Cyan

# Run dotnet build command
# -c Release = Release configuration (optimized)
# 2>&1 = Capture both stdout and stderr
$buildOutput = & dotnet build ItemManager\ItemManager.csproj -c Release 2>&1

# Check if build succeeded
# $LASTEXITCODE = exit code from previous command
# 0 = success, anything else = failure
if ($LASTEXITCODE -ne 0) {
    Write-Host "  ? Build failed!" -ForegroundColor Red
    Write-Host $buildOutput
    exit 1  # Stop script if build fails
}

Write-Host "  ? Build successful" -ForegroundColor Green

# ========================================
# STEP 2: CREATE PACKAGE STRUCTURE
# ========================================
# Creates the folder hierarchy that will be embedded in the EXE
# Structure:
#   ItemManager_Setup_v1.0.0/
#   ??? ItemManager/      ? Application files (EXE, DLLs, etc.)
#   ??? Prerequisites/    ? .NET 8 installer
#   ??? Documentation/    ? Help files
#   ??? AutoInstall.ps1   ? Auto-installer script (added in step 7)
Write-Host "[2/7] Creating package structure..." -ForegroundColor Cyan

# Clean up any existing output folder
# This ensures a fresh build every time
if (Test-Path $OutputPath) {
    Remove-Item -Path $OutputPath -Recurse -Force -ErrorAction SilentlyContinue
}

# Create folder structure
# -Force = Create parent folders if needed
# | Out-Null = Suppress output (cleaner console)
New-Item -Path $packagePath -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\ItemManager" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Prerequisites" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Documentation" -ItemType Directory -Force | Out-Null

Write-Host "  ? Package structure created" -ForegroundColor Green

# ========================================
# STEP 3: COPY APPLICATION FILES
# ========================================
# Copies compiled binaries from build output to package folder
# Includes: EXE, DLLs, config files, resources, etc.
Write-Host "[3/7] Copying application files..." -ForegroundColor Cyan

# Build output location (from Step 1)
# net8.0-windows = Target framework from .csproj
$sourceDir = "ItemManager\bin\Release\net8.0-windows"

# Verify build output exists
if (-not (Test-Path $sourceDir)) {
    Write-Host "  ? Build output not found at: $sourceDir" -ForegroundColor Red
    Write-Host "  This means the build in Step 1 didn't produce output." -ForegroundColor Yellow
    exit 1
}

# Copy everything from build output
# -Recurse = Include subdirectories
# -Force = Overwrite if files exist
Copy-Item -Path "$sourceDir\*" -Destination "$packagePath\ItemManager\" -Recurse -Force
Write-Host "  ? Application files copied" -ForegroundColor Green

# Step 4: Copy help documentation
Write-Host "[4/7] Copying help documentation..." -ForegroundColor Cyan

$helpDocs = @(
    "HELP_TAB_COMPLETE.md",
    "HELP_TAB_VISUAL_GUIDE.md",
    "OCR_QUICKSTART.md",
    "PORTABLE_OCR_COMPLETE_SOLUTION.md",
    "README.md"
)

$docsCopied = 0
foreach ($doc in $helpDocs) {
    if (Test-Path $doc) {
        Copy-Item -Path $doc -Destination "$packagePath\Documentation\" -Force
        $docsCopied++
    }
}

Write-Host "  ? Copied $docsCopied help documents" -ForegroundColor Green

# Step 5: Setup Tesseract OCR
Write-Host "[5/7] Setting up Tesseract OCR..." -ForegroundColor Cyan

$tessDataSource = "C:\Users\vigil\Pictures\Item manager\tessdata\eng.traineddata"
if (Test-Path $tessDataSource) {
    $tessDataDest = "$packagePath\ItemManager\tessdata"
    New-Item -Path $tessDataDest -ItemType Directory -Force | Out-Null
    Copy-Item -Path $tessDataSource -Destination $tessDataDest -Force
    Write-Host "  ? Tesseract data copied" -ForegroundColor Green
} else {
    Write-Host "  ??  Tesseract data not found at: $tessDataSource" -ForegroundColor Yellow
}

# Step 6: Include .NET 8 Runtime
Write-Host "[6/7] Including .NET 8 Desktop Runtime..." -ForegroundColor Cyan

$dotnetInstallerPattern = "windowsdesktop-runtime-8.0*.exe"

# Check Resources directory first (preferred location)
$dotnetInstallerPath = Get-ChildItem -Path "ItemManager\Resources\Prerequisites" -Filter $dotnetInstallerPattern -File -ErrorAction SilentlyContinue | Select-Object -First 1

if ($dotnetInstallerPath) {
    $fileSize = (Get-Item $dotnetInstallerPath.FullName).Length / 1MB
    Write-Host "  ? Found in Resources: $($dotnetInstallerPath.Name) ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
    Copy-Item -Path $dotnetInstallerPath.FullName -Destination "$packagePath\Prerequisites\" -Force
} else {
    # Fallback: check current directory
    $dotnetInstallerPath = Get-ChildItem -Path . -Filter $dotnetInstallerPattern -File -ErrorAction SilentlyContinue | Select-Object -First 1
    
    if ($dotnetInstallerPath) {
        $fileSize = (Get-Item $dotnetInstallerPath.FullName).Length / 1MB
        Write-Host "  ? Found in current directory: $($dotnetInstallerPath.Name) ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Yellow
        Copy-Item -Path $dotnetInstallerPath.FullName -Destination "$packagePath\Prerequisites\" -Force
    }
}

if (-not $dotnetInstallerPath) {
    Write-Host "  ??  .NET 8 installer not found" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  ?? TIP: Run this command to download and set it up:" -ForegroundColor Cyan
    Write-Host "     .\SetupDotNet8Resource.ps1" -ForegroundColor White
    Write-Host ""
    Write-Host "  This will:" -ForegroundColor Gray
    Write-Host "    • Download .NET 8 Desktop Runtime (~55 MB)" -ForegroundColor Gray
    Write-Host "    • Store it in ItemManager\Resources\Prerequisites" -ForegroundColor Gray
    Write-Host "    • Include it automatically in future builds" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Or download manually from:" -ForegroundColor Yellow
    Write-Host "  https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe" -ForegroundColor Cyan
    Write-Host ""
    
    $response = Read-Host "Would you like to try automatic download now? [Y/n]"
    
    if ($response -eq "" -or $response -eq "Y" -or $response -eq "y") {
        Write-Host ""
        Write-Host "  ??  Attempting to download .NET 8 Desktop Runtime..." -ForegroundColor Yellow
        Write-Host "     This may take a few minutes..." -ForegroundColor Yellow
        Write-Host ""
        
        $downloadSuccess = $false
        $dotnetFile = "$packagePath\Prerequisites\windowsdesktop-runtime-8.0-win-x64.exe"
        
        try {
            Write-Host "     Downloading from Microsoft (evergreen link)..." -ForegroundColor Gray
            
            $url = "https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe"
            
            $ProgressPreference = 'SilentlyContinue'
            Invoke-WebRequest -Uri $url -OutFile $dotnetFile -UseBasicParsing -MaximumRedirection 10
            $ProgressPreference = 'Continue'
            
            if (Test-Path $dotnetFile) {
                $fileSize = (Get-Item $dotnetFile).Length / 1MB
                if ($fileSize -gt 40) {
                    Write-Host "  ? Downloaded .NET 8 Desktop Runtime ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
                    $downloadSuccess = $true
                } else {
                    Remove-Item $dotnetFile -Force
                    throw "Downloaded file is too small"
                }
            }
        } catch {
            Write-Host "     Download failed: $($_.Exception.Message)" -ForegroundColor Gray
        }
        
        if (-not $downloadSuccess) {
            Write-Host ""
            Write-Host "  ? Automatic download failed" -ForegroundColor Red
            Write-Host ""
            Write-Host "  Please download manually from:" -ForegroundColor Yellow
            Write-Host "  https://dotnet.microsoft.com/download/dotnet/8.0" -ForegroundColor Cyan
            Write-Host ""
        }
    }
}

# ========================================
# STEP 7: CREATE SELF-EXTRACTING INSTALLER
# ========================================
# This step combines everything into a single .EXE file that:
# 1. Extracts files to temp folder when double-clicked
# 2. Automatically runs AutoInstall.ps1 after extraction
# 3. Provides a professional installation experience
#
# Requirements: 7-Zip must be installed on build machine
Write-Host ""
Write-Host "[7/7] Creating self-extracting installer..." -ForegroundColor Cyan

# ========================================
# Copy AutoInstall.ps1 Script
# ========================================
# This is the script that runs automatically after SFX extraction
# It handles: .NET 8 check/install, file copying, shortcut creation, cleanup
if (Test-Path "AutoInstall.ps1") {
    Copy-Item -Path "AutoInstall.ps1" -Destination "$packagePath\" -Force
    Write-Host "  ? Copied AutoInstall.ps1" -ForegroundColor Green
} else {
    Write-Host "  ? AutoInstall.ps1 not found!" -ForegroundColor Red
    Write-Host "  Please ensure AutoInstall.ps1 exists in the project root." -ForegroundColor Yellow
    Write-Host "  Without this file, the installer won't run automatically!" -ForegroundColor Yellow
    exit 1
}

# Check for 7-Zip
$sevenZipExe = $null
$possiblePaths = @(
    "C:\Program Files\7-Zip\7z.exe",
    "C:\Program Files (x86)\7-Zip\7z.exe",
    "$env:ProgramFiles\7-Zip\7z.exe",
    "${env:ProgramFiles(x86)}\7-Zip\7z.exe"
)

foreach ($path in $possiblePaths) {
    if (Test-Path $path) {
        $sevenZipExe = $path
        break
    }
}

if ($sevenZipExe) {
    Write-Host "  ? Found 7-Zip: $sevenZipExe" -ForegroundColor Green
    Write-Host "     Creating single-file EXE installer..." -ForegroundColor Cyan
    Write-Host ""
    
    $sfxPath = "$OutputPath\$packageName.exe"
    
    # Find the SFX module
    $sevenZipDir = Split-Path $sevenZipExe -Parent
    $sfxModule = $null
    
    $possibleSfxModules = @(
        "$sevenZipDir\7zSD.sfx",
        "$sevenZipDir\7zS.sfx",
        "$sevenZipDir\7z.sfx"
    )
    
    foreach ($module in $possibleSfxModules) {
        if (Test-Path $module) {
            $sfxModule = $module
            Write-Host "  ? Found SFX module: $([System.IO.Path]::GetFileName($module))" -ForegroundColor Green
            break
        }
    }
    
    if (-not $sfxModule) {
        Write-Host "  ??  No 7-Zip SFX module found" -ForegroundColor Yellow
    } else {
        # Create SFX config with BAT wrapper approach
        # Using Install.bat instead of direct PowerShell execution
        # BAT files are more reliably executed by 7-Zip SFX
        $sfxConfig = @"
;!@Install@!UTF-8!
Title="ItemManager v$version Setup"
BeginPrompt="Install ItemManager v$version?\n\nThis will automatically:\n• Check for .NET 8 Desktop Runtime\n• Install to %LOCALAPPDATA%\ItemManager\n• Create desktop shortcut\n\nClick OK to begin installation."
ExtractPathTitle="Extracting ItemManager Setup..."
ExtractPathText="Extracting to temporary folder..."
ExtractDialogText="Preparing installation..."
OverwriteMode=2
GUIMode=2
InstallPath=%%T\ItemManager_Setup
ExecuteFile="Install.bat"
ExecuteParameters=""
;!@InstallEnd@!
"@
        
        $configPath = "$OutputPath\config.txt"
        Set-Content -Path $configPath -Value $sfxConfig -Encoding UTF8
        
        try {
            # Create temp 7z archive
            $temp7z = "$OutputPath\$packageName.7z"
            
            Write-Host "  Creating compressed archive..." -ForegroundColor Cyan
            & $sevenZipExe a -t7z "$temp7z" "$packagePath\*" -mx=5 -ms=on | Out-Null
            
            if ($LASTEXITCODE -eq 0 -and (Test-Path $temp7z)) {
                Write-Host "  ? Archive created" -ForegroundColor Green
                
                # Combine SFX module + config + archive = EXE
                Write-Host "  Creating self-extracting EXE..." -ForegroundColor Cyan
                
                cmd /c copy /b "$sfxModule" + "$configPath" + "$temp7z" "$sfxPath" | Out-Null
                
                if (Test-Path $sfxPath) {
                    $sfxSize = (Get-Item $sfxPath).Length / 1MB
                    Write-Host "  ? Self-extracting EXE created: $([math]::Round($sfxSize, 2)) MB" -ForegroundColor Green
                    Write-Host "     Location: $sfxPath" -ForegroundColor Cyan
                } else {
                    Write-Host "  ??  Failed to create EXE" -ForegroundColor Yellow
                }
                
                # Clean up temp files
                Remove-Item $temp7z -Force -ErrorAction SilentlyContinue
            } else {
                Write-Host "  ??  Failed to create archive" -ForegroundColor Yellow
            }
        } catch {
            Write-Host "  ??  Error creating SFX: $($_.Exception.Message)" -ForegroundColor Yellow
        }
        
        Remove-Item -Path $configPath -Force -ErrorAction SilentlyContinue
    }
} else {
    Write-Host "  ??  7-Zip not found - cannot create single-file EXE installer" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  To get single-file EXE installer:" -ForegroundColor Cyan
    Write-Host "  1. Download 7-Zip from: https://www.7-zip.org/" -ForegroundColor Gray
    Write-Host "  2. Install it" -ForegroundColor Gray
    Write-Host "  3. Run this script again" -ForegroundColor Gray
    Write-Host ""
}

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Package Created Successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "?? Package Name: $packageName" -ForegroundColor Cyan
Write-Host "?? Version: $version" -ForegroundColor Yellow
Write-Host "?? Folder: $packagePath" -ForegroundColor Gray
Write-Host ""

if (Test-Path "$OutputPath\$packageName.exe") {
    $exeSize = (Get-Item "$OutputPath\$packageName.exe").Length / 1MB
    Write-Host "? Self-Extracting EXE: $([math]::Round($exeSize, 2)) MB" -ForegroundColor Green
    Write-Host "   $OutputPath\$packageName.exe" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "? Single-file installer ready!" -ForegroundColor Green
    Write-Host "   Users just double-click the EXE - no unzipping needed!" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "Package Contents:" -ForegroundColor White
Write-Host "  ? ItemManager v$version" -ForegroundColor Gray
if (Test-Path "$packagePath\Prerequisites\windowsdesktop-runtime*.exe") {
    Write-Host "  ? .NET 8 Desktop Runtime" -ForegroundColor Gray
}
if (Test-Path "$packagePath\ItemManager\tessdata\eng.traineddata") {
    Write-Host "  ? Tesseract OCR with English data" -ForegroundColor Gray
}
Write-Host "  ? AutoInstall.ps1 (automatic installer)" -ForegroundColor Gray
Write-Host "  ? Help documentation ($docsCopied files)" -ForegroundColor Gray
Write-Host ""

if (Test-Path "$OutputPath\$packageName.exe") {
    Write-Host "Distribution:" -ForegroundColor White
    Write-Host "  ?? Recommended: $packageName.exe" -ForegroundColor Cyan
    Write-Host "     • Single file, fully automatic installation" -ForegroundColor Gray
    Write-Host "     • Double-click to install" -ForegroundColor Gray
    Write-Host "     • Best user experience" -ForegroundColor Gray
    Write-Host ""
}

Write-Host "Opening output folder..." -ForegroundColor Cyan
if (Test-Path "$OutputPath\$packageName.exe") {
    Start-Process explorer.exe -ArgumentList "/select,`"$OutputPath\$packageName.exe`""
    Write-Host "? Selected: $packageName.exe" -ForegroundColor Green
} else {
    Start-Process explorer.exe -ArgumentList "$OutputPath"
}

Write-Host ""
Write-Host "Done! ??" -ForegroundColor Green
