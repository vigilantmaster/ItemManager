# ========================================
#  ItemManager TRUE Single-File Installer
#  (One EXE - Nothing Else Needed!)
# ========================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager Single EXE Installer" -ForegroundColor Cyan
Write-Host "  (True Self-Extracting Executable)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if ps2exe is installed
$ps2exeInstalled = Get-Module -ListAvailable -Name ps2exe

if (-not $ps2exeInstalled) {
    Write-Host "??  ps2exe module not found!" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "This script requires ps2exe to create a true single-file EXE." -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Installing ps2exe..." -ForegroundColor Cyan
    
    try {
        Install-Module -Name ps2exe -Scope CurrentUser -Force -AllowClobber
        Write-Host "? ps2exe installed successfully!" -ForegroundColor Green
        Write-Host ""
    } catch {
        Write-Host "? Failed to install ps2exe" -ForegroundColor Red
        Write-Host ""
        Write-Host "Please install manually:" -ForegroundColor Yellow
        Write-Host "  Install-Module ps2exe -Scope CurrentUser" -ForegroundColor Gray
        Write-Host ""
        exit 1
    }
}

Import-Module ps2exe

# Configuration
$version = "1.0.0"
$packageName = "ItemManager_Setup_v$version"
$OutputPath = ".\PortableInstaller"
$packagePath = "$OutputPath\$packageName"

Write-Host "?? Package: $packageName" -ForegroundColor Cyan
Write-Host "?? Version: $version" -ForegroundColor Yellow
Write-Host ""

# Step 1: Build ItemManager
Write-Host "[1/8] Building ItemManager..." -ForegroundColor Cyan

$buildOutput = & dotnet build ItemManager\ItemManager.csproj -c Release 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "  ? Build failed!" -ForegroundColor Red
    exit 1
}

Write-Host "  ? Build successful" -ForegroundColor Green

# Step 2: Create package structure
Write-Host "[2/8] Creating package structure..." -ForegroundColor Cyan

if (Test-Path $OutputPath) {
    Remove-Item -Path $OutputPath -Recurse -Force -ErrorAction SilentlyContinue
}

New-Item -Path $packagePath -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\ItemManager" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Prerequisites" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Documentation" -ItemType Directory -Force | Out-Null

Write-Host "  ? Package structure created" -ForegroundColor Green

# Step 3: Copy application files
Write-Host "[3/8] Copying application files..." -ForegroundColor Cyan

$sourceDir = "ItemManager\bin\Release\net8.0-windows"
Copy-Item -Path "$sourceDir\*" -Destination "$packagePath\ItemManager\" -Recurse -Force
Write-Host "  ? Application files copied" -ForegroundColor Green

# Step 4: Copy help documentation
Write-Host "[4/8] Copying help documentation..." -ForegroundColor Cyan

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
Write-Host "[5/8] Setting up Tesseract OCR..." -ForegroundColor Cyan

$tessDataSource = "C:\Users\vigil\Pictures\Item manager\tessdata\eng.traineddata"
if (Test-Path $tessDataSource) {
    $tessDataDest = "$packagePath\ItemManager\tessdata"
    New-Item -Path $tessDataDest -ItemType Directory -Force | Out-Null
    Copy-Item -Path $tessDataSource -Destination $tessDataDest -Force
    Write-Host "  ? Tesseract data copied" -ForegroundColor Green
} else {
    Write-Host "  ??  Tesseract data not found" -ForegroundColor Yellow
}

# Step 6: Download .NET 8 Runtime
Write-Host "[6/8] Checking for .NET 8 Desktop Runtime..." -ForegroundColor Cyan

$dotnetInstallerPath = Get-ChildItem -Path . -Filter "windowsdesktop-runtime-8.0*.exe" -File -ErrorAction SilentlyContinue | Select-Object -First 1

if ($dotnetInstallerPath) {
    $fileSize = (Get-Item $dotnetInstallerPath.FullName).Length / 1MB
    Write-Host "  ? Found: $($dotnetInstallerPath.Name) ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
    Copy-Item -Path $dotnetInstallerPath.FullName -Destination "$packagePath\Prerequisites\" -Force
} else {
    Write-Host "  ?? Downloading .NET 8..." -ForegroundColor Cyan
    try {
        $url = "https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe"
        $dotnetFile = "$packagePath\Prerequisites\windowsdesktop-runtime-8.0-win-x64.exe"
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $url -OutFile $dotnetFile -UseBasicParsing
        $ProgressPreference = 'Continue'
        Write-Host "  ? Downloaded .NET 8" -ForegroundColor Green
    } catch {
        Write-Host "  ??  Download failed" -ForegroundColor Yellow
    }
}

# Copy AutoInstall.ps1
if (Test-Path "AutoInstall.ps1") {
    Copy-Item -Path "AutoInstall.ps1" -Destination "$packagePath\" -Force
} else {
    Write-Host "  ? AutoInstall.ps1 not found!" -ForegroundColor Red
    exit 1
}

# Step 7: Create ZIP
Write-Host ""
Write-Host "[7/8] Creating compressed package..." -ForegroundColor Cyan

Add-Type -AssemblyName System.IO.Compression.FileSystem
$zipPath = "$OutputPath\package_temp.zip"
[System.IO.Compression.ZipFile]::CreateFromDirectory($packagePath, $zipPath, 'Optimal', $false)

$zipSize = (Get-Item $zipPath).Length / 1MB
Write-Host "  ? Package compressed: $([math]::Round($zipSize, 2)) MB" -ForegroundColor Green

# Step 8: Create self-extracting PowerShell script that embeds the ZIP
Write-Host "[8/8] Creating single-file EXE installer..." -ForegroundColor Cyan

