# ?? SINGLE-FILE INSTALLER COMPLETE GUIDE

## ? What's New

### 1. Version Tracking ?
- **Version in .csproj:** `1.0.0`
- **Author Name:** "Your Name" (change to your actual name!)
- **Dynamic Version:** Loads from assembly automatically
- **Copyright Notice:** Included in About section

### 2. Auto .NET 8 Download ??
- Script automatically downloads .NET 8 if not found
- ~55 MB download
- Interactive prompt: "Download now? [Y/n]"
- No manual download needed!

### 3. Help Documentation ??
- Automatically copies help documents
- Includes in package:
  - HELP_TAB_COMPLETE.md
  - HELP_TAB_VISUAL_GUIDE.md
  - OFFLINE_DOTNET8_QUICKSTART.md
  - OCR_QUICKSTART.md
  - README.md
- Stored in Documentation folder

### 4. Single-File EXE Option ??
- Creates self-extracting EXE (if 7-Zip installed)
- No manual extraction needed
- Double-click to install
- Professional distribution

---

## ?? Setup Instructions

### Step 1: Update Your Name

**File: `ItemManager\ItemManager.csproj`**

Change these lines:
```xml
<Company>Your Name</Company>
<Authors>Your Name</Authors>
<Copyright>Copyright © 2024 Your Name. All rights reserved.</Copyright>
```

To your actual name:
```xml
<Company>John Doe</Company>
<Authors>John Doe</Authors>
<Copyright>Copyright © 2024 John Doe. All rights reserved.</Copyright>
```

**File: `ItemManager\MainWindow.xaml`**

Find line ~1348 and change:
```xml
<Run FontWeight="Bold">Author:</Run> Your Name
```

To:
```xml
<Run FontWeight="Bold">Author:</Run> John Doe
```

And line ~1383:
```xml
<Run FontWeight="Bold">Copyright:</Run> © 2024 Your Name. All rights reserved.
```

To:
```xml
<Run FontWeight="Bold">Copyright:</Run> © 2024 John Doe. All rights reserved.
```

### Step 2: Update Version (Optional)

**File: `ItemManager\ItemManager.csproj`**

Change version from `1.0.0` to whatever you want:
```xml
<Version>1.1.0</Version>
<AssemblyVersion>1.1.0.0</AssemblyVersion>
<FileVersion>1.1.0.0</FileVersion>
```

Version shows automatically in:
- About tab in app
- Installer filename
- README file

### Step 3: Install 7-Zip (Optional but Recommended)

**Why:** Creates single-file EXE installer

**Download:** https://www.7-zip.org/

**Install location:** `C:\Program Files\7-Zip\`

**Without 7-Zip:** Script still creates ZIP file

---

## ?? Creating the Installer

### Option 1: Enhanced Portable Installer (Recommended)

```powershell
# Auto-downloads .NET 8, includes help docs
.\CreatePortableInstaller.ps1 -AutoOpen
```

**What it does:**
1. ? Builds ItemManager
2. ? Copies application files
3. ? Downloads Tesseract data (if needed)
4. ? **Copies help documentation** ? NEW!
5. ? **Asks to download .NET 8** ? NEW!
6. ? Creates Install.bat
7. ? Creates CheckDotNet.ps1
8. ? Creates README
9. ? Creates ZIP archive
10. ? Opens folder automatically

**Output:**
```
PortableInstaller\
??? ItemManager_Portable_v1.0.0_YYYYMMDD_HHMMSS\
    ??? ItemManager\
    ?   ??? ItemManager.exe
    ?   ??? (dll files...)
    ?   ??? tessdata\
    ?   ?   ??? eng.traineddata
    ?   ??? Documentation\          ? NEW!
    ?       ??? HELP_TAB_COMPLETE.md
    ?       ??? OCR_QUICKSTART.md
    ?       ??? ...
    ??? Prerequisites\
    ?   ??? windowsdesktop-runtime-8.0.11-win-x64.exe  ? AUTO-DOWNLOADED!
    ??? Install.bat
    ??? CheckDotNet.ps1
    ??? README.txt

Also creates:
??? ItemManager_Portable_v1.0.0_YYYYMMDD_HHMMSS.zip
```

### Option 2: Single-File EXE Installer (If 7-Zip Installed)

```powershell
# Creates both ZIP and self-extracting EXE
.\CreateSingleFileInstaller.ps1 -AutoOpen
```

**What it does:**
- Everything from Option 1, PLUS:
- ? Creates self-extracting EXE
- ? No extraction needed
- ? Double-click to install
- ? Professional distribution

**Output:**
```
PortableInstaller\
??? ItemManager_Setup_v1.0.0.exe    ? SINGLE FILE! Just distribute this!
??? ItemManager_Setup_v1.0.0.zip    ? Alternative
??? ItemManager_Setup_v1.0.0\       ? Source folder
    ??? (same as Option 1)
