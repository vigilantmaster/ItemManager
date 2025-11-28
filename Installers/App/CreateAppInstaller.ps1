# CreateAppInstaller.ps1
# Creates app-only installer using NSIS (no model)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Build App-Only Installer v1.3.1" -ForegroundColor Cyan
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
OutFile "$outPath\ItemManager_App_v1.3.1.exe"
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
WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayVersion" "1.3.1"

; Check if OCR is already installed
nsExec::ExecToStack 'python -c "import easyocr; import PIL; import pytesseract; print(\"installed\")"'
Pop `$0 ; exit code
Pop `$1 ; output

StrCmp `$1 "installed" OcrAlreadyInstalled AskOcrSetup

AskOcrSetup:
; Ask user if they want to set up OCR dependencies
MessageBox MB_YESNO "ItemManager installed successfully!`$\r`$\n`$\r`$\nDo you want to set up OCR dependencies (YOLO/EasyOCR) now?`$\r`$\n`$\r`$\nNote: This requires internet connection and takes ~5-10 minutes.`$\r`$\n(You can do this later by running CheckAndInstallOcrDependencies.ps1)" IDYES SetupOCR IDNO SkipOCR

SetupOCR:
DetailPrint "Launching OCR setup..."
ExecShell "open" "powershell.exe" '-ExecutionPolicy Bypass -File "`$INSTDIR\CheckAndInstallOcrDependencies.ps1"' SW_SHOWNORMAL
Goto EndInstall

SkipOCR:
MessageBox MB_OK "OCR setup skipped.`$\r`$\n`$\r`$\nTo enable OCR features later, run:`$\r`$\n`$INSTDIR\CheckAndInstallOcrDependencies.ps1`$\r`$\n`$\r`$\nNote: OCR will not work until Python packages are installed."
Goto EndInstall

OcrAlreadyInstalled:
DetailPrint "OCR dependencies already installed - skipping setup"
MessageBox MB_OK "ItemManager installed successfully!`$\r`$\n`$\r`$\nOCR dependencies are already installed.`$\r`$\nThe application is ready to use."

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
    
    $installer = "$outputPath\ItemManager_App_v1.3.1.exe"
    $size = [math]::Round((Get-Item $installer).Length / 1MB, 2)
    
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "  ? App Installer Created!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "`nFile: ItemManager_App_v1.3.1.exe" -ForegroundColor Cyan
    Write-Host "Size: $size MB" -ForegroundColor Cyan
    Write-Host "Location: $outputPath" -ForegroundColor Cyan
    Write-Host "`nContents:" -ForegroundColor Yellow
    Write-Host "  • ItemManager v1.3.1 (YOLO-Only Offline OCR)" -ForegroundColor Green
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