# Read ZIP as base64
$zipBytes = [System.IO.File]::ReadAllBytes($zipPath)
$zipBase64 = [Convert]::ToBase64String($zipBytes)

# Create the installer script
$installerScript = @"
# ItemManager Self-Extracting Installer v$version
# This is a self-contained installer with embedded data

`$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Windows.Forms

# Show installation prompt
`$result = [System.Windows.Forms.MessageBox]::Show(
    "Install ItemManager v$version?`n`nThis will automatically:`n• Check for .NET 8 Desktop Runtime`n• Install to %LOCALAPPDATA%\ItemManager`n• Create desktop shortcut`n`nClick OK to begin installation.",
    "ItemManager v$version Setup",
    [System.Windows.Forms.MessageBoxButtons]::OKCancel,
    [System.Windows.Forms.MessageBoxIcon]::Question
)

if (`$result -ne [System.Windows.Forms.DialogResult]::OK) {
    exit 0
}

try {
    Write-Host "ItemManager v$version Installer" -ForegroundColor Cyan
    Write-Host "==============================" -ForegroundColor Cyan
    Write-Host ""
    
    # Extract to temp folder
    `$tempPath = Join-Path `$env:TEMP "ItemManager_Setup_`$PID"
    New-Item -Path `$tempPath -ItemType Directory -Force | Out-Null
    
    Write-Host "Extracting installation files..." -ForegroundColor Cyan
    Write-Host "Location: `$tempPath" -ForegroundColor Gray
    Write-Host ""
    
    # Decode embedded ZIP data (at the end of this script)
    `$zipData = @'
$zipBase64
'@
    
    `$zipBytes = [Convert]::FromBase64String(`$zipData)
    `$zipPath = Join-Path `$tempPath "package.zip"
    [System.IO.File]::WriteAllBytes(`$zipPath, `$zipBytes)
    
    # Extract ZIP
    [System.IO.Compression.ZipFile]::ExtractToDirectory(`$zipPath, `$tempPath)
    Remove-Item `$zipPath -Force
    
    Write-Host "? Extraction complete" -ForegroundColor Green
    Write-Host ""
    
    # Run AutoInstall.ps1
    `$autoInstallPath = Join-Path `$tempPath "AutoInstall.ps1"
    
    if (Test-Path `$autoInstallPath) {
        Write-Host "Launching installer..." -ForegroundColor Cyan
        Write-Host ""
        & powershell.exe -ExecutionPolicy Bypass -WindowStyle Normal -File `$autoInstallPath
    } else {
        throw "AutoInstall.ps1 not found in package"
    }
    
} catch {
    [System.Windows.Forms.MessageBox]::Show(
        "Installation failed: `$(`$_.Exception.Message)",
        "Installation Error",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    )
    Write-Host ""
    Write-Host "Installation failed: `$(`$_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}
"@

# Save the PowerShell script
$scriptPath = "$OutputPath\installer_temp.ps1"
Set-Content -Path $scriptPath -Value $installerScript -Encoding UTF8

Write-Host "  Converting to EXE..." -ForegroundColor Cyan

# Convert PowerShell script to EXE using ps2exe
$exePath = "$OutputPath\ItemManager_Setup_v$version.exe"

try {
    Invoke-ps2exe -inputFile $scriptPath -outputFile $exePath `
        -noConsole `
        -title "ItemManager v$version Setup" `
        -product "ItemManager" `
        -copyright "ItemManager" `
        -version $version `
        -iconFile $null `
        -requireAdmin:$false `
        -STA
    
    if (Test-Path $exePath) {
        $exeSize = (Get-Item $exePath).Length / 1MB
        Write-Host "  ? Single-file EXE created: $([math]::Round($exeSize, 2)) MB" -ForegroundColor Green
        Write-Host "     Location: $exePath" -ForegroundColor Cyan
    } else {
        throw "EXE not created"
    }
} catch {
    Write-Host "  ? Failed to create EXE: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "The PowerShell installer script has been saved to:" -ForegroundColor Yellow
    Write-Host "  $scriptPath" -ForegroundColor Gray
    Write-Host ""
    Write-Host "You can run it with:" -ForegroundColor Yellow
    Write-Host "  powershell.exe -ExecutionPolicy Bypass -File `"$scriptPath`"" -ForegroundColor Gray
}

# Cleanup temp files
Remove-Item $zipPath -Force -ErrorAction SilentlyContinue
Remove-Item $scriptPath -Force -ErrorAction SilentlyContinue

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Single-File Installer Created!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "?? File: ItemManager_Setup_v$version.exe" -ForegroundColor Cyan
Write-Host "?? Location: $OutputPath" -ForegroundColor Gray
Write-Host ""
Write-Host "? TRUE single-file installer!" -ForegroundColor Green
Write-Host "   • No ZIP files needed" -ForegroundColor Gray
Write-Host "   • No batch files needed" -ForegroundColor Gray
Write-Host "   • Just ONE EXE!" -ForegroundColor Gray
Write-Host ""
Write-Host "Distribution:" -ForegroundColor White
Write-Host "  Share this file:" -ForegroundColor Cyan
Write-Host "    ItemManager_Setup_v$version.exe" -ForegroundColor Gray
Write-Host ""
Write-Host "User experience:" -ForegroundColor White
Write-Host "  1. Download the EXE" -ForegroundColor Gray
Write-Host "  2. Double-click it" -ForegroundColor Gray
Write-Host "  3. Click OK" -ForegroundColor Gray
Write-Host "  4. Done! ?" -ForegroundColor Green
Write-Host ""

Write-Host "Opening output folder..." -ForegroundColor Cyan
Start-Process explorer.exe -ArgumentList "$OutputPath"

Write-Host ""
Write-Host "Done! ??" -ForegroundColor Green
