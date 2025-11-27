# ========================================
#  ItemManager Auto-Installer
# ========================================
#
# PURPOSE:
#   Runs automatically after SFX extraction to install ItemManager
#   Handles all installation tasks without user intervention
#
# CALLED BY:
#   7-Zip SFX (self-extracting EXE) via config:
#   ExecuteFile="powershell.exe"
#   ExecuteParameters="-ExecutionPolicy Bypass -WindowStyle Normal -File AutoInstall.ps1"
#
# REQUIREMENTS:
#   - PowerShell 5.1+ (built into Windows 10+)
#   - Standard user rights (no admin required for main install)
#   - Admin rights only needed if .NET 8 installation required
#
# WHAT IT DOES:
#   1. Checks for .NET 8 Desktop Runtime
#   2. Installs .NET 8 if missing (automatic, silent)
#   3. Copies ItemManager to %LOCALAPPDATA%\ItemManager
#   4. Copies help documentation
#   5. Creates desktop shortcut
#   6. Cleans up temporary extraction folder
#   7. Optionally launches the application
#
# EXIT CODES:
#   0 = Success
#   1 = Critical error during installation
#
# ========================================

# Stop script on any error
# This ensures we don't continue if something fails
$ErrorActionPreference = 'Stop'

# ========================================
# GET EXTRACTION PATH
# ========================================
# $PSScriptRoot = Directory where this script is located
# When SFX extracts, it places files in TEMP folder like:
# C:\Users\<user>\AppData\Local\Temp\ItemManager_Setup\
#
# This variable tells us where all the extracted files are
$extractPath = $PSScriptRoot

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager Auto-Installer" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Extraction path: $extractPath" -ForegroundColor Gray
Write-Host ""

# Get version from folder structure
$version = "1.0.0"
if (Test-Path "$extractPath\ItemManager\ItemManager.exe") {
    try {
        $versionInfo = (Get-Item "$extractPath\ItemManager\ItemManager.exe").VersionInfo
        if ($versionInfo.ProductVersion) {
            $version = $versionInfo.ProductVersion
        }
    } catch {
        # Keep default version
    }
}

Write-Host "Installing ItemManager v$version" -ForegroundColor White
Write-Host ""

# ========================================
# STEP 1: CHECK FOR .NET 8 DESKTOP RUNTIME
# ========================================
# ItemManager requires .NET 8 Desktop Runtime to run
# This step checks if it's already installed on the system
#
# Why Desktop Runtime specifically?
# - Includes WPF (Windows Presentation Foundation) for UI
# - Includes Windows Forms support
# - Different from .NET SDK or ASP.NET Runtime
# - Users need this, not developers
Write-Host "[1/5] Checking for .NET 8 Desktop Runtime..." -ForegroundColor Cyan

$dotnetFound = $false
try {
    # Run dotnet command to list installed runtimes
    # 2>$null = Suppress errors (in case dotnet not installed)
    # Where-Object = Filter for Desktop Runtime version 8
    $dotnetVersion = & dotnet --list-runtimes 2>$null | 
        Where-Object { $_ -match 'Microsoft.WindowsDesktop.App 8' } | 
        Select-Object -First 1
    
    # If we found a match, .NET 8 is already installed
    if ($dotnetVersion) {
        Write-Host "  ? .NET 8 Desktop Runtime found" -ForegroundColor Green
        Write-Host "     Version: $dotnetVersion" -ForegroundColor Gray
        $dotnetFound = $true
    }
} catch {
    # dotnet command not found = .NET not installed
    # This is fine, we'll install it below
}

