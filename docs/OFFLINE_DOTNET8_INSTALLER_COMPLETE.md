# ?? OFFLINE .NET 8 INSTALLER - COMPLETE GUIDE

## ?? Overview

Your ItemManager installer now includes **automatic .NET 8 installation** with full offline support!

### What's New:

? **Includes .NET 8 Runtime** (~55 MB)  
? **Auto-detects** if .NET 8 is installed  
? **Auto-installs** if missing  
? **Fully offline** - no internet required!  
? **Silent installation** - minimal user interaction  

---

## ?? Quick Start

### Step 1: Download .NET 8 Runtime

1. **Go to:** https://dotnet.microsoft.com/download/dotnet/8.0

2. **Find:** ".NET Desktop Runtime 8.0.x"

3. **Download:** The **x64** installer
   - Look for: "Desktop Runtime x64"
   - File: `windowsdesktop-runtime-8.0.x-win-x64.exe`
   - Size: ~55 MB

4. **Save** to your ItemManager project folder

### Step 2: Create Package

```powershell
# Run the enhanced installer creator
.\CreatePortableInstaller.ps1 -AutoOpen
```

### Step 3: Distribute

Share the created ZIP file - it includes everything needed!

---

## ?? How It Works

### Installation Flow:

```
User runs Install.bat
    ?
Check for .NET 8
    ?
???????????????????????
? .NET 8 found?       ?
???????????????????????
? YES ? Skip install  ????? Continue
? NO  ? Auto-install  ????? Continue
???????????????????????
    ?
Copy ItemManager files
    ?
Create shortcuts
    ?
Done! ?
```

### Detection Methods:

The installer uses **3 methods** to detect .NET 8:

1. **Command Line:** `dotnet --list-runtimes`
2. **Registry:** Checks Windows registry keys
3. **File System:** Checks installation folders

---

## ?? Package Structure

### Complete Package Contents:

```
ItemManager_Portable_vX.X.X/
??? ItemManager/                              # App files (~50 MB)
?   ??? ItemManager.exe
?   ??? ItemManager.dll
?   ??? (dependencies...)
?   ??? tessdata/
?       ??? eng.traineddata                   # OCR data (~23 MB)
?
??? Prerequisites/                            # NEW!
?   ??? windowsdesktop-runtime-8.0.x-win-x64.exe  # ~55 MB
?
??? Install.bat                               # Enhanced installer
??? CheckDotNet.ps1                           # .NET detection
??? README.txt                                # Instructions

Total Size: ~130 MB (with .NET 8 included)
```

---

## ?? User Experience

### Scenario 1: .NET 8 Already Installed

```
User runs Install.bat

[1/4] Checking for .NET 8 Runtime...
  ? .NET 8 Desktop Runtime is already installed

[2/4] Locating data folder...
  ? Found existing: C:\Users\...\Pictures\Item manager

[3/4] Installing ItemManager...
  ? Application files installed

[4/4] Creating shortcuts...
  ? Desktop shortcut created

===============================================
    Installation Complete!
===============================================

Total time: ~10 seconds
```

### Scenario 2: .NET 8 Needs Installation

```
User runs Install.bat

[1/4] Checking for .NET 8 Runtime...
  ! .NET 8 Desktop Runtime not found

ItemManager requires .NET 8 Desktop Runtime to run.

Good news: This installer includes .NET 8 (no internet required!)
Installation takes about 1-2 minutes.

Would you like to install .NET 8 Desktop Runtime now? (Y/N)

User presses Y

Installing .NET 8 Desktop Runtime...

This may take 1-2 minutes. Please wait...

Installing from: Prerequisites\windowsdesktop-runtime-8.0.x-win-x64.exe

  ? .NET 8 installed successfully!

Verifying .NET 8 installation...
  ? .NET 8 verified and ready!

[2/4] Locating data folder...
  (continues as normal...)

Total time: ~2 minutes
```

---

## ?? Testing

### Test on Clean System:

1. **Find a computer WITHOUT .NET 8:**
   - Use a VM or clean Windows install
   - Or uninstall .NET 8 temporarily

2. **Copy your ZIP package** to the test system

3. **Extract and run Install.bat**

4. **Verify:**
   - ? .NET 8 detection works
   - ? .NET 8 installation works
   - ? ItemManager starts successfully
   - ? No internet was needed

### Expected Results:

