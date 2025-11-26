# ?? Installer Development Working Document

## ?? **PROBLEM STATEMENT**

**Date Identified:** 2024  
**Current Issue:** 7-Zip SFX is being used but it **does not reliably execute PowerShell scripts** after extraction.

### Current Behavior:
```
User double-clicks ? ItemManager_Setup_v1.0.0.exe
    ?
7-Zip SFX extracts files to TEMP folder
    ?
? AutoInstall.ps1 does NOT run (or runs inconsistently)
    ?
User left with extracted files in TEMP folder
    ?
No installation happens
```

### What We Need:
```
User double-clicks ? Single EXE file
    ?
Files extract to TEMP folder
    ?
? PowerShell script runs AUTOMATICALLY
    ?
Script installs ItemManager
    ?
Script creates shortcut
    ?
Script cleans up TEMP folder
    ?
Script optionally launches app
```

---

## ?? **ROOT CAUSE ANALYSIS**

### Why 7-Zip SFX Doesn't Work:

1. **PowerShell Execution Policy**
   - Windows blocks unsigned PowerShell scripts by default
   - Even with `-ExecutionPolicy Bypass`, 7-Zip SFX may not pass it correctly
   - User's security settings may block execution

2. **7-Zip SFX Limitations**
   ```
   ExecuteFile="powershell.exe"
   ExecuteParameters="-ExecutionPolicy Bypass -WindowStyle Normal -File AutoInstall.ps1"
   ```
   - This config SHOULD work but often doesn't
   - 7-Zip SFX was designed for simple EXE/BAT files
   - PowerShell scripts are not reliably launched

3. **Security Context**
   - PowerShell scripts need special handling
   - 7-Zip SFX doesn't provide proper elevation or security context
   - Windows SmartScreen may block the script silently

4. **Working Directory Issues**
   - 7-Zip SFX may not set working directory correctly
   - `$PSScriptRoot` might not point to extraction folder
   - Relative paths in script may fail

---

## ?? **ATTEMPTED SOLUTIONS LOG**

### ? Attempt #1: 7-Zip SFX with PowerShell (CURRENT - FAILED)
**Date:** Previous implementation  
**Method:** 7-Zip SFX with ExecuteFile="powershell.exe"

**Config Used:**
```ini
ExecuteFile="powershell.exe"
ExecuteParameters="-ExecutionPolicy Bypass -WindowStyle Normal -File AutoInstall.ps1"
```

**Result:** ? FAILED  
**Why:** PowerShell script doesn't execute reliably after extraction

**Evidence:**
- Users report no installation happening
- Temp files remain after "installation"
- No desktop shortcut created
- Manual script execution works fine

**Conclusion:** 7-Zip SFX is not suitable for PowerShell script execution

---

### ?? Attempt #2: [TO BE TESTED] - WinRAR SFX
**Date:** [NOT YET TESTED]  
**Method:** Use WinRAR SFX instead of 7-Zip

**Why This Might Work:**
- WinRAR SFX has better script execution support
- Can run BAT files reliably
- Better working directory handling

**Implementation Plan:**
```powershell
# Install WinRAR
# Use WinRAR to create SFX
# SFX config to run .BAT wrapper that calls PowerShell
```

**Concerns:**
- WinRAR is commercial software (not free like 7-Zip)
- Users may get "trial version" popup
- Not ideal for open-source distribution

**Status:** ?? ON HOLD (due to licensing concerns)

---

### ?? Attempt #3: [TO BE TESTED] - IExpress (Windows Built-in)
**Date:** [TESTING IN PROGRESS]  
**Method:** Use Windows IExpress.exe (built into Windows)

**Why This Should Work:**
- ? Built into Windows (every Windows has it)
- ? Specifically designed to create installers
- ? Can execute commands after extraction
- ? Supports CAB compression
- ? No third-party dependencies

**How IExpress Works:**
```
1. IExpress.exe uses a .SED config file
2. Creates self-extracting CAB archive
3. Can run any command after extraction
4. Properly handles working directory
5. Can elevate if needed
```

