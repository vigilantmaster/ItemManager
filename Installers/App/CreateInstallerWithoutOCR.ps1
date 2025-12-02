# CreateInstallerWithoutOCR.ps1
# Creates app-only installer using NSIS (NO OCR functionality)
# This version excludes all OCR-related packages, models, and dependency checks

# Read version from Directory.Build.props
$buildPropsPath = ".\Directory.Build.props"
if (Test-Path $buildPropsPath) {
    [xml]$buildProps = Get-Content $buildPropsPath
    $appVersion = $buildProps.Project.PropertyGroup.AppVersion
    Write-Host "`nDetected version from Directory.Build.props: $appVersion" -ForegroundColor Green
} else {
    Write-Host "`nWarning: Directory.Build.props not found. Using default version." -ForegroundColor Yellow
    $appVersion = "1.0.0"
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Build App-Only Installer v$appVersion" -ForegroundColor Cyan
Write-Host "  NSIS - No OCR (Lightweight)" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$outputPath = ".\Installers\App"

# Build application
Write-Host "Building application..." -ForegroundColor Yellow
dotnet build ItemManager\ItemManager.csproj -c Release

if ($LASTEXITCODE -ne 0) {
    Write-Host "? Build failed!" -ForegroundColor Red
    pause
    exit 1
}

Write-Host "? Build successful`n" -ForegroundColor Green

# Create temporary files structure
$tempPath = "$outputPath\Temp"
if (Test-Path $tempPath) {
    Remove-Item $tempPath -Recurse -Force
}

New-Item -Path "$tempPath\Files\ItemManager" -ItemType Directory -Force | Out-Null
New-Item -Path "$tempPath\Files\Prerequisites" -ItemType Directory -Force | Out-Null

# Copy application files
Write-Host "Copying application files..." -ForegroundColor Yellow
Copy-Item -Path "ItemManager\bin\Release\net8.0-windows\*" -Destination "$tempPath\Files\ItemManager\" -Recurse -Force

# Explicitly EXCLUDE OCR-related files
Write-Host "`nExcluding OCR components..." -ForegroundColor Yellow

$excludePaths = @(
    "$tempPath\Files\ItemManager\Resources\EasyOCR",
    "$tempPath\Files\ItemManager\Resources\PythonPackages",
    "$tempPath\Files\ItemManager\CheckAndInstallOcrDependencies.ps1",
    "$tempPath\Files\ItemManager\InstallOfflineOcrPackages.ps1"
)

foreach ($path in $excludePaths) {
    if (Test-Path $path) {
        Remove-Item $path -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "  ? Removed: $(Split-Path $path -Leaf)" -ForegroundColor Gray
    }
}

Write-Host "  ? OCR components excluded" -ForegroundColor Green
Write-Host "  ??  This installer will NOT include OCR functionality" -ForegroundColor Cyan

# Copy .NET installer if available
$resourcesPath = "ItemManager\Resources\Prerequisites"
$resourceDotnet = Get-ChildItem -Path $resourcesPath -Filter "windowsdesktop-runtime-8.0*.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($resourceDotnet) {
    Copy-Item -Path $resourceDotnet.FullName -Destination "$tempPath\Files\Prerequisites\" -Force
    $dotnetSize = [math]::Round((Get-Item $resourceDotnet.FullName).Length / 1MB, 2)
    Write-Host "`n  ? .NET 8 installer included ($dotnetSize MB)" -ForegroundColor Green
}

# Copy icon
$hasIcon = $false
if (Test-Path "ItemManager\Resources\museum.ico") {
    $iconPath = Join-Path (Get-Location) "$tempPath\museum.ico"
    Copy-Item -Path "ItemManager\Resources\museum.ico" -Destination $iconPath -Force
    $hasIcon = $true
}

Write-Host "`nCreating NSIS installer script..." -ForegroundColor Yellow

# Create NSIS script with optional icon
$iconDefines = ""
if ($hasIcon) {
    # Use absolute path for NSIS
    $iconDefines = @"
!define MUI_ICON "$iconPath"
!define MUI_UNICON "$iconPath"
"@
}

# Get absolute paths for NSIS
$filesPath = Join-Path (Get-Location) "$tempPath\Files\ItemManager"
$prereqPath = Join-Path (Get-Location) "$tempPath\Files\Prerequisites"
$outPath = Join-Path (Get-Location) $outputPath

$nsisScript = @"
!include "MUI2.nsh"