| Test Case | Expected Result |
|-----------|----------------|
| .NET 8 already installed | Skip install, continue ? |
| .NET 8 not installed | Auto-install, continue ? |
| No admin rights | Warning shown, may fail ?? |
| .NET installer missing | Error message, manual instructions ?? |

---

## ?? Files Created/Modified

### New Files:

1. **`CheckDotNet.ps1`**
   - Detects .NET 8 installation
   - Uses 3 detection methods
   - Returns success/failure code

### Modified Files:

1. **`Install.bat`**
   - Added .NET 8 detection
   - Added .NET 8 installation
   - Enhanced error handling
   - Better user feedback

2. **`CreatePortableInstaller.ps1`**
   - Checks for .NET 8 installer
   - Copies .NET 8 to Prerequisites folder
   - Creates download helper if missing
   - Updates README

---

## ?? Advanced Features

### Silent Installation:

The .NET 8 installer runs with these flags:

```batch
windowsdesktop-runtime-8.0.x-win-x64.exe /install /quiet /norestart
```

- `/install` - Install mode
- `/quiet` - No UI
- `/norestart` - Don't reboot

### Administrator Detection:

```batch
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo WARNING: Not running as Administrator
    echo .NET 8 installation requires admin rights
)
```

Shows warning if not admin, but continues anyway.

---

## ?? Creating the Package

### Full Workflow:

```powershell
# 1. Download .NET 8 Runtime first
# Save to project folder as: windowsdesktop-runtime-8.0.x-win-x64.exe

# 2. Create the package
.\CreatePortableInstaller.ps1 -AutoOpen

# Output:
# ========================================
#   ItemManager Portable Installer Creator
#   (with .NET 8 Runtime Support)
# ========================================
#
# [1/8] Building ItemManager...
#   ? Build successful
#
# [2/8] Creating package structure...
#   ? Package structure created
#
# [3/8] Copying application files...
#   ? Application files copied
#
# [4/8] Setting up Tesseract OCR...
#   ? Tesseract data copied
#
# [5/8] Checking for .NET 8 Runtime installer...
#   ? Found: windowsdesktop-runtime-8.0.11-win-x64.exe (54.8 MB)
#   ? .NET 8 Runtime included in package
#
# [6/8] Copying installer scripts...
#   ? Copied: Install.bat
#   ? Copied: CheckDotNet.ps1
#
# [7/8] Creating README...
#   ? README created
#
# [8/8] Creating ZIP archive...
#   ? ZIP created: 132.5 MB
#
# ========================================
#   Package Created Successfully!
# ========================================
#
# Package Contents:
#   ? ItemManager application
#   ? Tesseract OCR with English data
#   ? .NET 8 Desktop Runtime (offline installer)
#   ? Auto-installer (Install.bat)
#   ? .NET detection script (CheckDotNet.ps1)
#   ? README with instructions
```

---

## ?? Troubleshooting

### Issue: .NET 8 Installer Not Found

**Symptom:**
```
[5/8] Checking for .NET 8 Runtime installer...
  ??  .NET 8 Runtime installer not found
```

**Solution:**
1. Download .NET 8 Desktop Runtime from:
   https://dotnet.microsoft.com/download/dotnet/8.0
2. Look for "Desktop Runtime x64"
3. Save as: `windowsdesktop-runtime-8.0.x-win-x64.exe`
4. Place in project folder
5. Run `CreatePortableInstaller.ps1` again

---

### Issue: .NET 8 Installation Fails

**Symptom:**
```
Installing .NET 8 Desktop Runtime...
.NET installation completed with warnings (Code: 1603)
```

**Solutions:**
1. **Run as Administrator:**
   - Right-click Install.bat
   - Select "Run as Administrator"

2. **Manual Installation:**
   - Go to Prerequisites folder
   - Run: `windowsdesktop-runtime-8.0.x-win-x64.exe`
   - Follow prompts

3. **Check existing .NET:**
   - Open PowerShell
   - Run: `dotnet --list-runtimes`
   - Look for "Microsoft.WindowsDesktop.App 8.x.x"

---

### Issue: Verification Fails

**Symptom:**
```
Verifying .NET 8 installation...
WARNING: .NET 8 verification failed
```

**Solution:**
1. Restart computer
2. Run CheckDotNet.ps1 manually:
   ```powershell
   .\CheckDotNet.ps1
   ```
3. If still fails, try ItemManager anyway - it might work!

---

## ?? Size Comparison