```

---

## ?? Usage Scenarios

### Scenario 1: Quick Development Build

```powershell
# Skip build if just testing installer
.\CreatePortableInstaller.ps1 -SkipBuild -AutoOpen
```

### Scenario 2: Production Release

```powershell
# Full build with all features
.\CreateSingleFileInstaller.ps1 -AutoOpen

# Result: ItemManager_Setup_v1.0.0.exe (single file!)
```

### Scenario 3: No 7-Zip Available

```powershell
# Creates ZIP only (still fully functional)
.\CreatePortableInstaller.ps1 -AutoOpen
```

---

## ?? Comparison

| Feature | Old Method | Enhanced Installer | Single-File EXE |
|---------|-----------|-------------------|----------------|
| **Build** | ? Manual | ? Automatic | ? Automatic |
| **.NET 8 Download** | ? Manual | ? Interactive | ? Interactive |
| **Help Docs** | ? Missing | ? Included | ? Included |
| **Version Tracking** | ? Static | ? Dynamic | ? Dynamic |
| **Author Name** | ? Missing | ? Included | ? Included |
| **Distribution** | ?? ZIP only | ?? ZIP | ?? Single EXE |
| **User Experience** | ?? OK | ???? Good | ????? Excellent |

---

## ?? Distribution Guide

### Option 1: Single EXE (Best!)

**File:** `ItemManager_Setup_v1.0.0.exe`

**User Experience:**
```
1. Download EXE
2. Double-click
3. Click "Yes" to install
4. Done! ?
```

**Benefits:**
- ? Single file to distribute
- ? No extraction needed
- ? Professional appearance
- ? Easy to share

### Option 2: ZIP Package

**File:** `ItemManager_Portable_v1.0.0_YYYYMMDD_HHMMSS.zip`

**User Experience:**
```
1. Download ZIP
2. Extract folder
3. Run Install.bat
4. Done! ?
```

**Benefits:**
- ? Works without 7-Zip
- ? Can inspect contents
- ? Good for advanced users

---

## ?? Version Update Workflow

### When Releasing New Version:

1. **Update Version Number**
   ```xml
   <!-- In ItemManager.csproj -->
   <Version>1.1.0</Version>
   ```

2. **Build & Test**
   ```powershell
   dotnet build
   dotnet run  # Test the app
   ```

3. **Create Installer**
   ```powershell
   .\CreateSingleFileInstaller.ps1 -AutoOpen
   ```

4. **Test Installer**
   - Double-click the EXE
   - Verify version shows correctly
   - Check Help tab shows your name

5. **Distribute**
   - Upload `ItemManager_Setup_v1.1.0.exe`
   - Update GitHub release
   - Share download link

---

## ?? What Gets Included

### Application Files:
- ? ItemManager.exe
- ? All DLL dependencies
- ? Resources (icons, etc.)

### OCR Support:
- ? Tesseract 5.x libraries
- ? eng.traineddata (23 MB)
- ? Auto-downloaded if missing

### .NET Runtime:
- ? windowsdesktop-runtime-8.0.11-win-x64.exe (55 MB)
- ? Auto-downloaded if missing
- ? Silent installation option

### Documentation: ? NEW!
- ? HELP_TAB_COMPLETE.md
- ? HELP_TAB_VISUAL_GUIDE.md
- ? OFFLINE_DOTNET8_QUICKSTART.md
- ? OCR_QUICKSTART.md
- ? README.md

### Installation Scripts:
- ? Install.bat (main installer)
- ? CheckDotNet.ps1 (.NET detection)
- ? README.txt (user instructions)

---

## ?? Customization

### Change Version:

```xml
<!-- ItemManager.csproj -->
<Version>2.0.0</Version>
<AssemblyVersion>2.0.0.0</AssemblyVersion>
<FileVersion>2.0.0.0</FileVersion>
```

### Change Author:

```xml
<!-- ItemManager.csproj -->
<Company>My Company</Company>
<Authors>My Name</Authors>
<Copyright>Copyright © 2024 My Name. All rights reserved.</Copyright>
```

```xml
<!-- MainWindow.xaml, line ~1348 -->
<Run FontWeight="Bold">Author:</Run> My Name
```

### Add More Help Docs:

```powershell
# In CreatePortableInstaller.ps1, find $helpDocs array:
$helpDocs = @(
    "HELP_TAB_COMPLETE.md",
    "MY_NEW_GUIDE.md",  # Add your file here
    "README.md"
)
```

---

## ?? Testing Checklist

### Before Distributing:

- [ ] Update version number
- [ ] Update author name
- [ ] Build successfully
- [ ] Test app runs
- [ ] Check About tab shows correct info
- [ ] Create installer
- [ ] Test installer on clean VM
- [ ] Verify .NET 8 installs
- [ ] Verify help docs included
- [ ] Test OCR works
- [ ] Test webcam works
- [ ] All features working

---

## ?? Package Size

| Component | Size | Note |
|-----------|------|------|
| **ItemManager App** | ~50 MB | Application + dependencies |
| **Tesseract OCR** | ~23 MB | Language data |
| **.NET 8 Runtime** | ~55 MB | Framework |
| **Help Documents** | ~1 MB | Markdown files |
| **Installer Scripts** | <1 MB | Batch/PowerShell |
| **Total** | **~130 MB** | Complete package |

### Single EXE:
- **Compressed:** ~60-70 MB (7-Zip compression)
- **Extracted:** ~130 MB

---

## ?? Quick Commands

### Build Only:
```powershell
dotnet build -c Release
```

### Create Installer (Auto-download everything):
```powershell
.\CreatePortableInstaller.ps1 -AutoOpen
```

### Create Single-File EXE:
```powershell
.\CreateSingleFileInstaller.ps1 -AutoOpen
```

### Skip Build (for testing):
```powershell
.\CreatePortableInstaller.ps1 -SkipBuild -AutoOpen
```

---

## ? What You Get

### Enhanced Features:

1. **Version Tracking**
   - Shows in About tab
   - Updates automatically
   - Included in filename

2. **Author Attribution**
   - Your name in About
   - Copyright notice
   - Professional credits

3. **Auto Downloads**
   - .NET 8 Runtime (55 MB)
   - Tesseract data (23 MB)
   - No manual downloads

4. **Complete Documentation**
   - All help files included
   - Available in app
   - Copied to Documentation folder

5. **Professional Distribution**
   - Single EXE option
   - Or traditional ZIP
   - Your choice!

---

## ?? Quick Start

### 1. Update Your Info:
```xml
<!-- ItemManager.csproj -->
<Version>1.0.0</Version>
<Authors>YOUR NAME HERE</Authors>
```

```xml
<!-- MainWindow.xaml -->
<Run FontWeight="Bold">Author:</Run> YOUR NAME HERE
```

### 2. Build:
```powershell
dotnet build -c Release
```

### 3. Create Installer:
```powershell
.\CreateSingleFileInstaller.ps1 -AutoOpen
```

### 4. Distribute:
```
Share: ItemManager_Setup_v1.0.0.exe
```

**Done!** Your professional installer is ready! ??

---

## ?? Pro Tips

### Tip 1: Version Incrementing

```
1.0.0 ? Initial release
1.0.1 ? Bug fix
1.1.0 ? New feature
2.0.0 ? Major update
```

### Tip 2: Keep Installers Organized

```
Releases\
??? v1.0.0\
?   ??? ItemManager_Setup_v1.0.0.exe
?   ??? ItemManager_Setup_v1.0.0.zip
??? v1.1.0\
?   ??? ItemManager_Setup_v1.1.0.exe
?   ??? ItemManager_Setup_v1.1.0.zip
```

### Tip 3: GitHub Releases

Upload both:
- **ItemManager_Setup_v1.0.0.exe** (recommended)
- **ItemManager_Setup_v1.0.0.zip** (alternative)

### Tip 4: Changelog

Keep a CHANGELOG.md:
```markdown
# Changelog

