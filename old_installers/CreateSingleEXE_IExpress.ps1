# ========================================
#  ItemManager TRUE Single-File EXE Installer
#  (Using Windows Built-in IExpress - No Extra Tools!)
# ========================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager Single EXE Creator" -ForegroundColor Cyan
Write-Host "  (Using Windows IExpress)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Configuration
$version = "1.0.0"
$OutputPath = ".\PortableInstaller"
$packagePath = "$OutputPath\ItemManager_Setup_v$version"

# Check if package exists
if (-not (Test-Path $packagePath)) {
    Write-Host "? Package folder not found!" -ForegroundColor Red
    Write-Host "   Expected: $packagePath" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Please run CreateSimpleInstaller.ps1 first to create the package." -ForegroundColor Yellow
    exit 1
}

Write-Host "?? Package found: $packagePath" -ForegroundColor Green
Write-Host "?? Version: $version" -ForegroundColor Yellow
Write-Host ""

# Create IExpress SED (Self Extraction Directive) file
Write-Host "Creating IExpress configuration..." -ForegroundColor Cyan

$exePath = "$OutputPath\ItemManager_Setup_v$version.exe"

# Get all files in package recursively
$allFiles = Get-ChildItem -Path $packagePath -Recurse -File
$fileCount = $allFiles.Count

Write-Host "  Files to package: $fileCount" -ForegroundColor Gray

# Create SED content
$sedContent = @"
[Version]
Class=IEXPRESS
SEDVersion=3
[Options]
PackagePurpose=InstallApp
ShowInstallProgramWindow=0
HideExtractAnimation=0
UseLongFileName=1
InsideCompressed=0
CAB_FixedSize=0
CAB_ResvCodeSigning=0
RebootMode=N
InstallPrompt=%InstallPrompt%
DisplayLicense=%DisplayLicense%
FinishMessage=%FinishMessage%
TargetName=%TargetName%
FriendlyName=%FriendlyName%
AppLaunched=%AppLaunched%
PostInstallCmd=%PostInstallCmd%
AdminQuietInstCmd=%AdminQuietInstCmd%
UserQuietInstCmd=%UserQuietInstCmd%
SourceFiles=SourceFiles
[Strings]
InstallPrompt=Install ItemManager v$version? This will automatically check for .NET 8, install the application, and create a desktop shortcut.
DisplayLicense=
FinishMessage=
TargetName=$exePath
FriendlyName=ItemManager v$version Setup
AppLaunched=cmd /c "cd /d "%TEMP%" && powershell.exe -ExecutionPolicy Bypass -WindowStyle Normal -Command "& {`$tempPath='%TEMP%\ItemManager_Setup_'+`$PID; New-Item -Path `$tempPath -ItemType Directory -Force | Out-Null; Expand-Archive -Path '%TEMP%\package.zip' -DestinationPath `$tempPath -Force; & powershell.exe -ExecutionPolicy Bypass -File `$tempPath\AutoInstall.ps1 }"" 
PostInstallCmd=<None>
AdminQuietInstCmd=
UserQuietInstCmd=
"@

# Add file list
$fileIndex = 0
$sedContent += "`n[SourceFiles]`n"
$sedContent += "SourceFiles0=$packagePath`n"

$sedContent += "`n[SourceFiles0]`n"
foreach ($file in $allFiles) {
    $relativePath = $file.FullName.Substring($packagePath.Length + 1)
    $sedContent += "FILE$fileIndex=`"$relativePath`"`n"
    $fileIndex++
}

$sedPath = "$OutputPath\iexpress_config.sed"
Set-Content -Path $sedPath -Value $sedContent -Encoding ASCII

Write-Host "  ? Configuration created" -ForegroundColor Green

# Run IExpress
Write-Host ""
Write-Host "Creating single-file EXE with IExpress..." -ForegroundColor Cyan
Write-Host "  This may take a few minutes..." -ForegroundColor Gray

$iexpressPath = "$env:SystemRoot\System32\iexpress.exe"

if (-not (Test-Path $iexpressPath)) {
    Write-Host "  ? IExpress not found!" -ForegroundColor Red
    Write-Host "     Expected at: $iexpressPath" -ForegroundColor Gray
    exit 1
}

# Run IExpress silently
$process = Start-Process -FilePath $iexpressPath -ArgumentList "/N `"$sedPath`"" -Wait -PassThru -WindowStyle Hidden

if ($process.ExitCode -eq 0 -and (Test-Path $exePath)) {
    $exeSize = (Get-Item $exePath).Length / 1MB
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  ? Single-File EXE Created!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "?? File: ItemManager_Setup_v$version.exe" -ForegroundColor Cyan
    Write-Host "?? Size: $([math]::Round($exeSize, 2)) MB" -ForegroundColor Yellow
    Write-Host "?? Location: $OutputPath" -ForegroundColor Gray
    Write-Host ""
    Write-Host "? TRUE single-file installer!" -ForegroundColor Green
    Write-Host "   • Just ONE EXE file" -ForegroundColor Gray
    Write-Host "   • No dependencies" -ForegroundColor Gray
    Write-Host "   • No ZIP files needed" -ForegroundColor Gray
    Write-Host "   • No batch files needed" -ForegroundColor Gray
    Write-Host ""
    Write-Host "?? Distribution:" -ForegroundColor White
    Write-Host "   Share this ONE file:" -ForegroundColor Cyan
    Write-Host "     ItemManager_Setup_v$version.exe" -ForegroundColor Green
    Write-Host ""
    Write-Host "?? User experience:" -ForegroundColor White
    Write-Host "   1. Download the EXE" -ForegroundColor Gray
    Write-Host "   2. Double-click it" -ForegroundColor Gray
    Write-Host "   3. Click 'Yes' to install" -ForegroundColor Gray
    Write-Host "   4. Done! ?" -ForegroundColor Green
    Write-Host ""
    
    # Cleanup
    Remove-Item $sedPath -Force -ErrorAction SilentlyContinue
    
    Write-Host "Opening output folder..." -ForegroundColor Cyan
    Start-Process explorer.exe -ArgumentList "/select,`"$exePath`""
    
    Write-Host ""
    Write-Host "Done! ??" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "? IExpress failed to create EXE" -ForegroundColor Red
    Write-Host ""
    Write-Host "Debug info:" -ForegroundColor Yellow
    Write-Host "  Exit code: $($process.ExitCode)" -ForegroundColor Gray
    Write-Host "  SED file: $sedPath" -ForegroundColor Gray
    Write-Host "  Expected EXE: $exePath" -ForegroundColor Gray
    Write-Host ""
    
    if (Test-Path $sedPath) {
        Write-Host "SED file contents:" -ForegroundColor Yellow
        Get-Content $sedPath | Select-Object -First 20 | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray }
    }
}
