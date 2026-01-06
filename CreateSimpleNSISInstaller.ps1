# Simple NSIS Installer Creator
# Uses basic .NET detection without complex string functions
#
# NOTE: This script has been COPIED to .\Installers\App\ for better organization
#       Please use: .\Installers\App\CreateSimpleNSISInstaller.ps1
#       See: INSTALLER_DOCUMENTATION.md for complete documentation
#
# This copy is kept in root for backwards compatibility
#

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

# Note: Llama Model NOT included due to NSIS 4GB file size limit
# Model files are ~5GB each which exceeds NSIS maximum
# Users must copy model separately to: C:\llama\LlamaModel\
Write-Host "  ? Llama Model NOT included in installer (NSIS 4GB limit)" -ForegroundColor Yellow
Write-Host "    Model must be copied separately to target machine" -ForegroundColor Gray
Write-Host "    See: docs\NSIS_4GB_LIMIT_MODEL_DEPLOYMENT.md" -ForegroundColor Gray

# Copy .NET installer from Resources or current directory
$dotnetInstaller = $null
$resourcesPath = "ItemManager\Resources\Prerequisites"

# Ensure Prerequisites directory exists
if (-not (Test-Path $resourcesPath)) {
    New-Item -Path $resourcesPath -ItemType Directory -Force | Out-Null
    Write-Host "Created Prerequisites directory" -ForegroundColor Gray
}

# Check in Resources first (preferred location)
$resourceDotnet = Get-ChildItem -Path $resourcesPath -Filter "windowsdesktop-runtime-8.0*.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($resourceDotnet) {
    $dotnetInstaller = $resourceDotnet
    Write-Host ".NET 8 installer found in Resources" -ForegroundColor Green
} else {
    # Not found - offer to download automatically
    Write-Host ".NET 8 installer not found in Resources" -ForegroundColor Yellow
    Write-Host "Downloading .NET 8 Desktop Runtime..." -ForegroundColor Cyan
    
    try {
        $url = "https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe"
        $dotnetPath = "$resourcesPath\windowsdesktop-runtime-8.0.11-win-x64.exe"
        
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $url -OutFile $dotnetPath -UseBasicParsing
        $ProgressPreference = 'Continue'
        
        if (Test-Path $dotnetPath) {
            $dotnetInstaller = Get-Item $dotnetPath
            $downloadSize = [math]::Round($dotnetInstaller.Length / 1MB, 2)
            Write-Host "? Downloaded .NET 8 installer ($downloadSize MB)" -ForegroundColor Green
        } else {
            Write-Host "? Download failed" -ForegroundColor Red
        }
    } catch {
        Write-Host "? Error downloading .NET 8: $_" -ForegroundColor Red
        Write-Host "  You can manually run: .\utilities\SetupDotNet8Resource.ps1" -ForegroundColor Gray
    }
}

