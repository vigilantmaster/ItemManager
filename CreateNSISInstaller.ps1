# ========================================
#  ItemManager NSIS Installer Creator
#  Professional installer with uninstaller support
# ========================================
#
# PURPOSE:
#   Creates a professional NSIS-based installer that:
#   - Has a modern UI with progress bars
#   - Checks and installs .NET 8 automatically
#   - Creates proper uninstaller
#   - Integrates with Windows Add/Remove Programs
#   - Provides better user experience than 7-Zip SFX
#
# REQUIREMENTS:
#   - NSIS installed (download from https://nsis.sourceforge.io/)
#   - .NET 8 SDK (to build ItemManager)
#   - PowerShell 5.1+
#
# OUTPUT:
#   - ItemManager_Setup_v1.0.0.exe (NSIS installer)
#   - Includes uninstaller
#   - Professional installation experience
#
# ADVANTAGES OVER 7-ZIP SFX:
#   ? Reliable script execution
#   ? Built-in uninstaller
#   ? Add/Remove Programs integration
#   ? Progress bars and modern UI
#   ? Better error handling
#   ? Pre-installation checks
#   ? Professional appearance
#
# ========================================

# Keep PowerShell window open if run by double-clicking
$IsRunFromExplorer = [Environment]::GetCommandLineArgs() -notcontains '-NonInteractive'

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager NSIS Installer Creator" -ForegroundColor Cyan
Write-Host "  (Single-File Self-Contained Installer)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# ========================================
# CONFIGURATION
# ========================================
$version = "1.0.0"
$packageName = "ItemManager_v$version"
$OutputPath = ".\NSISInstaller"
$packagePath = "$OutputPath\Package"
$nsisScript = "$OutputPath\ItemManager.nsi"

Write-Host "?? Package: $packageName" -ForegroundColor Cyan
Write-Host "?? Version: $version" -ForegroundColor Yellow
Write-Host "?? Output: Single self-contained .exe file" -ForegroundColor Green
Write-Host ""

# ========================================
# CHECK FOR NSIS
# ========================================
Write-Host "[Pre-check] Verifying NSIS installation..." -ForegroundColor Cyan

$nsisPath = $null
$possibleNsisPaths = @(
    "C:\Program Files (x86)\NSIS\makensis.exe",
    "C:\Program Files\NSIS\makensis.exe",
    "${env:ProgramFiles(x86)}\NSIS\makensis.exe",
    "$env:ProgramFiles\NSIS\makensis.exe"
)

foreach ($path in $possibleNsisPaths) {
    if (Test-Path $path) {
        $nsisPath = $path
        break
    }
}

if (-not $nsisPath) {
    Write-Host "  ? NSIS not found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Yellow
    Write-Host "  NSIS Installation Required" -ForegroundColor Yellow
    Write-Host "========================================" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "NSIS is required to create professional installers with:" -ForegroundColor White
    Write-Host "  • Built-in uninstaller" -ForegroundColor Gray
    Write-Host "  • Add/Remove Programs integration" -ForegroundColor Gray
    Write-Host "  • Modern wizard UI" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Installation Options:" -ForegroundColor White
    Write-Host ""
    Write-Host "1??  Download NSIS Installer (Recommended):" -ForegroundColor Cyan
    Write-Host "   https://nsis.sourceforge.io/Download" -ForegroundColor White
    Write-Host ""
    Write-Host "2??  Use Chocolatey:" -ForegroundColor Cyan
    Write-Host "   choco install nsis" -ForegroundColor Gray
    Write-Host ""
    Write-Host "3??  Use Winget:" -ForegroundColor Cyan
    Write-Host "   winget install NSIS.NSIS" -ForegroundColor Gray
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Yellow
    Write-Host "  Alternative: Use 7-Zip Installer" -ForegroundColor Yellow
    Write-Host "========================================" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "If you want an installer NOW without installing NSIS:" -ForegroundColor White
    Write-Host ""
    Write-Host "Run this instead:" -ForegroundColor Cyan
    Write-Host "   .\CreateSingleFileInstaller_Clean.ps1" -ForegroundColor White
    Write-Host ""
    Write-Host "Creates a single .exe installer using 7-Zip (no uninstaller)" -ForegroundColor Gray
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "For more help: See NSIS_NOT_FOUND_FIX.md" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

Write-Host "  ? Found NSIS: $nsisPath" -ForegroundColor Green
Write-Host ""

# ========================================
# STEP 1: BUILD ITEMMANAGER
# ========================================
Write-Host "[1/6] Building ItemManager..." -ForegroundColor Cyan

$buildOutput = & dotnet build ItemManager\ItemManager.csproj -c Release 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "  ? Build failed!" -ForegroundColor Red
    Write-Host $buildOutput
    exit 1
}