Name "ItemManager"
OutFile "$outPath\ItemManager_NoOCR_v$appVersion.exe"
InstallDir "`$LOCALAPPDATA\ItemManager"
RequestExecutionLevel user

$iconDefines

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

Section "Install"
SetOutPath "`$INSTDIR"
DetailPrint "Installing ItemManager application..."
File /r "$filesPath\*.*"
  
FindFirst `$0 `$1 "$prereqPath\windowsdesktop-runtime-*.exe"
StrCmp `$0 "" SkipDotNet
  
DetailPrint "Installing .NET 8 Desktop Runtime..."
CopyFiles "$prereqPath\`$1" "`$TEMP\dotnet8.exe"
ExecWait '"`$TEMP\dotnet8.exe" /quiet /norestart' `$2
Delete "`$TEMP\dotnet8.exe"
FindClose `$0
  
SkipDotNet:
  
CreateShortcut "`$DESKTOP\ItemManager.lnk" "`$INSTDIR\ItemManager.exe"
CreateDirectory "`$SMPROGRAMS\ItemManager"
CreateShortcut "`$SMPROGRAMS\ItemManager\ItemManager.lnk" "`$INSTDIR\ItemManager.exe"
CreateShortcut "`$SMPROGRAMS\ItemManager\Uninstall.lnk" "`$INSTDIR\Uninstall.exe"
  
WriteUninstaller "`$INSTDIR\Uninstall.exe"
  
WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayName" "ItemManager (No OCR)"
WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "UninstallString" "`$INSTDIR\Uninstall.exe"
WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayIcon" "`$INSTDIR\ItemManager.exe"
WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayVersion" "$appVersion"

; Installation complete - simple message WITHOUT OCR references
MessageBox MB_OK "ItemManager installed successfully!`$\r`$\n`$\r`$\n?? Start Menu: ItemManager`$\r`$\n?? Desktop: ItemManager shortcut`$\r`$\n`$\r`$\nThe app is ready to use!`$\r`$\n`$\r`$\nNote: This version does NOT include OCR text recognition features."

EndInstall:
SectionEnd

Section "Uninstall"
RMDir /r "`$INSTDIR"
Delete "`$DESKTOP\ItemManager.lnk"
RMDir /r "`$SMPROGRAMS\ItemManager"
DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager"
SectionEnd
"@

$nsisScript | Out-File -FilePath "$tempPath\installer.nsi" -Encoding UTF8

# Compile with NSIS
Write-Host "Compiling NSIS installer...`n" -ForegroundColor Yellow
$nsis = "C:\Program Files (x86)\NSIS\makensis.exe"
if (-not (Test-Path $nsis)) {
    Write-Host "? NSIS not found!" -ForegroundColor Red
    Write-Host "Install from: https://nsis.sourceforge.io/" -ForegroundColor Yellow
    pause
    exit 1
}

& $nsis "$tempPath\installer.nsi"

if ($LASTEXITCODE -eq 0) {
# Cleanup
Remove-Item $tempPath -Recurse -Force
    
$installer = "$outPath\ItemManager_NoOCR_v$appVersion.exe"
$size = [math]::Round((Get-Item $installer).Length / 1MB, 2)
    
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "  ? No-OCR Installer Created!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "`nFile: ItemManager_NoOCR_v$appVersion.exe" -ForegroundColor Cyan
    Write-Host "Size: $size MB" -ForegroundColor Cyan
    Write-Host "Location: $outputPath" -ForegroundColor Cyan
    Write-Host "`nContents:" -ForegroundColor Yellow
    Write-Host "  ? ItemManager v$appVersion (Core functionality only)" -ForegroundColor Green
    Write-Host "  ? .NET 8 Runtime" -ForegroundColor Green
    Write-Host "  ? No OCR functionality" -ForegroundColor Gray
    Write-Host "  ? No Python packages" -ForegroundColor Gray
    Write-Host "  ? No EasyOCR models" -ForegroundColor Gray
    Write-Host "  ? No OCR dependency checks" -ForegroundColor Gray
    Write-Host "`nBenefits:" -ForegroundColor Yellow
    Write-Host "  • Smaller installer size" -ForegroundColor Cyan
    Write-Host "  • Faster installation" -ForegroundColor Cyan
    Write-Host "  • No OCR setup required" -ForegroundColor Cyan
    Write-Host "  • Perfect for users who don't need text scanning" -ForegroundColor Cyan
    Write-Host ""
} else {
    Write-Host "`n? NSIS compilation failed!" -ForegroundColor Red
}

pause