## [1.1.0] - 2024-01-15
### Added
- New feature X
- Improved feature Y

### Fixed
- Bug Z

## [1.0.0] - 2024-01-01
### Initial Release
```

---

## ?? Summary

### You Now Have:

? **Version Tracking** - Auto-updates in UI  
? **Author Attribution** - Your name everywhere  
? **Auto Downloads** - .NET 8 + Tesseract  
? **Help Documents** - All included automatically  
? **Single-File EXE** - Professional distribution  
? **Complete Package** - Everything users need  

### Files Created/Modified:

1. **ItemManager.csproj** - Version & author info
2. **MainWindow.xaml** - About section updated
3. **MainWindow.xaml.cs** - Dynamic version loading
4. **CreatePortableInstaller.ps1** - Enhanced with docs & download
5. **CreateSingleFileInstaller.ps1** - NEW! Single-file EXE creator

### Distribution Options:

1. **?? Best:** `ItemManager_Setup_v1.0.0.exe` (single file!)
2. **?? Alternative:** `ItemManager_Setup_v1.0.0.zip` (traditional)

---

**Your ItemManager installer is now professional-grade!** ??

Users get:
- ? Single-file installer (if using SFX option)
- ? All dependencies auto-installed
- ? Complete documentation included
- ? Your name and version info
- ? Professional appearance

**Ready to distribute!** ??
