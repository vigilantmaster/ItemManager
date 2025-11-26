# Simple NSIS Installer Creator
# Uses basic .NET detection without complex string functions

Write-Host "Building Simple NSIS Installer..." -ForegroundColor Cyan

# Build ItemManager first
dotnet build ItemManager\ItemManager.csproj -c Release

if ($LASTEXITCODE -ne 0) {
    Write-Host "Build failed!" -ForegroundColor Red
    exit 1
}

# Create output structure
$outputPath = ".\SimpleNSIS"
if (Test-Path $outputPath) {
    Remove-Item $outputPath -Recurse -Force
}

New-Item -Path "$outputPath\Files" -ItemType Directory -Force | Out-Null
New-Item -Path "$outputPath\Files\ItemManager" -ItemType Directory -Force | Out-Null
New-Item -Path "$outputPath\Files\Prerequisites" -ItemType Directory -Force | Out-Null

# Copy application files
Copy-Item -Path "ItemManager\bin\Release\net8.0-windows\*" -Destination "$outputPath\Files\ItemManager\" -Recurse -Force

# Copy .NET installer from Resources or current directory
$dotnetInstaller = $null

# Check in Resources first (preferred location)
$resourceDotnet = Get-ChildItem -Path "ItemManager\Resources\Prerequisites" -Filter "windowsdesktop-runtime-8.0*.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($resourceDotnet) {
    $dotnetInstaller = $resourceDotnet
    Write-Host ".NET 8 installer found in Resources" -ForegroundColor Green
} else {
    # Fallback: check current directory
    $dotnetInstaller = Get-ChildItem -Filter "windowsdesktop-runtime-8.0*.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($dotnetInstaller) {
        Write-Host ".NET 8 installer found in current directory" -ForegroundColor Yellow
    }
}

if ($dotnetInstaller) {
    Copy-Item -Path $dotnetInstaller.FullName -Destination "$outputPath\Files\Prerequisites\" -Force
    $dotnetSize = [math]::Round((Get-Item $dotnetInstaller.FullName).Length / 1MB, 2)
    Write-Host "  ? .NET 8 installer included ($dotnetSize MB)" -ForegroundColor Green
} else {
    Write-Host "  ??  .NET 8 installer not found" -ForegroundColor Yellow
    Write-Host "     Run: .\SetupDotNet8Resource.ps1 to download it" -ForegroundColor Gray
}

# Copy Tesseract data
$tessData = "C:\Users\vigil\Pictures\Item manager\tessdata\eng.traineddata"
if (Test-Path $tessData) {
    New-Item -Path "$outputPath\Files\ItemManager\tessdata" -ItemType Directory -Force | Out-Null
    Copy-Item -Path $tessData -Destination "$outputPath\Files\ItemManager\tessdata\" -Force
}

# Copy icon file to NSIS directory
if (Test-Path "ItemManager\Resources\museum.ico") {
    Copy-Item -Path "ItemManager\Resources\museum.ico" -Destination "$outputPath\museum.ico" -Force
}

# Create simple NSIS script
$nsisScript = @"
!include "MUI2.nsh"

Name "ItemManager"
OutFile "ItemManager_Setup_v1.0.0.exe"
InstallDir "`$LOCALAPPDATA\ItemManager"
RequestExecutionLevel user

!define MUI_ICON "museum.ico"
!define MUI_WELCOMEPAGE_TITLE "Welcome to ItemManager Setup"
!define MUI_FINISHPAGE_RUN "`$INSTDIR\ItemManager.exe"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

Section "Install"
  SetOutPath "`$INSTDIR"
  
  DetailPrint "Installing ItemManager..."
  File /r "Files\ItemManager\*.*"
  
  DetailPrint "Checking for .NET 8..."
  FindFirst `$0 `$1 "Files\Prerequisites\windowsdesktop-runtime-*.exe"
  StrCmp `$0 "" SkipDotNet
  
  DetailPrint "Installing .NET 8 Desktop Runtime..."
  DetailPrint "Please wait, this may take a few minutes..."
  CopyFiles "Files\Prerequisites\`$1" "`$TEMP\dotnet8.exe"
  ExecWait '"`$TEMP\dotnet8.exe" /quiet /norestart' `$2
  Delete "`$TEMP\dotnet8.exe"
  FindClose `$0
  
  IntCmp `$2 0 +3
  IntCmp `$2 3010 +2
  DetailPrint ".NET 8 installation returned code: `$2"
  DetailPrint ".NET 8 installation complete"
  
  SkipDotNet:
  
  DetailPrint "Creating shortcuts..."
  CreateShortcut "`$DESKTOP\ItemManager.lnk" "`$INSTDIR\ItemManager.exe"
  CreateDirectory "`$SMPROGRAMS\ItemManager"
  CreateShortcut "`$SMPROGRAMS\ItemManager\ItemManager.lnk" "`$INSTDIR\ItemManager.exe"
  CreateShortcut "`$SMPROGRAMS\ItemManager\Uninstall.lnk" "`$INSTDIR\Uninstall.exe"
  
  WriteUninstaller "`$INSTDIR\Uninstall.exe"
  
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayName" "ItemManager"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "UninstallString" "`$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayIcon" "`$INSTDIR\ItemManager.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayVersion" "1.0.0"
  
  DetailPrint "Installation complete!"
SectionEnd

Section "Uninstall"
  MessageBox MB_YESNO "Remove user data?" IDYES RemoveData IDNO SkipData
  RemoveData:
    RMDir /r "`$PROFILE\Pictures\Item manager"
  SkipData:
  
  RMDir /r "`$INSTDIR"
  Delete "`$DESKTOP\ItemManager.lnk"
  RMDir /r "`$SMPROGRAMS\ItemManager"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager"
SectionEnd
"@

Set-Content -Path "$outputPath\installer.nsi" -Value $nsisScript

# Build with NSIS
Write-Host "Compiling NSIS installer..." -ForegroundColor Cyan
Push-Location $outputPath
& "C:\Program Files (x86)\NSIS\makensis.exe" installer.nsi
Pop-Location

if (Test-Path "$outputPath\ItemManager_Setup_v1.0.0.exe") {
    $size = (Get-Item "$outputPath\ItemManager_Setup_v1.0.0.exe").Length / 1MB
    Write-Host ""
    Write-Host "SUCCESS! Installer created:" -ForegroundColor Green
    Write-Host "  File: ItemManager_Setup_v1.0.0.exe" -ForegroundColor Cyan
    Write-Host "  Size: $([math]::Round($size, 2)) MB" -ForegroundColor Yellow
    Write-Host "  Location: $outputPath\ItemManager_Setup_v1.0.0.exe" -ForegroundColor Gray
    Write-Host ""
    Start-Process explorer.exe -ArgumentList "/select,`"$((Resolve-Path $outputPath).Path)\ItemManager_Setup_v1.0.0.exe`""
    Write-Host "Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
} else {
    Write-Host "ERROR: Installer not created" -ForegroundColor Red
    Write-Host "Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}
