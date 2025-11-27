# CreateAppInstaller.ps1
# Creates app-only installer using NSIS (no model)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Build App-Only Installer v1.1.0" -ForegroundColor Cyan
Write-Host "  NSIS - No Model Included" -ForegroundColor Cyan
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

# Copy .NET installer if available
$resourcesPath = "ItemManager\Resources\Prerequisites"
$resourceDotnet = Get-ChildItem -Path $resourcesPath -Filter "windowsdesktop-runtime-8.0*.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($resourceDotnet) {
    Copy-Item -Path $resourceDotnet.FullName -Destination "$tempPath\Files\Prerequisites\" -Force
    $dotnetSize = [math]::Round((Get-Item $resourceDotnet.FullName).Length / 1MB, 2)
    Write-Host "  ? .NET 8 installer included ($dotnetSize MB)" -ForegroundColor Green
}

# Copy icon
if (Test-Path "ItemManager\Resources\museum.ico") {
    Copy-Item -Path "ItemManager\Resources\museum.ico" -Destination "$tempPath\museum.ico" -Force
}

Write-Host "`nCreating NSIS installer script..." -ForegroundColor Yellow

# Create NSIS script
$nsisScript = @"
!include "MUI2.nsh"

Name "ItemManager"
OutFile "$outputPath\ItemManager_App_v1.1.0.exe"
InstallDir "`$LOCALAPPDATA\ItemManager"
RequestExecutionLevel user

!define MUI_ICON "$tempPath\museum.ico"
!define MUI_UNICON "$tempPath\museum.ico"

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
File /r "$tempPath\Files\ItemManager\*.*"
  
FindFirst `$0 `$1 "$tempPath\Files\Prerequisites\windowsdesktop-runtime-*.exe"
StrCmp `$0 "" SkipDotNet
  
DetailPrint "Installing .NET 8 Desktop Runtime..."
CopyFiles "$tempPath\Files\Prerequisites\`$1" "`$TEMP\dotnet8.exe"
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
WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayVersion" "1.1.0"

MessageBox MB_OK "ItemManager installed successfully!`$\r`$\n`$\r`$\nNote: Llama 11B Vision model not included.`$\r`$\nInstall model separately or copy to: C:\llama\LlamaModel\"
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
    
    $installer = "$outputPath\ItemManager_App_v1.1.0.exe"
    $size = [math]::Round((Get-Item $installer).Length / 1MB, 2)
    
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "  ? App Installer Created!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "`nFile: ItemManager_App_v1.1.0.exe" -ForegroundColor Cyan
    Write-Host "Size: $size MB" -ForegroundColor Cyan
    Write-Host "Location: $outputPath" -ForegroundColor Cyan
    Write-Host "`nContents:" -ForegroundColor Yellow
    Write-Host "  • ItemManager v1.1.0" -ForegroundColor Green
    Write-Host "  • .NET 8 Runtime" -ForegroundColor Green
    Write-Host "  • NO model (install separately)" -ForegroundColor Yellow
} else {
    Write-Host "`n? NSIS compilation failed!" -ForegroundColor Red
}

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