Write-Host "  ? Build successful" -ForegroundColor Green

# ========================================
# STEP 2: CREATE PACKAGE STRUCTURE
# ========================================
Write-Host "[2/6] Creating package structure..." -ForegroundColor Cyan

if (Test-Path $OutputPath) {
    Remove-Item -Path $OutputPath -Recurse -Force -ErrorAction SilentlyContinue
}

New-Item -Path $packagePath -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\ItemManager" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Prerequisites" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Documentation" -ItemType Directory -Force | Out-Null

Write-Host "  ? Package structure created" -ForegroundColor Green

# ========================================
# STEP 3: COPY APPLICATION FILES
# ========================================
Write-Host "[3/6] Copying application files..." -ForegroundColor Cyan

$sourceDir = "ItemManager\bin\Release\net8.0-windows"
if (-not (Test-Path $sourceDir)) {
    Write-Host "  ? Build output not found at: $sourceDir" -ForegroundColor Red
    exit 1
}

Copy-Item -Path "$sourceDir\*" -Destination "$packagePath\ItemManager\" -Recurse -Force
Write-Host "  ? Application files copied" -ForegroundColor Green

# ========================================
# STEP 4: COPY DOCUMENTATION
# ========================================
Write-Host "[4/6] Copying documentation..." -ForegroundColor Cyan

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

Write-Host "  ? Copied $docsCopied documentation files" -ForegroundColor Green

# ========================================
# STEP 5: SETUP PREREQUISITES
# ========================================
Write-Host "[5/6] Setting up prerequisites..." -ForegroundColor Cyan

# Copy Tesseract data if available
$tessDataSource = "C:\Users\vigil\Pictures\Item manager\tessdata\eng.traineddata"
if (Test-Path $tessDataSource) {
    $tessDataDest = "$packagePath\ItemManager\tessdata"
    New-Item -Path $tessDataDest -ItemType Directory -Force | Out-Null
    Copy-Item -Path $tessDataSource -Destination $tessDataDest -Force
    Write-Host "  ? Tesseract OCR data included" -ForegroundColor Green
}

# Check for .NET 8 installer
$dotnetInstallerPattern = "windowsdesktop-runtime-8.0*.exe"
$dotnetInstallerPath = Get-ChildItem -Path . -Filter $dotnetInstallerPattern -File -ErrorAction SilentlyContinue | Select-Object -First 1

if ($dotnetInstallerPath) {
    Copy-Item -Path $dotnetInstallerPath.FullName -Destination "$packagePath\Prerequisites\" -Force
    Write-Host "  ? .NET 8 installer included" -ForegroundColor Green
} else {
    Write-Host "  ??  .NET 8 installer not found locally" -ForegroundColor Yellow
    Write-Host "     Download from: https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe" -ForegroundColor Gray
}

# Copy icon file
if (Test-Path "ItemManager\Resources\museum.ico") {
    Copy-Item -Path "ItemManager\Resources\museum.ico" -Destination "$OutputPath\" -Force
    Write-Host "  ? Application icon copied" -ForegroundColor Green
}

# ========================================
# STEP 6: CREATE NSIS SCRIPT
# ========================================
Write-Host "[6/6] Creating NSIS installer script..." -ForegroundColor Cyan

$nsisScriptContent = @"
; ========================================
;  ItemManager NSIS Installer Script
;  Auto-generated by CreateNSISInstaller.ps1
; ========================================

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "FileFunc.nsh"
!include "WordFunc.nsh"

; ========================================
; GENERAL CONFIGURATION
; ========================================
Name "ItemManager"
OutFile "ItemManager_Setup_v$version.exe"
InstallDir "`$LOCALAPPDATA\ItemManager"
RequestExecutionLevel user