if ($dotnetInstaller) {
    Copy-Item -Path $dotnetInstaller.FullName -Destination "$outputPath\Files\Prerequisites\" -Force
    $dotnetSize = [math]::Round((Get-Item $dotnetInstaller.FullName).Length / 1MB, 2)
    Write-Host "  ? .NET 8 installer included ($dotnetSize MB)" -ForegroundColor Green
} else {
    Write-Host "  ? .NET 8 installer not included" -ForegroundColor Yellow
    Write-Host "     Installer will work, but users must install .NET 8 manually" -ForegroundColor Gray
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
OutFile "ItemManager_Setup_v1.6.1.exe"
InstallDir "`$LOCALAPPDATA\ItemManager"
RequestExecutionLevel user

!define MUI_ICON "museum.ico"
!define MUI_WELCOMEPAGE_TITLE "Welcome to ItemManager Setup"
!define MUI_FINISHPAGE_RUN "`$INSTDIR\ItemManager.exe"
!define MUI_FINISHPAGE_SHOWREADME ""
!define MUI_FINISHPAGE_SHOWREADME_TEXT "Note: First OCR scan downloads AI model (8GB, 10-20 min)"
!define MUI_FINISHPAGE_SHOWREADME_NOTCHECKED

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

; Function to check if process is running
Function CheckAndCloseApp
  ; Check if ItemManager.exe is running
  nsExec::ExecToStack 'tasklist /FI "IMAGENAME eq ItemManager.exe" /NH'
  Pop `$0
  Pop `$1
  
  ; Check if process was found
  Push `$1
  Push "ItemManager.exe"
  Call StrContainsCheck
  Pop `$2
  
  StrCmp `$2 "" AppNotRunning
    ; App is running - ask user to close it
    MessageBox MB_OKCANCEL|MB_ICONEXCLAMATION \
      "ItemManager is currently running.$\r$\n$\r$\nPlease close ItemManager before continuing.$\r$\n$\r$\nClick OK after closing the application." \
      IDOK CheckAgain IDCANCEL AbortNow
    
    CheckAgain:
      Sleep 1000
      nsExec::ExecToStack 'tasklist /FI "IMAGENAME eq ItemManager.exe" /NH'
      Pop `$0
      Pop `$1
      Push `$1
      Push "ItemManager.exe"
      Call StrContainsCheck
      Pop `$2
      StrCmp `$2 "" AppNotRunning
        MessageBox MB_YESNO|MB_ICONQUESTION \
          "ItemManager is still running.$\r$\n$\r$\nWould you like the installer to close it for you?" \
          IDYES KillApp IDNO AbortNow
        
        KillApp:
          DetailPrint "Closing ItemManager..."
          nsExec::Exec 'taskkill /F /IM ItemManager.exe'
          Sleep 2000
          Goto AppNotRunning
    
    AbortNow:
      Abort "Installation cancelled."
  
  AppNotRunning:
FunctionEnd

; Simple string contains check
Function StrContainsCheck
  Exch `$1 ; needle
  Exch
  Exch `$0 ; haystack
  Push `$2
  Push `$3
  Push `$4
  
  StrCpy `$2 0
  StrLen `$3 `$1
  
  Loop:
    StrCpy `$4 `$0 `$3 `$2
    StrCmp `$4 "" NotFound
    StrCmp `$4 `$1 Found
    IntOp `$2 `$2 + 1
    Goto Loop
  
  Found:
    StrCpy `$0 `$1
    Goto Done
  
  NotFound:
    StrCpy `$0 ""
  
  Done:
    Pop `$4
    Pop `$3
    Pop `$2
    Pop `$1
    Exch `$0
FunctionEnd

Section "Install"
; Check if app is running and close it if needed
Call CheckAndCloseApp
  
SetOutPath "`$INSTDIR"
  
; Try to delete old files first (in case of reinstall)
DetailPrint "Preparing installation directory..."
Delete "`$INSTDIR\*.dll"
Delete "`$INSTDIR\*.exe"
  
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
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayVersion" "1.6.1"
  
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

if (Test-Path "$outputPath\ItemManager_Setup_v1.6.1.exe") {
$size = (Get-Item "$outputPath\ItemManager_Setup_v1.6.1.exe").Length / 1MB
Write-Host ""
Write-Host "SUCCESS! Installer created:" -ForegroundColor Green
Write-Host "  File: ItemManager_Setup_v1.6.1.exe" -ForegroundColor Cyan
Write-Host "  Size: $([math]::Round($size, 2)) MB" -ForegroundColor Yellow
Write-Host "  Location: $outputPath\ItemManager_Setup_v1.6.1.exe" -ForegroundColor Gray
Write-Host ""
Start-Process explorer.exe -ArgumentList "/select,`"$((Resolve-Path $outputPath).Path)\ItemManager_Setup_v1.6.1.exe`""
    Write-Host "Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
} else {
    Write-Host "ERROR: Installer not created" -ForegroundColor Red
    Write-Host "Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}
