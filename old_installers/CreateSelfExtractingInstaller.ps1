# ========================================
#  ItemManager TRUE Self-Extracting Installer Creator
#  (No 7-Zip required! Uses PowerShell + .NET)
# ========================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager Self-Extracting Installer" -ForegroundColor Cyan
Write-Host "  (PowerShell Edition - No 7-Zip needed!)" -ForegroundColor Cyan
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

# Step 6: Download .NET 8 Runtime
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
    Write-Host "  ?? Attempting to download .NET 8 Desktop Runtime..." -ForegroundColor Cyan
    
    $downloadSuccess = $false
    $dotnetFile = "$packagePath\Prerequisites\windowsdesktop-runtime-8.0-win-x64.exe"
    
    try {
        $url = "https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe"
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $url -OutFile $dotnetFile -UseBasicParsing -MaximumRedirection 10
        $ProgressPreference = 'Continue'
        
        if (Test-Path $dotnetFile) {
            $fileSize = (Get-Item $dotnetFile).Length / 1MB
            if ($fileSize -gt 40) {
                Write-Host "  ? Downloaded .NET 8 Desktop Runtime ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
                $downloadSuccess = $true
            }
        }
    } catch {
        Write-Host "  ? Download failed" -ForegroundColor Red
    }
}

# Step 7: Copy AutoInstall.ps1
if (Test-Path "AutoInstall.ps1") {
    Copy-Item -Path "AutoInstall.ps1" -Destination "$packagePath\" -Force
    Write-Host "  ? Copied AutoInstall.ps1" -ForegroundColor Green
} else {
    Write-Host "  ? AutoInstall.ps1 not found!" -ForegroundColor Red
    exit 1
}

# Step 7: Create PowerShell-based self-extracting EXE
Write-Host ""
Write-Host "[7/7] Creating PowerShell self-extracting installer..." -ForegroundColor Cyan

# Create the ZIP file
$zipPath = "$OutputPath\$packageName.zip"
Write-Host "  Creating ZIP archive..." -ForegroundColor Cyan

Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory($packagePath, $zipPath, 'Optimal', $false)

$zipSize = (Get-Item $zipPath).Length / 1MB
Write-Host "  ? ZIP created: $([math]::Round($zipSize, 2)) MB" -ForegroundColor Green

# Create the self-extracting PowerShell script
Write-Host "  Creating self-extracting EXE wrapper..." -ForegroundColor Cyan

$extractorScript = @'
# ItemManager Self-Extracting Installer
# This script embeds a ZIP file and extracts + runs it

$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Windows.Forms

# Show installation prompt
$result = [System.Windows.Forms.MessageBox]::Show(
    "Install ItemManager v{VERSION}?`n`nThis will automatically:`n• Check for .NET 8 Desktop Runtime`n• Install to %LOCALAPPDATA%\ItemManager`n• Create desktop shortcut`n`nClick OK to begin installation.",
    "ItemManager v{VERSION} Setup",
    [System.Windows.Forms.MessageBoxButtons]::OKCancel,
    [System.Windows.Forms.MessageBoxIcon]::Question
)

if ($result -ne [System.Windows.Forms.DialogResult]::OK) {
    exit 0
}

try {
    # Extract embedded ZIP to temp folder
    $tempPath = Join-Path $env:TEMP "ItemManager_Setup_$PID"
    New-Item -Path $tempPath -ItemType Directory -Force | Out-Null
    
    Write-Host "Extracting to: $tempPath" -ForegroundColor Cyan
    
    # Get the path to this script/EXE
    $selfPath = $MyInvocation.MyCommand.Path
    if (-not $selfPath) {
        $selfPath = $PSCommandPath
    }
    
    # Read the embedded ZIP data (starts after the PowerShell script)
    $zipStartMarker = "#ZIP_DATA_START#"
    $scriptContent = Get-Content $selfPath -Raw
    $markerIndex = $scriptContent.IndexOf($zipStartMarker)
    
    if ($markerIndex -eq -1) {
        throw "Could not find embedded ZIP data"
    }
    
    # Extract ZIP bytes after marker
    $zipStartByte = [System.Text.Encoding]::UTF8.GetByteCount($scriptContent.Substring(0, $markerIndex + $zipStartMarker.Length))
    $allBytes = [System.IO.File]::ReadAllBytes($selfPath)
    $zipBytes = $allBytes[$zipStartByte..($allBytes.Length - 1)]
    
    # Save ZIP to temp file
    $tempZip = Join-Path $tempPath "package.zip"
    [System.IO.File]::WriteAllBytes($tempZip, $zipBytes)
    
    # Extract ZIP
    [System.IO.Compression.ZipFile]::ExtractToDirectory($tempZip, $tempPath)
    Remove-Item $tempZip -Force
    
    # Run AutoInstall.ps1
    $autoInstallPath = Join-Path $tempPath "AutoInstall.ps1"
    if (Test-Path $autoInstallPath) {
        & powershell.exe -ExecutionPolicy Bypass -WindowStyle Normal -File $autoInstallPath
    } else {
        throw "AutoInstall.ps1 not found in package"
    }
    
} catch {
    [System.Windows.Forms.MessageBox]::Show(
        "Installation failed: $($_.Exception.Message)",
        "Installation Error",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    )
    exit 1
}