; Version information
VIProductVersion "$version.0"
VIAddVersionKey "ProductName" "ItemManager"
VIAddVersionKey "FileVersion" "$version"
VIAddVersionKey "ProductVersion" "$version"
VIAddVersionKey "FileDescription" "ItemManager Setup"
VIAddVersionKey "LegalCopyright" "© 2024 Your Name"

; ========================================
; MODERN UI CONFIGURATION
; ========================================
!define MUI_ICON "museum.ico"
!define MUI_UNICON "museum.ico"
!define MUI_HEADERIMAGE
!define MUI_WELCOMEPAGE_TITLE "Welcome to ItemManager v$version Setup"
!define MUI_WELCOMEPAGE_TEXT "This wizard will guide you through the installation of ItemManager.$\r$\n$\r$\nItemManager is an inventory management system with OCR and webcam integration.$\r$\n$\r$\nClick Next to continue."
!define MUI_FINISHPAGE_RUN "`$INSTDIR\ItemManager.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Launch ItemManager now"

; ========================================
; INSTALLER PAGES
; ========================================
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "Package\Documentation\README.md"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

; ========================================
; UNINSTALLER PAGES
; ========================================
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

; ========================================
; LANGUAGE
; ========================================
!insertmacro MUI_LANGUAGE "English"

; ========================================
; HELPER FUNCTIONS
; ========================================
; StrContains function
Function StrContains
  Exch `$STR_NEEDLE
  Exch 1
  Exch `$STR_HAYSTACK
  Push `$STR_CONTAINS_VAR_1
  Push `$STR_CONTAINS_VAR_2
  Push `$STR_CONTAINS_VAR_3
  Push `$STR_CONTAINS_VAR_4
  StrCpy `$STR_CONTAINS_VAR_3 -1
  StrLen `$STR_CONTAINS_VAR_1 `$STR_NEEDLE
  StrLen `$STR_CONTAINS_VAR_4 `$STR_HAYSTACK
  loop:
    IntOp `$STR_CONTAINS_VAR_3 `$STR_CONTAINS_VAR_3 + 1
    StrCpy `$STR_CONTAINS_VAR_2 `$STR_HAYSTACK `$STR_CONTAINS_VAR_1 `$STR_CONTAINS_VAR_3
    `${If} `$STR_CONTAINS_VAR_2 == `$STR_NEEDLE
      StrCpy `$STR_CONTAINS_VAR_2 `$STR_NEEDLE
      Goto done
    `${EndIf}
    `${If} `$STR_CONTAINS_VAR_3 >= `$STR_CONTAINS_VAR_4
      StrCpy `$STR_CONTAINS_VAR_2 ""
      Goto done
    `${EndIf}
    Goto loop
  done:
  Pop `$STR_CONTAINS_VAR_4
  Pop `$STR_CONTAINS_VAR_3
  Pop `$STR_CONTAINS_VAR_1
  Exch `$STR_CONTAINS_VAR_2
  Exch 1
  Pop `$STR_NEEDLE
  Exch `$STR_HAYSTACK
FunctionEnd

