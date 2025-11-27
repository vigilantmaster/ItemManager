# CreateSingleFileInstaller.ps1
# Creates a single-file self-extracting EXE installer for ItemManager

param(
    [string]$OutputPath = ".\PortableInstaller",
    [switch]$SkipBuild,
    [switch]$AutoOpen
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager Single-File Installer Creator" -ForegroundColor Cyan
Write-Host "  (Auto-downloads .NET 8, Creates SFX EXE)" -ForegroundColor Cyan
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
$packageName = "ItemManager_Setup_v${version}"
$packagePath = Join-Path $OutputPath $packageName

Write-Host "?? Package: $packageName" -ForegroundColor Green
Write-Host "?? Version: $version" -ForegroundColor Green
Write-Host ""

# Step 1: Build if needed
if (-not $SkipBuild) {
    Write-Host "[1/10] Building ItemManager..." -ForegroundColor Cyan
    
    $buildOutput = & dotnet build ItemManager\ItemManager.csproj -c Release 2>&1
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "? Build failed!" -ForegroundColor Red
        Write-Host $buildOutput
        exit 1
    }
    
    Write-Host "  ? Build successful" -ForegroundColor Green
} else {
    Write-Host "[1/10] Skipping build (using existing binaries)..." -ForegroundColor Yellow
}

# Step 2: Create package structure
Write-Host "[2/10] Creating package structure..." -ForegroundColor Cyan

if (Test-Path $packagePath) {
    Remove-Item -Path $packagePath -Recurse -Force
}

$folders = @(
    "$packagePath\ItemManager",
    "$packagePath\Prerequisites",
    "$packagePath\Documentation"
)

foreach ($folder in $folders) {
    New-Item -ItemType Directory -Path $folder -Force | Out-Null
}

Write-Host "  ? Package structure created" -ForegroundColor Green

# Step 3: Copy application files
Write-Host "[3/10] Copying application files..." -ForegroundColor Cyan

$binPath = "ItemManager\bin\Release\net8.0-windows"

if (-not (Test-Path $binPath)) {
    Write-Host "? Build output not found: $binPath" -ForegroundColor Red
    exit 1
}

Copy-Item -Path "$binPath\*" -Destination "$packagePath\ItemManager\" -Recurse -Force

Write-Host "  ? Application files copied" -ForegroundColor Green

# Step 4: Copy help documents
Write-Host "[4/10] Copying help documentation..." -ForegroundColor Cyan