# ========================================
# INSTALL .NET 8 IF MISSING
# ========================================
# If .NET 8 was not found above, we need to install it
# The .NET installer should be in the package (added by CreateSingleFileInstaller_Clean.ps1)
if (-not $dotnetFound) {
    Write-Host "  ??  .NET 8 Desktop Runtime not found" -ForegroundColor Yellow
    Write-Host "  ?? Installing .NET 8..." -ForegroundColor Cyan
    Write-Host ""
    
    # Search for .NET installer in multiple locations
    # (In case SFX extraction structure varies)
    $possibleLocations = @(
        "$extractPath\Prerequisites",  # Standard location
        "$extractPath",                # Fallback: root
        "$extractPath\.."             # Fallback: parent folder
    )
    
    $dotnetInstaller = $null
    foreach ($location in $possibleLocations) {
        if (Test-Path $location) {
            # Look for any file matching pattern windowsdesktop-runtime*.exe
            # Example: windowsdesktop-runtime-8.0.5-win-x64.exe
            $found = Get-ChildItem -Path $location -Filter "windowsdesktop-runtime*.exe" -ErrorAction SilentlyContinue | 
                Select-Object -First 1
            if ($found) {
                $dotnetInstaller = $found
                Write-Host "  Found .NET installer at: $($dotnetInstaller.FullName)" -ForegroundColor Gray
                break  # Found it, stop searching
            }
        }
    }
    
    if ($dotnetInstaller) {
        Write-Host "  Running .NET 8 installer (this may take a few minutes)..." -ForegroundColor Yellow
        Write-Host "  Please wait..." -ForegroundColor Gray
        
        $process = Start-Process -FilePath $dotnetInstaller.FullName -ArgumentList "/quiet", "/norestart" -Wait -PassThru
        
        if ($process.ExitCode -eq 0) {
            Write-Host "  ? .NET 8 installed successfully!" -ForegroundColor Green
        } elseif ($process.ExitCode -eq 3010) {
            Write-Host "  ? .NET 8 installed (restart may be required)" -ForegroundColor Green
        } else {
            Write-Host "  ??  .NET 8 installation returned code: $($process.ExitCode)" -ForegroundColor Yellow
            Write-Host "  ItemManager may not work properly without .NET 8" -ForegroundColor Yellow
        }
    } else {
        Write-Host "  ? .NET 8 installer not found in package" -ForegroundColor Red
        Write-Host ""
        Write-Host "  Expected location:" -ForegroundColor Yellow
        Write-Host "  $extractPath\Prerequisites\windowsdesktop-runtime-8.0-win-x64.exe" -ForegroundColor Gray
        Write-Host ""
        Write-Host "  ItemManager requires .NET 8 Desktop Runtime to run." -ForegroundColor Yellow
        Write-Host "  Please download and install from:" -ForegroundColor Yellow
        Write-Host "  https://dotnet.microsoft.com/download/dotnet/8.0" -ForegroundColor Cyan
        Write-Host ""
        
        $response = Read-Host "  Would you like to open the download page now? (Y/N)"
        if ($response -eq "Y" -or $response -eq "y") {
            Start-Process "https://dotnet.microsoft.com/download/dotnet/8.0"
        }
        
        Write-Host ""
        Read-Host "  Press Enter to continue with ItemManager installation..."
    }
}

# Step 2: Set installation directory
Write-Host ""
Write-Host "[2/5] Setting installation directory..." -ForegroundColor Cyan

$installDir = "$env:LOCALAPPDATA\ItemManager"
Write-Host "  ?? Installation directory: $installDir" -ForegroundColor Gray

# Step 3: Copy application files
Write-Host ""
Write-Host "[3/5] Installing ItemManager..." -ForegroundColor Cyan

try {
    # Remove old installation if exists
    if (Test-Path $installDir) {
        Write-Host "  Removing previous installation..." -ForegroundColor Yellow
        Remove-Item -Path $installDir -Recurse -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 500  # Give file system a moment
    }
    
    # Create installation directory
    New-Item -Path $installDir -ItemType Directory -Force | Out-Null
    
    # Copy ItemManager application files
    Write-Host "  Copying application files..." -ForegroundColor Gray
    if (Test-Path "$extractPath\ItemManager") {
        Copy-Item -Path "$extractPath\ItemManager\*" -Destination $installDir -Recurse -Force
        Write-Host "  ? Application files copied" -ForegroundColor Green
    } else {
        throw "ItemManager folder not found in package. Extract path: $extractPath"
    }
    
    # Copy help documentation
    if (Test-Path "$extractPath\Documentation") {
        $docsDest = "$installDir\Documentation"
        New-Item -Path $docsDest -ItemType Directory -Force | Out-Null
        Copy-Item -Path "$extractPath\Documentation\*" -Destination $docsDest -Recurse -Force
        Write-Host "  ? Help documentation installed" -ForegroundColor Green
    }
    
    Write-Host "  ? ItemManager installed successfully!" -ForegroundColor Green
} catch {
    Write-Host "  ? Installation failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Debug information:" -ForegroundColor Yellow
    Write-Host "  Extract path: $extractPath" -ForegroundColor Gray
    Write-Host "  ItemManager folder exists: $(Test-Path "$extractPath\ItemManager")" -ForegroundColor Gray
    if (Test-Path "$extractPath\ItemManager") {
        Write-Host "  Files in ItemManager folder:" -ForegroundColor Gray
        Get-ChildItem "$extractPath\ItemManager" -Recurse | Select-Object -First 10 | ForEach-Object { Write-Host "    $_" -ForegroundColor Gray }
    }
    Write-Host ""
    Read-Host "  Press Enter to exit..."
    exit 1
}