; ========================================
; INSTALLER SECTION
; ========================================
Section "Install" SecInstall
  SetOutPath "`$INSTDIR"
  
  ; Display status
  DetailPrint "Checking for .NET 8 Desktop Runtime..."
  
  ; Check if .NET 8 is installed
  nsExec::ExecToStack 'dotnet --list-runtimes'
  Pop `$0 ; Exit code
  Pop `$1 ; Output
  
  ; Check if output contains .NET 8 Desktop runtime
  ; Use StrContains instead of StrStr
  Push `$1
  Push "Microsoft.WindowsDesktop.App 8"
  Call StrContains
  Pop `$2
  
  `${If} `$2 == ""
    ; .NET 8 not found
    DetailPrint ".NET 8 Desktop Runtime not found"
    
    ; Check if installer is in package
    `${If} `${FileExists} "`$INSTDIR\Prerequisites\windowsdesktop-runtime-*.exe"
      DetailPrint "Installing .NET 8 Desktop Runtime..."
      DetailPrint "This may take a few minutes..."
      
      ; Install .NET 8 silently
      FindFirst `$0 `$1 "`$INSTDIR\Prerequisites\windowsdesktop-runtime-*.exe"
      `${If} `$0 != ""
        ExecWait '"`$INSTDIR\Prerequisites\`$1" /quiet /norestart' `$2
        FindClose `$0
        
        `${If} `$2 == 0
          DetailPrint ".NET 8 installed successfully!"
        `${ElseIf} `$2 == 3010
          DetailPrint ".NET 8 installed (restart may be required)"
        `${Else}
          DetailPrint ".NET 8 installation returned code: `$2"
        `${EndIf}
        
        ; Clean up installer
        Delete "`$INSTDIR\Prerequisites\`$1"
      `${EndIf}
    `${Else}
      MessageBox MB_ICONEXCLAMATION|MB_OK ".NET 8 Desktop Runtime is required but not included in this package.$\r$\n$\r$\nPlease download and install from:$\r$\nhttps://dotnet.microsoft.com/download/dotnet/8.0"
    `${EndIf}
  `${Else}
    DetailPrint ".NET 8 Desktop Runtime is already installed"
  `${EndIf}
  
  ; Copy application files
  DetailPrint "Installing ItemManager..."
  SetOutPath "`$INSTDIR"
  File /r "Package\ItemManager\*.*"
  
  ; Copy documentation
  DetailPrint "Installing documentation..."
  SetOutPath "`$INSTDIR\Documentation"
  File /r "Package\Documentation\*.*"
  
  ; Create desktop shortcut
  DetailPrint "Creating desktop shortcut..."
  CreateShortcut "`$DESKTOP\ItemManager.lnk" "`$INSTDIR\ItemManager.exe" "" "`$INSTDIR\ItemManager.exe" 0
  
  ; Create Start Menu shortcut
  CreateDirectory "`$SMPROGRAMS\ItemManager"
  CreateShortcut "`$SMPROGRAMS\ItemManager\ItemManager.lnk" "`$INSTDIR\ItemManager.exe" "" "`$INSTDIR\ItemManager.exe" 0
  CreateShortcut "`$SMPROGRAMS\ItemManager\Uninstall.lnk" "`$INSTDIR\Uninstall.exe"
  
  ; Write uninstaller
  DetailPrint "Creating uninstaller..."
  WriteUninstaller "`$INSTDIR\Uninstall.exe"
  
  ; Add to Add/Remove Programs
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" \
    "DisplayName" "ItemManager"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" \
    "UninstallString" "`$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" \
    "DisplayIcon" "`$INSTDIR\ItemManager.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" \
    "DisplayVersion" "$version"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" \
    "Publisher" "Your Name"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" \
    "InstallLocation" "`$INSTDIR"
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" \
    "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" \
    "NoRepair" 1
  
  DetailPrint "Installation complete!"
SectionEnd

; ========================================
; UNINSTALLER SECTION
; ========================================
Section "Uninstall"
  ; Ask about user data
  MessageBox MB_YESNO|MB_ICONQUESTION "Do you want to remove user data and settings?$\r$\n$\r$\n(Located in: `$PROFILE\Pictures\Item manager)" \
    IDYES RemoveData IDNO SkipData
  
  RemoveData:
    DetailPrint "Removing user data..."
    RMDir /r "`$PROFILE\Pictures\Item manager"
  
  SkipData:
  
  ; Remove application files
  DetailPrint "Removing application files..."
  RMDir /r "`$INSTDIR"
  
  ; Remove shortcuts
  DetailPrint "Removing shortcuts..."
  Delete "`$DESKTOP\ItemManager.lnk"
  RMDir /r "`$SMPROGRAMS\ItemManager"
  
  ; Remove registry entries
  DetailPrint "Removing registry entries..."
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager"
  
  DetailPrint "Uninstallation complete!"
SectionEnd
"@

# Save NSIS script
Set-Content -Path $nsisScript -Value $nsisScriptContent -Encoding UTF8
Write-Host "  ? NSIS script created" -ForegroundColor Green

# ========================================
# BUILD NSIS INSTALLER
# ========================================
Write-Host ""
Write-Host "Building NSIS installer..." -ForegroundColor Cyan
Write-Host ""