| Package Type | Size | Contents |
|-------------|------|----------|
| **Without .NET 8** | ~75 MB | App + OCR only |
| **With .NET 8** | ~130 MB | App + OCR + .NET 8 |

**Worth it?** YES!

Benefits:
- ? True offline installation
- ? Works on ANY Windows PC
- ? No internet required
- ? One-click installation
- ? Better user experience

---

## ?? Distribution

### For End Users:

**Distribute:** `ItemManager_Portable_vX.X.X_YYYYMMDD_HHMMSS.zip`

**Instructions:**
```
1. Extract ZIP file
2. Right-click Install.bat
3. Select "Run as Administrator"
4. Follow prompts
5. Done! ItemManager will start automatically.
```

### For Advanced Users:

If they prefer manual installation:
```
1. Install .NET 8: Prerequisites\windowsdesktop-runtime-8.0.x-win-x64.exe
2. Copy ItemManager folder to: %USERPROFILE%\Pictures\Item manager\
3. Run: ItemManager\ItemManager.exe
```

---

## ?? Updating

### To Update .NET 8 Version:

1. Download newer .NET 8 Desktop Runtime
2. Replace old file in project folder
3. Run CreatePortableInstaller.ps1 again

### Package Version:

Update in `ItemManager.csproj`:
```xml
<PropertyGroup>
    <Version>1.2.0</Version>
</PropertyGroup>
```

Automatically used in package name!

---

## ? Checklist

### Before Creating Package:

- [ ] Downloaded .NET 8 Desktop Runtime (x64)
- [ ] Saved as: `windowsdesktop-runtime-8.0.x-win-x64.exe`
- [ ] Placed in project root folder
- [ ] Tesseract data available
- [ ] Application builds successfully

### After Creating Package:

- [ ] ZIP file created
- [ ] Size is ~130 MB (with .NET 8)
- [ ] Extracted and verified Install.bat exists
- [ ] Checked Prerequisites folder has .NET installer
- [ ] Tested on clean system

### Distribution:

- [ ] Renamed ZIP if needed
- [ ] Created release notes
- [ ] Uploaded to distribution site
- [ ] Shared download link

---

## ?? Benefits

### For You (Developer):

- ? Professional installer
- ? No support tickets about .NET
- ? Works on any system
- ? Easy to distribute

### For Users:

- ? One-click installation
- ? No manual .NET download
- ? No internet required
- ? Works immediately

---

## ?? Technical Details

### .NET 8 Desktop Runtime Includes:

- .NET Runtime 8.0.x
- ASP.NET Core Runtime 8.0.x
- Windows Desktop Runtime (WPF + WinForms)

### Detection Script Logic:

```powershell
# Method 1: Command line
dotnet --list-runtimes | grep "WindowsDesktop.App 8."

# Method 2: Registry
HKLM:\SOFTWARE\dotnet\Setup\InstalledVersions\x64\sharedhost

# Method 3: File system
C:\Program Files\dotnet\shared\Microsoft.WindowsDesktop.App\8.x.x
```

### Installation Parameters:

```
/install      - Install mode (vs /repair, /uninstall)
/quiet        - Silent installation (no UI)
/norestart    - Don't automatically reboot
/log <file>   - Optional: Write install log
```

---

## ?? Quick Commands

### Create Package (with .NET 8):
```powershell
.\CreatePortableInstaller.ps1 -AutoOpen
```

### Check .NET 8 Status:
```powershell
.\CheckDotNet.ps1
```

### Test Installation:
```batch
Install.bat
```

### Manual .NET 8 Install:
```batch
Prerequisites\windowsdesktop-runtime-8.0.x-win-x64.exe /install /quiet
```

---

## ?? Summary

### What You Get:

? **Complete Portable Package**
- ItemManager application
- Tesseract OCR
- .NET 8 Desktop Runtime
- Auto-installer
- All documentation

? **True Offline Support**
- No internet required
- Includes ALL dependencies
- Works on clean Windows install

? **Professional Experience**
- Auto-detects requirements
- Silent installation
- Clear user feedback
- Error handling

### Total Package Size:
**~130 MB** (worth it for offline support!)

### Installation Time:
- **With .NET 8:** ~2 minutes
- **Without .NET 8:** ~10 seconds

---

**Your ItemManager installer is now enterprise-grade!** ??

Users can install on ANY Windows PC without internet - just extract and run Install.bat!