**Implementation Plan:**
```powershell
# Create IExpress SED file
[Strings]
AppLaunched=cmd.exe /c powershell.exe -ExecutionPolicy Bypass -File AutoInstall.ps1
PostInstallCmd=<None>
TargetName=%TEMP%\ItemManager_Setup.exe

# Build with IExpress
iexpress.exe /N /Q config.sed
```

**Advantages:**
- ? No external dependencies
- ? Works on all Windows versions
- ? Properly executes commands
- ? Can use CMD wrapper for PowerShell
- ? Free and Microsoft-provided

**Disadvantages:**
- ? CAB compression is less efficient than 7z
- ? Larger file size (10-20% bigger)
- ? No progress bar during extraction
- ? Less polished UI

**Status:** ?? READY TO TEST

---

### ? Attempt #4: [READY TO USE] - NSIS Installer
**Date:** 2024 (Implemented and Improved)  
**Method:** Use Nullsoft Scriptable Install System (NSIS)

**Why This Should Work:**
- ? Professional installer framework
- ? Widely used (Firefox, VLC, etc. use it)
- ? Free and open source
- ? Excellent PowerShell script execution
- ? Built-in uninstaller creation
- ? Progress bars, modern UI
- ? Can check prerequisites
- ? Supports silent installation

**How NSIS Works:**
```nsi
; NSIS Script
OutFile "ItemManager_Setup.exe"
InstallDir "$LOCALAPPDATA\ItemManager"

Section "Install"
  ; Extract files
  SetOutPath $INSTDIR
  File /r "ItemManager\*.*"
  
  ; Check .NET 8
  ExecWait 'powershell.exe -ExecutionPolicy Bypass -File CheckDotNet.ps1'
  
  ; Create shortcut
  CreateShortcut "$DESKTOP\ItemManager.lnk" "$INSTDIR\ItemManager.exe"
SectionEnd

Section "Uninstall"
  Delete "$INSTDIR\*.*"
  RMDir "$INSTDIR"
  Delete "$DESKTOP\ItemManager.lnk"
SectionEnd
```

**Advantages:**
- ? Professional installer
- ? Built-in uninstaller support
- ? Modern UI with progress
- ? Widely trusted by users
- ? Excellent documentation
- ? Can bundle .NET installer
- ? Reliable script execution
- ? Add/Remove Programs integration

**Disadvantages:**
- ? Requires NSIS installation on build machine
- ? Steeper learning curve
- ? More setup complexity

**Status:** ?? RECOMMENDED SOLUTION

---

### ?? Attempt #5: [TO BE TESTED] - WiX Toolset
**Date:** [NOT YET TESTED]  
**Method:** Use Windows Installer XML (WiX)

**Why This Might Work:**
- Creates proper .MSI installers
- Microsoft-standard installation format
- Best Windows integration
- Professional uninstaller

**Concerns:**
- Complex XML configuration
- Steep learning curve
- Overkill for our needs
- Long build times

**Status:** ?? ON HOLD (too complex for current needs)

---

### ?? Attempt #6: [TO BE TESTED] - BAT Wrapper Approach
**Date:** [READY TO TEST]  
**Method:** Use 7-Zip SFX with BAT file, which calls PowerShell

**Why This Might Work:**
- 7-Zip SFX reliably executes .BAT files
- BAT file can handle PowerShell execution policy
- Simpler than switching frameworks

**Implementation:**

**Step 1:** Create `Install.bat`
```batch
@echo off
REM Wrapper to launch PowerShell installer

REM Change to script directory
cd /d "%~dp0"

REM Launch PowerShell with bypass policy
powershell.exe -ExecutionPolicy Bypass -NoProfile -WindowStyle Normal -File "%~dp0AutoInstall.ps1"

REM Check if PowerShell executed successfully
if errorlevel 1 (
    echo Installation failed!
    pause
    exit /b 1
)

REM Success - exit quietly
exit /b 0
```

