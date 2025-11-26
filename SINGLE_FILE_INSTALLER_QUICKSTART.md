# ?? QUICK SETUP: Single-File Installer

## ? 3 Steps to Professional Installer

### Step 1: Add Your Name (2 minutes)

**File 1:** `ItemManager\ItemManager.csproj`

Find these lines (around line 15-17) and change "Your Name":
```xml
<Company>Your Name</Company>
<Authors>Your Name</Authors>
<Copyright>Copyright © 2024 Your Name. All rights reserved.</Copyright>
```

**File 2:** `ItemManager\MainWindow.xaml`

Find line ~1348 and change:
```xml
<Run FontWeight="Bold">Author:</Run> Your Name
```

Find line ~1383 and change:
```xml
<Run FontWeight="Bold">Copyright:</Run> © 2024 Your Name. All rights reserved.
```

---

### Step 2: Install 7-Zip (Optional, 1 minute)

**Why:** Creates single EXE file (double-click to install)

**Download:** https://www.7-zip.org/

**Without 7-Zip:** Script creates ZIP instead (still works fine!)

---

### Step 3: Create Installer (5 minutes)

```powershell
# Option A: Single EXE (if 7-Zip installed)
.\CreateSingleFileInstaller.ps1 -AutoOpen

# Option B: ZIP package (works without 7-Zip)
.\CreatePortableInstaller.ps1 -AutoOpen
```

**What happens:**
1. ? Builds ItemManager
2. ? Downloads .NET 8 (~55 MB) - you'll be asked: "Download? [Y/n]"
3. ? Includes Tesseract OCR
4. ? Copies help documents
5. ? Creates installer
6. ? Opens folder with result

**Result:**
- **With 7-Zip:** `ItemManager_Setup_v1.0.0.exe` (single file! ~70 MB)
- **Without 7-Zip:** `ItemManager_Portable_v1.0.0.zip` (~130 MB)

---

## ?? What You Get

### Single EXE (Option A - Recommended):
```
ItemManager_Setup_v1.0.0.exe  ? Just distribute this one file!
```

**User experience:**
1. Download EXE
2. Double-click
3. Done! ?

### ZIP Package (Option B - Alternative):
```
ItemManager_Portable_v1.0.0_YYYYMMDD_HHMMSS.zip
```

**User experience:**
1. Download ZIP
2. Extract
3. Run Install.bat
4. Done! ?

---

## ?? What's Included Automatically

| Component | Included | Auto-Downloaded |
|-----------|----------|----------------|
| **ItemManager App** | ? Yes | - |
| **.NET 8 Runtime** | ? Yes | ? Yes (~55 MB) |
| **Tesseract OCR** | ? Yes | ? Yes (~23 MB) |
| **Help Documents** | ? Yes | - |
| **Install Scripts** | ? Yes | - |

**Total Size:** ~130 MB uncompressed, ~70 MB compressed (EXE)

---

## ?? Changing Version

**File:** `ItemManager\ItemManager.csproj`

Find line ~12 and change:
```xml
<Version>1.0.0</Version>
```

To:
```xml
<Version>1.1.0</Version>
```

**Result:**
- Shows in About tab
- Updates filename: `ItemManager_Setup_v1.1.0.exe`
- Updates all documentation

---

## ?? Quick Tips

### Tip 1: Testing Before Distribution

```powershell
# Build and test locally first
dotnet build
dotnet run

# Check version in Help ? About tab
# Then create installer
```

### Tip 2: Distributing

**Recommended:** Share the single EXE file
```
ItemManager_Setup_v1.0.0.exe
```

**Alternative:** Share the ZIP
```
ItemManager_Portable_v1.0.0.zip
```

### Tip 3: GitHub Releases

Upload both files:
- ? EXE (primary download)
- ? ZIP (alternative)

---

## ?? Quick Test

### After Creating Installer:

1. **Find the file:**
   - `PortableInstaller\ItemManager_Setup_v1.0.0.exe` (or .zip)

2. **Test on a VM or another computer:**
   - Copy file
   - Double-click EXE (or extract ZIP and run Install.bat)
   - Verify installs correctly

3. **Check the app:**
   - Click Help tab
   - Check About section
   - Verify your name appears
   - Verify version is correct

---

## ? Super Quick Reference

### Update Your Name:
```
1. ItemManager.csproj ? Change "Your Name"
2. MainWindow.xaml ? Change "Your Name" (2 places)
```

### Create Installer:
```powershell
.\CreateSingleFileInstaller.ps1 -AutoOpen
```

### Result:
```
ItemManager_Setup_v1.0.0.exe ? Distribute this!
```

### User Experience:
```
Download ? Double-click ? Install ? Done! ?
```

---

## ?? Summary

### What You Have:

? **Professional installer** with your name  
? **Auto-downloads** .NET 8 + Tesseract  
? **Includes** all help documentation  
? **Single EXE** option (with 7-Zip)  
? **Version tracking** throughout  

### Time Investment:

- **Setup:** 3-5 minutes (one time)
- **Each Build:** 5-10 minutes
- **User Install:** 2-3 minutes

### Files Changed:

1. ?? `ItemManager.csproj` - Your name & version
2. ?? `MainWindow.xaml` - About section
3. ?? `MainWindow.xaml.cs` - Version loading
4. ? `CreateSingleFileInstaller.ps1` - NEW!
5. ?? `CreatePortableInstaller.ps1` - Enhanced

---

**You're ready to create professional installers!** ??

Just run:
```powershell
.\CreateSingleFileInstaller.ps1 -AutoOpen
```

And distribute the resulting EXE file! ??

---

## ?? Need More Details?

See: **SINGLE_FILE_INSTALLER_COMPLETE.md** for full guide

---

**Happy Building!** ????
