# CreateAppInstaller.ps1
# Creates app-only installer using NSIS (no model)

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
Write-Host "  NSIS - YOLO OCR Only (Offline)" -ForegroundColor Cyan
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

# Copy OCR dependency check script
if (Test-Path "utilities\CheckAndInstallOcrDependencies.ps1") {
    Copy-Item -Path "utilities\CheckAndInstallOcrDependencies.ps1" -Destination "$tempPath\Files\ItemManager\" -Force
    Write-Host "  ? OCR dependency checker included" -ForegroundColor Green
}

# Check for EasyOCR models
$easyOcrModelPath = "ItemManager\Resources\EasyOCR"
$includeEasyOcrModels = $false

if (Test-Path "$easyOcrModelPath\model") {
    $modelFiles = Get-ChildItem "$easyOcrModelPath\model" -File -Recurse -ErrorAction SilentlyContinue
    if ($modelFiles) {
        $modelSize = [math]::Round(($modelFiles | Measure-Object -Property Length -Sum).Sum / 1MB, 2)
        
        Write-Host "`nEasyOCR models found in Resources:" -ForegroundColor Cyan
        Write-Host "  Files: $($modelFiles.Count)" -ForegroundColor Green
        Write-Host "  Size: $modelSize MB" -ForegroundColor Green
        Write-Host "  ? Models will be included (no download needed on target machine)" -ForegroundColor Green
        
        $includeEasyOcrModels = $true
    }
} else {
    Write-Host "`n? EasyOCR models not found in Resources folder" -ForegroundColor Yellow
    Write-Host "  Users will need to download models (~100 MB) on first OCR scan." -ForegroundColor Gray
    Write-Host "`n  To include models in installer:" -ForegroundColor Cyan
    Write-Host "    1. Run: .\utilities\DownloadEasyOcrModels.ps1" -ForegroundColor White
    Write-Host "    2. Rebuild installer with: .\Installers\App\CreateAppInstaller.ps1" -ForegroundColor White
    Write-Host ""
}

# Copy EasyOCR models if available
if ($includeEasyOcrModels) {
    Write-Host "  Copying EasyOCR models to installer..." -ForegroundColor Yellow
    New-Item -Path "$tempPath\Files\ItemManager\Resources\EasyOCR" -ItemType Directory -Force | Out-Null
    Copy-Item -Path "$easyOcrModelPath\*" -Destination "$tempPath\Files\ItemManager\Resources\EasyOCR\" -Recurse -Force
    Write-Host "  ? EasyOCR models included in installer" -ForegroundColor Green
}

# Check for offline Python packages
$pythonPackagesPath = "ItemManager\Resources\PythonPackages"
$includePythonPackages = $false

if (Test-Path $pythonPackagesPath) {
    $packageFiles = Get-ChildItem $pythonPackagesPath -File -Recurse -ErrorAction SilentlyContinue
    if ($packageFiles) {
        $packageSize = [math]::Round(($packageFiles | Measure-Object -Property Length -Sum).Sum / 1MB, 2)
        
        Write-Host "`nOffline Python packages found in Resources:" -ForegroundColor Cyan
        Write-Host "  Files: $($packageFiles.Count)" -ForegroundColor Green
        Write-Host "  Size: $packageSize MB" -ForegroundColor Green
        Write-Host "  ? Python packages will be included (no internet needed on target machine)" -ForegroundColor Green
        
        $includePythonPackages = $true
    }
} else {
    Write-Host "`n? Offline Python packages not found" -ForegroundColor Yellow
    Write-Host "  Users will need internet connection to install OCR packages." -ForegroundColor Gray
    Write-Host "`n  To enable fully offline installation:" -ForegroundColor Cyan
    Write-Host "    1. Run: .\utilities\DownloadOfflineOcrPackages.ps1" -ForegroundColor White
    Write-Host "    2. Rebuild installer with: .\Installers\App\CreateAppInstaller.ps1" -ForegroundColor White
    Write-Host ""
}

# Copy offline Python packages if available
if ($includePythonPackages) {
    Write-Host "  Copying offline Python packages to installer..." -ForegroundColor Yellow
    New-Item -Path "$tempPath\Files\ItemManager\Resources\PythonPackages" -ItemType Directory -Force | Out-Null
    Copy-Item -Path "$pythonPackagesPath\*" -Destination "$tempPath\Files\ItemManager\Resources\PythonPackages\" -Recurse -Force
    Write-Host "  ? Offline Python packages included in installer" -ForegroundColor Green
    
    # Also copy the offline installer script
    $offlineInstallScript = "ItemManager\Resources\InstallOfflineOcrPackages.ps1"
    if (Test-Path $offlineInstallScript) {
        Copy-Item -Path $offlineInstallScript -Destination "$tempPath\Files\ItemManager\" -Force
        Write-Host "  ? Offline installation script included" -ForegroundColor Green
    }
}

# Copy .NET installer if available
$resourcesPath = "ItemManager\Resources\Prerequisites"
$resourceDotnet = Get-ChildItem -Path $resourcesPath -Filter "windowsdesktop-runtime-8.0*.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($resourceDotnet) {
    Copy-Item -Path $resourceDotnet.FullName -Destination "$tempPath\Files\Prerequisites\" -Force
    $dotnetSize = [math]::Round((Get-Item $resourceDotnet.FullName).Length / 1MB, 2)
    Write-Host "  ? .NET 8 installer included ($dotnetSize MB)" -ForegroundColor Green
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
OutFile "$outPath\ItemManager_App_v$appVersion.exe"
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
  
WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayName" "ItemManager"
WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "UninstallString" "`$INSTDIR\Uninstall.exe"
WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayIcon" "`$INSTDIR\ItemManager.exe"
WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayVersion" "$appVersion"

; Installation complete - show simple message
MessageBox MB_OK "ItemManager installed successfully!`$\r`$\n`$\r`$\n?? Start Menu: ItemManager`$\r`$\n?? Desktop: ItemManager shortcut`$\r`$\n`$\r`$\n?? OCR Text Recognition:`$\r`$\nGo to Tools tab in the app to set up OCR if you want to scan product labels.`$\r`$\n`$\r`$\nThe app is ready to use!"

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
    
$installer = "$outputPath\ItemManager_App_v$appVersion.exe"
$size = [math]::Round((Get-Item $installer).Length / 1MB, 2)
    
Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  ? App Installer Created!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "`nFile: ItemManager_App_v$appVersion.exe" -ForegroundColor Cyan
Write-Host "Size: $size MB" -ForegroundColor Cyan
Write-Host "Location: $outputPath" -ForegroundColor Cyan
Write-Host "`nContents:" -ForegroundColor Yellow
Write-Host "  • ItemManager v$appVersion (YOLO-Only Offline OCR)" -ForegroundColor Green
    Write-Host "  • .NET 8 Runtime" -ForegroundColor Green
    Write-Host "  • OCR dependency checker (interactive)" -ForegroundColor Green
    if ($includeEasyOcrModels) {
        Write-Host "  • EasyOCR models (~100 MB) - No download needed!" -ForegroundColor Green
    } else {
        Write-Host "  • EasyOCR models will download on first use (~100 MB)" -ForegroundColor Yellow
    }
} else {
    Write-Host "`n? NSIS compilation failed!" -ForegroundColor Red
}

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