# Step 4: Create desktop shortcut
Write-Host ""
Write-Host "[4/5] Creating desktop shortcut..." -ForegroundColor Cyan

try {
    $desktopPath = [Environment]::GetFolderPath("Desktop")
    $shortcutPath = "$desktopPath\ItemManager.lnk"
    $exePath = "$installDir\ItemManager.exe"
    
    if (Test-Path $exePath) {
        $shell = New-Object -ComObject WScript.Shell
        $shortcut = $shell.CreateShortcut($shortcutPath)
        $shortcut.TargetPath = $exePath
        $shortcut.WorkingDirectory = $installDir
        $shortcut.Description = "ItemManager - Inventory Management System"
        $shortcut.Save()
        
        Write-Host "  ? Desktop shortcut created" -ForegroundColor Green
    } else {
        Write-Host "  ??  ItemManager.exe not found at $exePath" -ForegroundColor Yellow
        Write-Host "  Shortcut not created" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ??  Could not create shortcut: $($_.Exception.Message)" -ForegroundColor Yellow
}

# Step 5: Cleanup extraction folder
Write-Host ""
Write-Host "[5/5] Cleaning up..." -ForegroundColor Cyan

try {
    # Schedule deletion of extraction folder after script exits
    $cleanupScript = @"
Start-Sleep -Seconds 2
if (Test-Path '$extractPath') {
    Remove-Item -Path '$extractPath' -Recurse -Force -ErrorAction SilentlyContinue
}
Remove-Item -Path '$env:TEMP\ItemManager_Cleanup_*.ps1' -Force -ErrorAction SilentlyContinue
"@
    
    $cleanupPath = "$env:TEMP\ItemManager_Cleanup_$PID.ps1"
    Set-Content -Path $cleanupPath -Value $cleanupScript -Force
    Start-Process powershell.exe -ArgumentList "-WindowStyle Hidden -ExecutionPolicy Bypass -File `"$cleanupPath`"" -WindowStyle Hidden
    
    Write-Host "  ? Cleanup scheduled" -ForegroundColor Green
} catch {
    Write-Host "  ??  Automatic cleanup failed - please delete temp files manually" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Installation Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "? ItemManager v$version has been installed!" -ForegroundColor Cyan
Write-Host ""
Write-Host "?? Installation location:" -ForegroundColor White
Write-Host "   $installDir" -ForegroundColor Gray
Write-Host ""
Write-Host "???  Desktop shortcut created:" -ForegroundColor White
Write-Host "   ItemManager.lnk" -ForegroundColor Gray
Write-Host ""
Write-Host "You can now:" -ForegroundColor White
Write-Host "  • Double-click the ItemManager shortcut on your desktop" -ForegroundColor Gray
Write-Host "  • Or run: $installDir\ItemManager.exe" -ForegroundColor Gray
Write-Host ""

$launch = Read-Host "Would you like to launch ItemManager now? (Y/N)"

if ($launch -eq "Y" -or $launch -eq "y") {
    Write-Host ""
    Write-Host "Launching ItemManager..." -ForegroundColor Cyan
    try {
        Start-Process -FilePath "$installDir\ItemManager.exe"
        Write-Host "? ItemManager launched!" -ForegroundColor Green
    } catch {
        Write-Host "??  Could not launch ItemManager: $($_.Exception.Message)" -ForegroundColor Yellow
        Write-Host "Please launch it manually from the desktop shortcut." -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Thank you for installing ItemManager! ??" -ForegroundColor Cyan
Write-Host ""
Write-Host "This window will close automatically in 5 seconds..." -ForegroundColor Gray
Start-Sleep -Seconds 5
