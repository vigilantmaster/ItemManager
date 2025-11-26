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

Section "Install"
  SetOutPath "$INSTDIR"
  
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