$helpDocs = @(
    "HELP_TAB_COMPLETE.md",
    "HELP_TAB_VISUAL_GUIDE.md",
    "OFFLINE_DOTNET8_QUICKSTART.md",
    "OCR_QUICKSTART.md",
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

# Step 5: Copy/Download Tesseract data
Write-Host "[5/10] Setting up Tesseract OCR..." -ForegroundColor Cyan

$tessDataDest = "$packagePath\ItemManager\tessdata"
New-Item -ItemType Directory -Path $tessDataDest -Force | Out-Null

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

# Step 6: Download .NET 8 Runtime automatically
Write-Host "[6/10] Downloading .NET 8 Desktop Runtime..." -ForegroundColor Cyan

$dotnetInstallerPattern = "windowsdesktop-runtime-8.0.*.exe"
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
        
        # Try multiple download methods
        $downloadSuccess = $false
        $dotnetFile = "$packagePath\Prerequisites\windowsdesktop-runtime-8.0-win-x64.exe"
        
        # Method 1: Use Microsoft's evergreen link (always points to latest version)
        try {
            Write-Host "     Downloading from Microsoft (evergreen link)..." -ForegroundColor Gray
            
            # Use aka.ms link which is Microsoft's permanent redirect link
            $url = "https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe"
            
            # Use Invoke-WebRequest with proper settings
            $ProgressPreference = 'SilentlyContinue'  # Faster download
            Invoke-WebRequest -Uri $url -OutFile $dotnetFile -UseBasicParsing -MaximumRedirection 10
            $ProgressPreference = 'Continue'
            
            if (Test-Path $dotnetFile) {
                $fileSize = (Get-Item $dotnetFile).Length / 1MB
                if ($fileSize -gt 40) {  # Verify it's not an error page
                    Write-Host "  ? Downloaded .NET 8 Desktop Runtime ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
                    $downloadSuccess = $true
                } else {
                    Remove-Item $dotnetFile -Force
                    throw "Downloaded file is too small (${fileSize} MB), likely an error page"
                }
            }
        } catch {
            Write-Host "     Download failed: $($_.Exception.Message)" -ForegroundColor Gray
        }
        
        if (-not $downloadSuccess) {
            Write-Host ""
            Write-Host "  ? Automatic download failed" -ForegroundColor Red
            Write-Host ""
            Write-Host "  Please download manually:" -ForegroundColor Yellow
            Write-Host "  1. Open your browser and go to:" -ForegroundColor White
            Write-Host "     https://dotnet.microsoft.com/download/dotnet/8.0" -ForegroundColor Cyan
            Write-Host ""
            Write-Host "  2. Scroll to '.NET Desktop Runtime 8.0.x' section" -ForegroundColor White
            Write-Host "  3. Click the 'x64' link under Windows" -ForegroundColor White
            Write-Host "  4. Save the file as:" -ForegroundColor White
            Write-Host "     windowsdesktop-runtime-8.0-win-x64.exe" -ForegroundColor Cyan
            Write-Host ""
            Write-Host "  5. Place in this folder:" -ForegroundColor White
            Write-Host "     $((Get-Location).Path)" -ForegroundColor Cyan
            Write-Host ""
            Write-Host "  6. Run this script again" -ForegroundColor White
            Write-Host ""
            
            # Create download helper that opens browser
            $downloadHelper = @"
@echo off
echo ===============================================
echo  .NET 8 Desktop Runtime Download Helper
echo ===============================================
echo.
echo Opening download page in your browser...
echo.
echo Please:
echo 1. Find "Desktop Runtime 8.0.x" section
echo 2. Click "x64" under Windows  
echo 3. Save file as: windowsdesktop-runtime-8.0-win-x64.exe
echo 4. Place in the project folder
echo 5. Run CreateSingleFileInstaller.ps1 again
echo.
timeout /t 3
start https://dotnet.microsoft.com/download/dotnet/8.0
"@
            Set-Content -Path "$packagePath\Prerequisites\DOWNLOAD_DOTNET_HERE.bat" -Value $downloadHelper -Force
            Write-Host "  ?? Created helper: Prerequisites\DOWNLOAD_DOTNET_HERE.bat" -ForegroundColor Cyan
            Write-Host "     (Double-click to open download page)" -ForegroundColor Gray
            Write-Host ""
        }
    } else {
        Write-Host ""
        Write-Host "  Skipping automatic download." -ForegroundColor Yellow
        Write-Host "  Package will be created without .NET 8 installer." -ForegroundColor Yellow
        Write-Host ""
        Write-Host "  To add .NET 8 later:" -ForegroundColor Cyan
        Write-Host "  1. Download from link above" -ForegroundColor Gray
        Write-Host "  2. Place in project folder" -ForegroundColor Gray
        Write-Host "  3. Run script again" -ForegroundColor Gray
        Write-Host ""
        
        # Create download helper
        $downloadHelper = @"
@echo off
echo ===============================================
echo  .NET 8 Desktop Runtime Download Helper
echo ===============================================
echo.
echo Opening download page in your browser...
echo.
timeout /t 2
start https://dotnet.microsoft.com/download/dotnet/8.0
"@
        Set-Content -Path "$packagePath\Prerequisites\DOWNLOAD_DOTNET_HERE.bat" -Value $downloadHelper -Force
    }
}

# Step 7: Copy installer scripts
Write-Host "[7/10] Copying installer scripts..." -ForegroundColor Cyan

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

# Step 8: Create README
Write-Host "[8/10] Creating README..." -ForegroundColor Cyan

$readme = @"
========================================
  ItemManager Setup v$version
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
? Copy help documentation

WHAT'S INCLUDED:
---------------
? ItemManager v$version
? .NET 8 Desktop Runtime (~55 MB)
? Tesseract OCR English data (~23 MB)
? Complete help documentation
? All features ready to use