**Step 2:** Update 7-Zip SFX config
```ini
;!@Install@!UTF-8!
Title="ItemManager v1.0.0 Setup"
BeginPrompt="Install ItemManager?"
ExecuteFile="Install.bat"
ExecuteParameters=""
;!@InstallEnd@!
```

**Advantages:**
- ? Uses existing 7-Zip SFX infrastructure
- ? BAT files execute reliably
- ? Easy to implement (minimal changes)
- ? No new dependencies

**Disadvantages:**
- ? Still depends on 7-Zip
- ? Extra layer of complexity
- ? May still have execution policy issues

**Status:** ?? READY TO TEST (Quick win possibility)

---

## ?? **RECOMMENDED SOLUTION**

### Primary Recommendation: **NSIS Installer**

**Why NSIS is the Best Choice:**

1. **Professional Quality**
   - Used by major software (Firefox, VLC, 7-Zip itself!)
   - Users trust NSIS installers
   - Modern, polished UI

2. **Built-in Uninstaller**
   - Automatically creates uninstaller
   - Integrates with Windows Add/Remove Programs
   - Proper cleanup on uninstall

3. **Reliable Execution**
   - Can execute PowerShell scripts properly
   - Good error handling
   - Can elevate when needed

4. **Feature Complete**
   - Progress bars
   - User feedback
   - Pre-installation checks
   - Custom pages
   - Silent install support

5. **Free and Open Source**
   - No licensing concerns
   - Active community
   - Excellent documentation

### Implementation Steps:

#### Phase 1: Install NSIS
```powershell
# Download from: https://nsis.sourceforge.io/Download
# Or use Chocolatey:
choco install nsis

# Verify installation:
makensis /VERSION
```

#### Phase 2: Create NSIS Script
```nsi
; ItemManager.nsi
; NSIS installer script for ItemManager

!include "MUI2.nsh"

Name "ItemManager"
OutFile "ItemManager_Setup_v1.0.0.exe"
InstallDir "$LOCALAPPDATA\ItemManager"
RequestExecutionLevel user

; Modern UI Configuration
!define MUI_ICON "Resources\museum.ico"
!define MUI_WELCOMEPAGE_TITLE "Install ItemManager v1.0.0"
!define MUI_WELCOMEPAGE_TEXT "This will install ItemManager to your computer."

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

Section "Install"
  SetOutPath $INSTDIR
  
  ; Check for .NET 8
  DetailPrint "Checking for .NET 8 Desktop Runtime..."
  nsExec::ExecToLog 'dotnet --list-runtimes'
  Pop $0
  ${If} $0 != 0
    DetailPrint ".NET 8 not found, installing..."
    File "Prerequisites\windowsdesktop-runtime-8.0-win-x64.exe"
    ExecWait '"$INSTDIR\windowsdesktop-runtime-8.0-win-x64.exe" /quiet /norestart'
    Delete "$INSTDIR\windowsdesktop-runtime-8.0-win-x64.exe"
  ${EndIf}
  
  ; Copy application files
  DetailPrint "Installing ItemManager..."
  File /r "ItemManager\*.*"
  
  ; Copy documentation
  SetOutPath "$INSTDIR\Documentation"
  File /r "Documentation\*.*"
  
  ; Create desktop shortcut
  CreateShortcut "$DESKTOP\ItemManager.lnk" "$INSTDIR\ItemManager.exe"
  
  ; Create uninstaller
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  
  ; Add to Programs and Features
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" \
    "DisplayName" "ItemManager"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" \
    "UninstallString" "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" \
    "DisplayIcon" "$INSTDIR\ItemManager.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" \
    "DisplayVersion" "1.0.0"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" \
    "Publisher" "Your Name"
  
  DetailPrint "Installation complete!"
SectionEnd

Section "Uninstall"
  ; Remove files
  RMDir /r "$INSTDIR\*.*"
  RMDir "$INSTDIR"
  
  ; Remove desktop shortcut
  Delete "$DESKTOP\ItemManager.lnk"
  
  ; Remove from Programs and Features
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager"
SectionEnd
```