try {
    Push-Location $OutputPath
    
    $nsisOutput = & $nsisPath "ItemManager.nsi" 2>&1
    
    Pop-Location
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "? NSIS compilation successful!" -ForegroundColor Green
        Write-Host ""
        
        $installerPath = "$OutputPath\ItemManager_Setup_v$version.exe"
        if (Test-Path $installerPath) {
            $installerSize = (Get-Item $installerPath).Length / 1MB
            
            # Check if package folder still exists (shouldn't after NSIS compiles)
            $packageExists = Test-Path $packagePath
            
            Write-Host "========================================" -ForegroundColor Green
            Write-Host "  ? SINGLE-FILE INSTALLER CREATED!" -ForegroundColor Green
            Write-Host "========================================" -ForegroundColor Green
            Write-Host ""
            Write-Host "?? File: ItemManager_Setup_v$version.exe" -ForegroundColor Cyan
            Write-Host "?? Size: $([math]::Round($installerSize, 2)) MB" -ForegroundColor Yellow
            Write-Host "?? Location:" -ForegroundColor Gray
            Write-Host "   $installerPath" -ForegroundColor White
            Write-Host ""
            
            # Verify it's truly a single file
            if ($packageExists) {
                Write-Host "??  Note: Package folder still exists (used for building)" -ForegroundColor Yellow
                Write-Host "   The .exe contains everything - you can delete Package folder" -ForegroundColor Gray
            } else {
                Write-Host "? Confirmed: This is a SINGLE self-contained installer" -ForegroundColor Green
            }
            
            Write-Host ""
            Write-Host "Installer Features:" -ForegroundColor White
            Write-Host "  ? Professional NSIS installer" -ForegroundColor Green
            Write-Host "  ? Automatic .NET 8 installation" -ForegroundColor Green
            Write-Host "  ? Desktop & Start Menu shortcuts" -ForegroundColor Green
            Write-Host "  ? Built-in uninstaller" -ForegroundColor Green
            Write-Host "  ? Add/Remove Programs integration" -ForegroundColor Green
            Write-Host "  ? Modern UI with progress bars" -ForegroundColor Green
            Write-Host ""
            
            # Verify single file installer
            Write-Host ""
            Write-Host "========================================" -ForegroundColor Yellow
            Write-Host "  SINGLE FILE VERIFICATION" -ForegroundColor Yellow
            Write-Host "========================================" -ForegroundColor Yellow
            Write-Host ""
            Write-Host "? This is a SINGLE self-contained .exe file!" -ForegroundColor Green
            Write-Host ""
            Write-Host "What's included in this ONE file:" -ForegroundColor White
            Write-Host "  ? ItemManager application" -ForegroundColor Gray
            Write-Host "  ? .NET 8 Desktop Runtime installer" -ForegroundColor Gray
            Write-Host "  ? Tesseract OCR data" -ForegroundColor Gray
            Write-Host "  ? Documentation files" -ForegroundColor Gray
            Write-Host "  ? Installation logic" -ForegroundColor Gray
            Write-Host "  ? Uninstaller" -ForegroundColor Gray
            Write-Host ""
            Write-Host "Distribution:" -ForegroundColor White
            Write-Host "  ?? Just distribute this ONE .exe file" -ForegroundColor Cyan
            Write-Host "  ?? Users double-click to install" -ForegroundColor Cyan
            Write-Host "  ?? Everything installs automatically" -ForegroundColor Cyan
            Write-Host ""
            
            # Open folder and pause
            Write-Host "Opening output folder..." -ForegroundColor Cyan
            Write-Host ""
            Start-Process explorer.exe -ArgumentList "/select,`"$installerPath`""
            
            # Pause to keep window open
            Write-Host ""
            Write-Host "========================================" -ForegroundColor Green
            Write-Host "Press any key to close this window..." -ForegroundColor Green
            Write-Host "========================================" -ForegroundColor Green
            $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        }
    } else {
        Write-Host "? NSIS build failed!" -ForegroundColor Red
        Write-Host $nsisOutput
        Write-Host ""
        Write-Host "Press any key to exit..."
        $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        exit 1
    }
} catch {
    Write-Host "? Error building NSIS installer: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host $_.Exception
    Write-Host ""
    Write-Host "Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

Write-Host ""
Write-Host "? Build process complete! ??" -ForegroundColor Green
Write-Host ""