#ZIP_DATA_START#
'@

# Replace version placeholder
$extractorScript = $extractorScript.Replace('{VERSION}', $version)

# Create final EXE by combining script + ZIP
$exePath = "$OutputPath\$packageName.exe"
$ps2exePath = "$env:TEMP\ps2exe.ps1"

# Check if ps2exe is available
$ps2exeInstalled = Get-Command -Name ps2exe -ErrorAction SilentlyContinue

if ($ps2exeInstalled) {
    Write-Host "  Using ps2exe to create EXE..." -ForegroundColor Cyan
    
    # Save script temporarily
    $tempScriptPath = "$OutputPath\installer.ps1"
    Set-Content -Path $tempScriptPath -Value $extractorScript -Encoding UTF8
    
    # Convert to EXE using ps2exe
    & ps2exe -inputFile $tempScriptPath -outputFile $exePath -noConsole -title "ItemManager Setup" -version $version
    
    if (Test-Path $exePath) {
        # Append ZIP data to EXE
        $exeBytes = [System.IO.File]::ReadAllBytes($exePath)
        $zipBytes = [System.IO.File]::ReadAllBytes($zipPath)
        $combinedBytes = $exeBytes + $zipBytes
        [System.IO.File]::WriteAllBytes($exePath, $combinedBytes)
        
        $exeSize = (Get-Item $exePath).Length / 1MB
        Write-Host "  ? Self-extracting EXE created: $([math]::Round($exeSize, 2)) MB" -ForegroundColor Green
        Write-Host "     Location: $exePath" -ForegroundColor Cyan
    }
    
    Remove-Item $tempScriptPath -Force -ErrorAction SilentlyContinue
} else {
    Write-Host "  ??  ps2exe not found" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  To create a true EXE installer, install ps2exe:" -ForegroundColor Cyan
    Write-Host "  Install-Module ps2exe -Scope CurrentUser" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  For now, creating PowerShell installer..." -ForegroundColor Yellow
    
    # Create a .ps1 installer instead
    $ps1Path = "$OutputPath\$packageName-Installer.ps1"
    
    # Combine script and ZIP
    Set-Content -Path $ps1Path -Value $extractorScript -Encoding UTF8 -NoNewline
    $zipBytesBase64 = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($zipPath))
    Add-Content -Path $ps1Path -Value $zipBytesBase64 -Encoding UTF8
    
    Write-Host "  ? PowerShell installer created: $packageName-Installer.ps1" -ForegroundColor Green
    Write-Host "     Users run: Right-click ? Run with PowerShell" -ForegroundColor Cyan
}

# Clean up temp ZIP
Remove-Item $zipPath -Force -ErrorAction SilentlyContinue

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Package Created Successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "?? Package Name: $packageName" -ForegroundColor Cyan
Write-Host "?? Version: $version" -ForegroundColor Yellow
Write-Host ""

if (Test-Path $exePath) {
    $exeSize = (Get-Item $exePath).Length / 1MB
    Write-Host "? Self-Extracting EXE: $([math]::Round($exeSize, 2)) MB" -ForegroundColor Green
    Write-Host "   $exePath" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "? True self-extracting installer ready!" -ForegroundColor Green
    Write-Host "   Users just double-click the EXE!" -ForegroundColor Cyan
} else {
    Write-Host "?? PowerShell Installer: $packageName-Installer.ps1" -ForegroundColor Yellow
    Write-Host "   Users right-click ? Run with PowerShell" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "?? Install ps2exe to create true EXE:" -ForegroundColor Cyan
    Write-Host "   Install-Module ps2exe -Scope CurrentUser" -ForegroundColor Gray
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

Write-Host "Opening output folder..." -ForegroundColor Cyan
Start-Process explorer.exe -ArgumentList "$OutputPath"

Write-Host ""
Write-Host "Done! ??" -ForegroundColor Green
'@

$exePath = "$OutputPath\ItemManager_Setup_v1.0.0.exe"
Set-Content -Path $exePath -Value $extractorScript -Encoding UTF8

Write-Host "  ? Self-extracting installer created!" -ForegroundColor Green