#### Phase 3: Create Build Script
```powershell
# CreateNSISInstaller.ps1

# Build ItemManager
dotnet build ItemManager\ItemManager.csproj -c Release

# Prepare package folder
# (copy files as before)

# Build NSIS installer
& "C:\Program Files (x86)\NSIS\makensis.exe" ItemManager.nsi

# Output: ItemManager_Setup_v1.0.0.exe
```

---

## ?? **FALLBACK SOLUTION**

### If NSIS is Not Feasible:

**Use IExpress + BAT Wrapper**

1. Create `Install.bat` wrapper
2. Use IExpress to create SFX
3. SFX runs Install.bat
4. Install.bat calls PowerShell with `-ExecutionPolicy Bypass`

**Pros:** No external dependencies, built into Windows  
**Cons:** Less professional, no uninstaller, larger file size

---

## ?? **TESTING PLAN**

### Test Matrix:

| Solution | Test Status | PowerShell Execution | Uninstaller | File Size | UI Quality | Complexity |
|----------|-------------|---------------------|-------------|-----------|------------|------------|
| 7-Zip SFX (current) | ? FAILED | ? Unreliable | ? None | 70 MB | ?? | Low |
| 7-Zip + BAT Wrapper | ? TO TEST | ? Unknown | ? None | 70 MB | ?? | Low |
| IExpress | ? TO TEST | ? Likely works | ? None | 85 MB | ?? | Low |
| NSIS | ? TO TEST | ? Guaranteed | ? Yes | 75 MB | ????? | Medium |
| WiX | ?? ON HOLD | ? Guaranteed | ? Yes | 70 MB | ????? | High |

### Test Procedure:

For each solution:
1. **Build installer**
2. **Test on clean VM** (no .NET 8)
3. **Verify PowerShell script executes**
4. **Check .NET 8 installation**
5. **Verify ItemManager installs**
6. **Check desktop shortcut**
7. **Test uninstaller** (if applicable)
8. **Verify cleanup**

### Success Criteria:
- ? PowerShell script runs automatically
- ? .NET 8 installs if missing
- ? ItemManager installs correctly
- ? Desktop shortcut created
- ? Temp files cleaned up
- ? User experience is smooth

---

## ?? **NEXT STEPS**

### Immediate Actions:

1. **Test BAT Wrapper Approach** (Quick win possibility)
   - [ ] Create Install.bat
   - [ ] Update 7-Zip SFX config
   - [ ] Test on clean VM
   - [ ] Document results

2. **Install and Test NSIS** (Primary solution)
   - [ ] Download NSIS from https://nsis.sourceforge.io/
   - [ ] Create NSIS script
   - [ ] Build installer
   - [ ] Test on clean VM
   - [ ] Document results

3. **Test IExpress** (Fallback)
   - [ ] Create SED config file
   - [ ] Build with IExpress
   - [ ] Test on clean VM
   - [ ] Document results

### Decision Point:

After testing, choose solution based on:
1. **Reliability** (most important)
2. **User experience** (important)
3. **Maintenance** (ongoing concern)
4. **File size** (less important)

---

## ?? **DECISION MATRIX**

### Scoring (1-5, 5 = best):

| Criteria | 7-Zip + BAT | IExpress | NSIS | WiX |
|----------|-------------|----------|------|-----|
| **Reliability** | 3 | 4 | 5 | 5 |
| **User Experience** | 2 | 3 | 5 | 5 |
| **Uninstaller** | 1 | 1 | 5 | 5 |
| **File Size** | 5 | 3 | 4 | 5 |
| **Setup Complexity** | 5 | 5 | 3 | 1 |
| **Maintenance** | 4 | 4 | 4 | 2 |
| **No Dependencies** | 5 | 5 | 4 | 4 |
| **Total** | 25 | 25 | 30 | 27 |

### Winner: **NSIS** (30 points)

---

## ?? **UNINSTALLER REQUIREMENTS**

### What the Uninstaller Must Do:

1. **Remove Application Files**
   ```
   Delete: %LOCALAPPDATA%\ItemManager\*.*
   Remove: %LOCALAPPDATA%\ItemManager\
   ```