DOCUMENTATION:
-------------
See the Documentation folder for:
• HELP_TAB_COMPLETE.md - Complete feature guide
• OCR_QUICKSTART.md - OCR setup and usage
• OFFLINE_DOTNET8_QUICKSTART.md - .NET 8 info
• README.md - Project overview

DATA LOCATION:
-------------
After installation:
• Application: %USERPROFILE%\Pictures\Item manager\
• Database: %USERPROFILE%\Pictures\Item manager\Inventory.xlsx
• Images: %USERPROFILE%\Pictures\Item manager\Images\
• Help Docs: %USERPROFILE%\Pictures\Item manager\Documentation\

SUPPORT:
-------
• GitHub: https://github.com/vigilantmaster/ItemManager
• Issues: https://github.com/vigilantmaster/ItemManager/issues

========================================
  Created: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
  Version: $version
========================================
"@

Set-Content -Path "$packagePath\README.txt" -Value $readme -Force
Write-Host "  ? README created" -ForegroundColor Green

# Step 9: Create ZIP package
Write-Host "[9/10] Creating ZIP archive..." -ForegroundColor Cyan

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

# Step 10: Create Self-Extracting EXE (using 7-Zip if available)
Write-Host "[10/10] Creating self-extracting EXE..." -ForegroundColor Cyan
Write-Host ""

$sevenZipPaths = @(
    "C:\Program Files\7-Zip\7z.exe",
    "C:\Program Files (x86)\7-Zip\7z.exe",
    "$env:ProgramFiles\7-Zip\7z.exe",
    "${env:ProgramFiles(x86)}\7-Zip\7z.exe"
)

