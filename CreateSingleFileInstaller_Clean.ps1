# ========================================
#  ItemManager Single-File Installer Creator
#  (Auto-downloads .NET 8, Creates SFX EXE)
# ========================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager Single-File Installer Creator" -ForegroundColor Cyan
Write-Host "  (Auto-downloads .NET 8, Creates SFX EXE)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Configuration
$version = "1.0.0"
$packageName = "ItemManager_Setup_v$version"
$OutputPath = ".\PortableInstaller"
$packagePath = "$OutputPath\$packageName"

Write-Host "?? Package: $packageName" -ForegroundColor Cyan
Write-Host "?? Version: $version" -ForegroundColor Yellow
Write-Host ""

# Step 1: Build ItemManager
Write-Host "[1/7] Building ItemManager..." -ForegroundColor Cyan

$buildOutput = & dotnet build ItemManager\ItemManager.csproj -c Release 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "  ? Build failed!" -ForegroundColor Red
    Write-Host $buildOutput
    exit 1
}

Write-Host "  ? Build successful" -ForegroundColor Green

# Step 2: Create package structure
Write-Host "[2/7] Creating package structure..." -ForegroundColor Cyan

if (Test-Path $OutputPath) {
    Remove-Item -Path $OutputPath -Recurse -Force -ErrorAction SilentlyContinue
}

New-Item -Path $packagePath -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\ItemManager" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Prerequisites" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Documentation" -ItemType Directory -Force | Out-Null

Write-Host "  ? Package structure created" -ForegroundColor Green

# Step 3: Copy application files
Write-Host "[3/7] Copying application files..." -ForegroundColor Cyan

$sourceDir = "ItemManager\bin\Release\net8.0-windows"
if (-not (Test-Path $sourceDir)) {
    Write-Host "  ? Build output not found at: $sourceDir" -ForegroundColor Red
    exit 1
}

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

# Step 6: Download .NET 8 Runtime automatically
Write-Host "[6/7] Checking for .NET 8 Desktop Runtime..." -ForegroundColor Cyan

$dotnetInstallerPattern = "windowsdesktop-runtime-8.0*.exe"
$dotnetInstallerPath = Get-ChildItem -Path . -Filter $dotnetInstallerPattern -File -ErrorAction SilentlyContinue | Select-Object -First 1

if ($dotnetInstallerPath) {
    $fileSize = (Get-Item $dotnetInstallerPath.FullName).Length / 1MB
    Write-Host "  ? Found existing: $($dotnetInstallerPath.Name) ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
    Copy-Item -Path $dotnetInstallerPath.FullName -Destination "$packagePath\Prerequisites\" -Force
} else {
    Write-Host "  ??  .NET 8 installer not found locally" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  ?? .NET 8 Desktop Runtime is needed (~55 MB)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  Download link:" -ForegroundColor Yellow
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

# Step 7: Copy AutoInstall.ps1 and create SFX
Write-Host ""
Write-Host "[7/7] Creating self-extracting installer..." -ForegroundColor Cyan

# Copy the external AutoInstall.ps1 file
if (Test-Path "AutoInstall.ps1") {
    Copy-Item -Path "AutoInstall.ps1" -Destination "$packagePath\" -Force
    Write-Host "  ? Copied AutoInstall.ps1" -ForegroundColor Green
} else {
    Write-Host "  ? AutoInstall.ps1 not found!" -ForegroundColor Red
    Write-Host "  Please ensure AutoInstall.ps1 exists in the project root." -ForegroundColor Yellow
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
        # Create SFX config with proper temp extraction and auto-run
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
ExecuteFile="powershell.exe"
ExecuteParameters="-ExecutionPolicy Bypass -WindowStyle Normal -File AutoInstall.ps1"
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