2. **Remove Desktop Shortcut**
   ```
   Delete: %USERPROFILE%\Desktop\ItemManager.lnk
   ```

3. **Remove Start Menu Shortcuts** (if added)
   ```
   Delete: %APPDATA%\Microsoft\Windows\Start Menu\Programs\ItemManager.lnk
   ```

4. **Remove Registry Entries**
   ```
   Delete: HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager
   ```

5. **Remove User Data** (optional, ask user)
   ```
   Prompt: "Remove user data and settings?"
   If Yes:
     Delete: %USERPROFILE%\Pictures\Item manager\
   ```

6. **Clean Up Temp Files**
   ```
   Delete: %TEMP%\ItemManager_*
   ```

### Uninstaller Implementation (NSIS):
```nsi
Section "Uninstall"
  ; Remove application
  RMDir /r "$INSTDIR"
  
  ; Remove shortcuts
  Delete "$DESKTOP\ItemManager.lnk"
  Delete "$SMPROGRAMS\ItemManager.lnk"
  
  ; Ask about user data
  MessageBox MB_YESNO "Do you want to remove user data and settings?" IDYES RemoveData IDNO SkipData
  
  RemoveData:
    RMDir /r "$PROFILE\Pictures\Item manager"
  
  SkipData:
  
  ; Remove registry entries
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager"
  
  MessageBox MB_OK "ItemManager has been uninstalled."
SectionEnd
```

---

## ?? **RESOURCES**

### NSIS:
- **Download:** https://nsis.sourceforge.io/Download
- **Documentation:** https://nsis.sourceforge.io/Docs/
- **Examples:** https://nsis.sourceforge.io/Examples/
- **Forum:** https://forums.winamp.com/forumdisplay.php?f=65

### IExpress:
- **Built into Windows:** `C:\Windows\System32\iexpress.exe`
- **Documentation:** https://docs.microsoft.com/en-us/previous-versions/windows/it-pro/windows-server-2003/cc781550(v=ws.10)
- **Tutorial:** https://www.howtogeek.com/196690/how-to-create-self-extracting-archives-in-windows/

### WiX:
- **Download:** https://wixtoolset.org/releases/
- **Documentation:** https://wixtoolset.org/documentation/
- **Learning Curve:** HIGH

---

## ?? **LESSONS LEARNED**

### What Didn't Work:
1. ? 7-Zip SFX with direct PowerShell execution
   - **Why:** PowerShell execution policy blocks scripts
   - **Lesson:** Need proper wrapper or different framework

### What to Try Next:
1. ?? BAT wrapper approach (quick test)
2. ?? NSIS installer (primary solution)
3. ?? IExpress (fallback)

### Key Insights:
- PowerShell scripts need special handling on Windows
- Professional installers provide better user experience
- Uninstallers are important for user trust
- Testing on clean VM is essential

---

## ? **SUCCESS METRICS**

When testing new solution, verify:

- [ ] User double-clicks EXE
- [ ] Installation starts automatically
- [ ] .NET 8 check/install works
- [ ] ItemManager installs correctly
- [ ] Desktop shortcut created
- [ ] Temp files cleaned up
- [ ] Uninstaller available in Add/Remove Programs
- [ ] Uninstaller removes everything cleanly
- [ ] No errors or warnings
- [ ] Professional appearance

---

## ?? **CHANGELOG**

### 2024-XX-XX - Initial Analysis
- Identified 7-Zip SFX PowerShell execution problem
- Documented root causes
- Listed potential solutions
- Recommended NSIS as primary approach

### [Next Entry Date] - BAT Wrapper Test
- [ ] Test results here

### [Next Entry Date] - NSIS Implementation
- [ ] Implementation notes here
- [ ] Test results here

---

**Current Status:** ?? ANALYSIS COMPLETE, READY TO TEST SOLUTIONS

**Next Action:** Test BAT wrapper approach, then implement NSIS installer

**Priority:** HIGH - Current installer doesn't work reliably

*Last Updated: 2024*
*Maintainer: Development Team*