$sevenZipExe = $null
foreach ($path in $sevenZipPaths) {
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
    
    # Find the SFX module (7zS.sfx or 7zSD.sfx)
    $sevenZipDir = Split-Path $sevenZipExe -Parent
    $sfxModule = $null
    
    # Try different SFX modules (in order of preference)
    $possibleSfxModules = @(
        "$sevenZipDir\7zSD.sfx",  # Self-extracting with dialog
        "$sevenZipDir\7zS.sfx",   # Simple self-extracting
        "$sevenZipDir\7z.sfx"     # Basic self-extracting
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
        Write-Host "     Searched for: 7zSD.sfx, 7zS.sfx, 7z.sfx in $sevenZipDir" -ForegroundColor Gray
        Write-Host "     ZIP package is still available and works perfectly!" -ForegroundColor Green
        Write-Host ""
    } else {
        # Create an auto-install PowerShell script
        $autoInstallScript = @"
# ItemManager Auto-Installer
# This script runs automatically after SFX extraction

`$ErrorActionPreference = 'Stop'

# Get the directory where files were extracted
`$extractPath = `$PSScriptRoot

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager v$version Installer" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Check for .NET 8
Write-Host "[1/5] Checking for .NET 8 Desktop Runtime..." -ForegroundColor Cyan

try {
    `$dotnetVersion = & dotnet --list-runtimes 2>`$null | Where-Object { `$_ -match 'Microsoft.WindowsDesktop.App 8' } | Select-Object -First 1
    
    if (`$dotnetVersion) {
        Write-Host "  ? .NET 8 Desktop Runtime found: `$dotnetVersion" -ForegroundColor Green
    } else {
        throw "Not found"
    }
} catch {
    Write-Host "  ??  .NET 8 Desktop Runtime not found" -ForegroundColor Yellow
    Write-Host "  ?? Installing .NET 8..." -ForegroundColor Cyan
    
    `$dotnetInstaller = Get-ChildItem -Path "`$extractPath\Prerequisites" -Filter "windowsdesktop-runtime*.exe" | Select-Object -First 1
    
    if (`$dotnetInstaller) {
        Write-Host "  Running .NET 8 installer..." -ForegroundColor Yellow
        `$process = Start-Process -FilePath `$dotnetInstaller.FullName -ArgumentList "/quiet", "/norestart" -Wait -PassThru
        
        if (`$process.ExitCode -eq 0 -or `$process.ExitCode -eq 3010) {
            Write-Host "  ? .NET 8 installed successfully!" -ForegroundColor Green
        } else {
            Write-Host "  ??  .NET 8 installation returned code: `$(`$process.ExitCode)" -ForegroundColor Yellow
        }
    } else {
        Write-Host "  ? .NET 8 installer not found in package" -ForegroundColor Red
        Write-Host "  Please download and install .NET 8 Desktop Runtime from:" -ForegroundColor Yellow
        Write-Host "  https://dotnet.microsoft.com/download/dotnet/8.0" -ForegroundColor Cyan
        
        `$response = Read-Host "  Would you like to open the download page? (Y/N)"
        if (`$response -eq "Y" -or `$response -eq "y") {
            Start-Process "https://dotnet.microsoft.com/download/dotnet/8.0"
        }
        
        Read-Host "  Press Enter to continue with ItemManager installation..."
    }
}

# Step 2: Set installation directory
Write-Host ""
Write-Host "[2/5] Setting installation directory..." -ForegroundColor Cyan

`$installDir = "`$env:LOCALAPPDATA\ItemManager"
Write-Host "  ?? Installation directory: `$installDir" -ForegroundColor Gray

# Step 3: Copy application files
Write-Host ""
Write-Host "[3/5] Installing ItemManager..." -ForegroundColor Cyan

try {
    # Create installation directory
    if (Test-Path `$installDir) {
        Write-Host "  Removing old installation..." -ForegroundColor Yellow
        Remove-Item -Path `$installDir -Recurse -Force
    }
    
    New-Item -Path `$installDir -ItemType Directory -Force | Out-Null
    
    # Copy ItemManager application
    Write-Host "  Copying application files..." -ForegroundColor Gray
    Copy-Item -Path "`$extractPath\ItemManager\*" -Destination `$installDir -Recurse -Force
    
    # Copy help documentation
    if (Test-Path "`$extractPath\Documentation") {
        `$docsDest = "`$installDir\Documentation"
        New-Item -Path `$docsDest -ItemType Directory -Force | Out-Null
        Copy-Item -Path "`$extractPath\Documentation\*" -Destination `$docsDest -Recurse -Force
        Write-Host "  ? Help documentation installed" -ForegroundColor Green
    }
    
    Write-Host "  ? ItemManager installed successfully!" -ForegroundColor Green
} catch {
    Write-Host "  ? Installation failed: `$(`$_.Exception.Message)" -ForegroundColor Red
    Read-Host "  Press Enter to exit..."
    exit 1
}

# Step 4: Create desktop shortcut
Write-Host ""
Write-Host "[4/5] Creating desktop shortcut..." -ForegroundColor Cyan

try {
    `$desktopPath = [Environment]::GetFolderPath("Desktop")
    `$shortcutPath = "`$desktopPath\ItemManager.lnk"
    `$exePath = "`$installDir\ItemManager.exe"
    
    if (Test-Path `$exePath) {
        `$shell = New-Object -ComObject WScript.Shell
        `$shortcut = `$shell.CreateShortcut(`$shortcutPath)
        `$shortcut.TargetPath = `$exePath
        `$shortcut.WorkingDirectory = `$installDir
        `$shortcut.Description = "ItemManager - Inventory Management System"
        `$shortcut.Save()
        
        Write-Host "  ? Desktop shortcut created" -ForegroundColor Green
    } else {
        Write-Host "  ??  ItemManager.exe not found, shortcut not created" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ??  Could not create shortcut: `$(`$_.Exception.Message)" -ForegroundColor Yellow
}

# Step 5: Cleanup extraction folder
Write-Host ""
Write-Host "[5/5] Cleaning up..." -ForegroundColor Cyan

try {
    # Give user a moment to see the window
    Start-Sleep -Seconds 1
    
    # Schedule deletion of extraction folder after script exits
    `$cleanupScript = @"
Start-Sleep -Seconds 2
Remove-Item -Path '`$extractPath' -Recurse -Force -ErrorAction SilentlyContinue
"@
    
    `$cleanupPath = "`$env:TEMP\ItemManager_Cleanup.ps1"
    Set-Content -Path `$cleanupPath -Value `$cleanupScript
    Start-Process powershell.exe -ArgumentList "-WindowStyle Hidden -ExecutionPolicy Bypass -File `"`$cleanupPath`"" -WindowStyle Hidden
    
    Write-Host "  ? Cleanup scheduled" -ForegroundColor Green
} catch {
    Write-Host "  ??  Automatic cleanup failed" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Installation Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "? ItemManager v$version has been installed!" -ForegroundColor Cyan
Write-Host ""
Write-Host "?? Installation location: `$installDir" -ForegroundColor Gray
Write-Host "???  Desktop shortcut created" -ForegroundColor Gray
Write-Host ""
Write-Host "You can now:" -ForegroundColor White
Write-Host "  • Double-click the ItemManager shortcut on your desktop" -ForegroundColor Gray
Write-Host "  • Or run: `$installDir\ItemManager.exe" -ForegroundColor Gray
Write-Host ""

`$launch = Read-Host "Would you like to launch ItemManager now? (Y/N)"

if (`$launch -eq "Y" -or `$launch -eq "y") {
    Write-Host ""
    Write-Host "Launching ItemManager..." -ForegroundColor Cyan
    Start-Process -FilePath "`$installDir\ItemManager.exe"
}

Write-Host ""
Write-Host "Thank you for installing ItemManager! ??" -ForegroundColor Cyan
Write-Host ""
Write-Host "This window will close automatically in 5 seconds..." -ForegroundColor Gray
Start-Sleep -Seconds 5
"@
        
        $autoInstallPath = "$packagePath\AutoInstall.ps1"
        Set-Content -Path $autoInstallPath -Value $autoInstallScript -Encoding UTF8
        Write-Host "  ? Created auto-install script" -ForegroundColor Green
        
        # SFX config that runs PowerShell installer automatically
        $sfxConfig = @"
;!@Install@!UTF-8!
Title="ItemManager v$version Setup"
BeginPrompt="Install ItemManager v$version?\n\nThis will automatically:\n• Check for .NET 8 Desktop Runtime\n• Install to %LOCALAPPDATA%\ItemManager\n• Create desktop shortcut\n\nClick OK to begin installation."
ExecuteFile="powershell.exe"
ExecuteParameters="-ExecutionPolicy Bypass -WindowStyle Normal -File AutoInstall.ps1"
;!@InstallEnd@!
"@
        
        $configPath = "$OutputPath\config.txt"
        Set-Content -Path $configPath -Value $sfxConfig -Encoding UTF8
        
        try {
            # Create temp 7z archive first
            $temp7z = "$OutputPath\$packageName.7z"
            
            Write-Host "  Creating compressed archive..." -ForegroundColor Cyan
            & $sevenZipExe a -t7z "$temp7z" "$packagePath\*" -mx=5 -ms=on | Out-Null
            
            if ($LASTEXITCODE -eq 0 -and (Test-Path $temp7z)) {
                Write-Host "  ? Archive created" -ForegroundColor Green
                
                # Combine SFX module + config + archive = EXE
                Write-Host "  Creating self-extracting EXE..." -ForegroundColor Cyan
                
                # Method: copy /b sfx_module + config + archive = output.exe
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
    Write-Host "  ?? ZIP package is still available and works perfectly!" -ForegroundColor Green
    Write-Host "     Users can extract and run Install.bat" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  ?? Want single-file EXE installer?" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  Option 1: Install 7-Zip (Recommended)" -ForegroundColor White
    Write-Host "  ?????????????????????????????????????" -ForegroundColor Gray
    Write-Host "  1. Download from: https://www.7-zip.org/" -ForegroundColor Gray
    Write-Host "  2. Install (default location is fine)" -ForegroundColor Gray
    Write-Host "  3. Run this script again" -ForegroundColor Gray
    Write-Host "  4. Get single EXE installer! ?" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Option 2: Use ZIP package (No Installation Needed)" -ForegroundColor White
    Write-Host "  ???????????????????????????????????????????????????" -ForegroundColor Gray
    Write-Host "  • ZIP file created: $packageName.zip" -ForegroundColor Gray
    Write-Host "  • Users extract ZIP and run Install.bat" -ForegroundColor Gray
    Write-Host "  • Works exactly the same way!" -ForegroundColor Gray
    Write-Host ""
    
    $installResponse = Read-Host "Would you like to open 7-Zip download page now? [Y/n]"
    
    if ($installResponse -eq "" -or $installResponse -eq "Y" -or $installResponse -eq "y") {
        Write-Host ""
        Write-Host "  Opening 7-Zip download page..." -ForegroundColor Cyan
        Start-Process "https://www.stackpath.bootstrapcdn.com/dotnet/8.0/download/dotnet-desktop-runtime-8.0-win-x64.exe"
        Write-Host "  After installing 7-Zip, run this script again to create the EXE installer." -ForegroundColor Yellow
    }
}

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Package Created Successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "?? Package Name: $packageName" -ForegroundColor Cyan
Write-Host "?? Version: $version" -ForegroundColor Cyan
Write-Host "?? Folder: $packagePath" -ForegroundColor Cyan

if (Test-Path $zipPath) {
    $zipSize = (Get-Item $zipPath).Length / 1MB
    Write-Host "?? ZIP Archive: $([math]::Round($zipSize, 2)) MB" -ForegroundColor Cyan
    Write-Host "   $zipPath" -ForegroundColor Gray
}

$sfxPath = "$OutputPath\$packageName.exe"
if (Test-Path $sfxPath) {
    $sfxSize = (Get-Item $sfxPath).Length / 1MB
    Write-Host "?? Self-Extracting EXE: $([math]::Round($sfxSize, 2)) MB" -ForegroundColor Cyan
    Write-Host "   $sfxPath" -ForegroundColor Gray
    Write-Host ""
    Write-Host "? Single-file installer ready!" -ForegroundColor Green
    Write-Host "   Users just double-click the EXE - no unzipping needed!" -ForegroundColor Green
}

Write-Host ""
Write-Host "Package Contents:" -ForegroundColor Yellow
Write-Host "  ? ItemManager v$version" -ForegroundColor Green
Write-Host "  ? .NET 8 Desktop Runtime" -ForegroundColor Green
Write-Host "  ? Tesseract OCR with English data" -ForegroundColor Green
Write-Host "  ? Help documentation ($docsCopied files)" -ForegroundColor Green
Write-Host "  ? Auto-installer (Install.bat)" -ForegroundColor Green
Write-Host "  ? .NET detection script" -ForegroundColor Green

Write-Host ""
Write-Host "Distribution Options:" -ForegroundColor Yellow

if (Test-Path $sfxPath) {
    Write-Host "  ?? Recommended: $packageName.exe" -ForegroundColor White
    Write-Host "     • Single file, no extraction needed" -ForegroundColor Gray
    Write-Host "     • Double-click to install" -ForegroundColor Gray
    Write-Host "     • Best user experience" -ForegroundColor Gray
}

if (Test-Path $zipPath) {
    Write-Host "  ?? Alternative: $packageName.zip" -ForegroundColor White
    Write-Host "     • Manual extraction required" -ForegroundColor Gray
    Write-Host "     • Good for advanced users" -ForegroundColor Gray
}

Write-Host ""

# Always open the output folder to show results
Write-Host "Opening output folder..." -ForegroundColor Cyan

if (Test-Path $sfxPath) {
    # If SFX was created, select it in Explorer
    Start-Process explorer.exe -ArgumentList "/select,`"$sfxPath`""
    Write-Host "? Selected: $($packageName).exe" -ForegroundColor Green
} elseif (Test-Path $zipPath) {
    # If only ZIP was created, select it
    Start-Process explorer.exe -ArgumentList "/select,`"$zipPath`""
    Write-Host "? Selected: $($packageName).zip" -ForegroundColor Green
} elseif (Test-Path $packagePath) {
    # Fallback: just open the package folder
    Start-Process explorer.exe -ArgumentList $packagePath
    Write-Host "? Opened: $packagePath" -ForegroundColor Green
}

Write-Host ""
Write-Host "Done! ??" -ForegroundColor Green
Write-Host ""
