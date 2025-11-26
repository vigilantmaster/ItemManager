!include "MUI2.nsh"

Name "ItemManager"
OutFile "ItemManager_Setup_v1.0.0.exe"
InstallDir "$LOCALAPPDATA\ItemManager"
RequestExecutionLevel user

!define MUI_ICON "museum.ico"
!define MUI_WELCOMEPAGE_TITLE "Welcome to ItemManager Setup"
!define MUI_FINISHPAGE_RUN "$INSTDIR\ItemManager.exe"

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
  Pop $0
  Pop $1
  
  ; Check if process was found
  Push $1
  Push "ItemManager.exe"
  Call StrContainsCheck
  Pop $2
  
  StrCmp $2 "" AppNotRunning
    ; App is running - ask user to close it
    MessageBox MB_OKCANCEL|MB_ICONEXCLAMATION \
      "ItemManager is currently running.$\r$\n$\r$\nPlease close ItemManager before continuing.$\r$\n$\r$\nClick OK after closing the application." \
      IDOK CheckAgain IDCANCEL AbortNow
    
    CheckAgain:
      Sleep 1000
      nsExec::ExecToStack 'tasklist /FI "IMAGENAME eq ItemManager.exe" /NH'
      Pop $0
      Pop $1
      Push $1
      Push "ItemManager.exe"
      Call StrContainsCheck
      Pop $2
      StrCmp $2 "" AppNotRunning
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
  Exch $1 ; needle
  Exch
  Exch $0 ; haystack
  Push $2
  Push $3
  Push $4
  
  StrCpy $2 0
  StrLen $3 $1
  
  Loop:
    StrCpy $4 $0 $3 $2
    StrCmp $4 "" NotFound
    StrCmp $4 $1 Found
    IntOp $2 $2 + 1
    Goto Loop
  
  Found:
    StrCpy $0 $1
    Goto Done
  
  NotFound:
    StrCpy $0 ""
  
  Done:
    Pop $4
    Pop $3
    Pop $2
    Pop $1
    Exch $0
FunctionEnd

Section "Install"
; Check if app is running and close it if needed
Call CheckAndCloseApp
  
SetOutPath "$INSTDIR"
  
; Try to delete old files first (in case of reinstall)
DetailPrint "Preparing installation directory..."
Delete "$INSTDIR\*.dll"
Delete "$INSTDIR\*.exe"
  
DetailPrint "Installing ItemManager..."
File /r "Files\ItemManager\*.*"
  
  DetailPrint "Checking for .NET 8..."
  FindFirst $0 $1 "Files\Prerequisites\windowsdesktop-runtime-*.exe"
  StrCmp $0 "" SkipDotNet
  
  DetailPrint "Installing .NET 8 Desktop Runtime..."
  DetailPrint "Please wait, this may take a few minutes..."
  CopyFiles "Files\Prerequisites\$1" "$TEMP\dotnet8.exe"
  ExecWait '"$TEMP\dotnet8.exe" /quiet /norestart' $2
  Delete "$TEMP\dotnet8.exe"
  FindClose $0
  
  IntCmp $2 0 +3
  IntCmp $2 3010 +2
  DetailPrint ".NET 8 installation returned code: $2"
  DetailPrint ".NET 8 installation complete"
  
  SkipDotNet:
  
  DetailPrint "Creating shortcuts..."
  CreateShortcut "$DESKTOP\ItemManager.lnk" "$INSTDIR\ItemManager.exe"
  CreateDirectory "$SMPROGRAMS\ItemManager"
  CreateShortcut "$SMPROGRAMS\ItemManager\ItemManager.lnk" "$INSTDIR\ItemManager.exe"
  CreateShortcut "$SMPROGRAMS\ItemManager\Uninstall.lnk" "$INSTDIR\Uninstall.exe"
  
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayName" "ItemManager"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "UninstallString" "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayIcon" "$INSTDIR\ItemManager.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" "DisplayVersion" "1.0.0"
  
  DetailPrint "Installation complete!"
SectionEnd

Section "Uninstall"
  MessageBox MB_YESNO "Remove user data?" IDYES RemoveData IDNO SkipData
  RemoveData:
    RMDir /r "$PROFILE\Pictures\Item manager"
  SkipData:
  
  RMDir /r "$INSTDIR"
  Delete "$DESKTOP\ItemManager.lnk"
  RMDir /r "$SMPROGRAMS\ItemManager"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager"
SectionEnd
