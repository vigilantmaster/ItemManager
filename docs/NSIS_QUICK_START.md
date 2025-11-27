# ?? NSIS Installer - Quick Start Guide

## ? **Build in 3 Steps**

### Step 1: Install NSIS (One-Time Setup)
```powershell
# Download from: https://nsis.sourceforge.io/Download
# Or use Chocolatey:
choco install nsis
```

### Step 2: Run Build Script
```powershell
.\CreateNSISInstaller.ps1
```

### Step 3: Get Your Installer
```
Output: NSISInstaller\ItemManager_Setup_v1.0.0.exe
```

**That's it!** One single .exe file ready to distribute.

---

## ?? **What You Get**

### Single File Output:
```
ItemManager_Setup_v1.0.0.exe  (~70-130 MB)
```

### Everything Included:
- ? ItemManager application
- ? .NET 8 Desktop Runtime (~55 MB)
- ? Tesseract OCR data
- ? Documentation
- ? Installation logic
- ? Uninstaller

### Professional Features:
- ? Modern wizard UI
- ? Progress bars
- ? Automatic .NET 8 installation
- ? Desktop & Start Menu shortcuts
- ? Add/Remove Programs integration
- ? Clean uninstaller

---

## ?? **Distribution**

### Upload This File:
```
ItemManager_Setup_v1.0.0.exe  ? Only this!
```

### To:
- GitHub Releases
- Your website  
- Cloud storage
- Direct download

### Users Do:
1. Download the .exe
2. Double-click to install
3. Done!

---

## ? **Verification**

### The script will:
- ? Keep window open after build
- ? Open output folder automatically
- ? Show file size and location
- ? Confirm single-file status
- ? Wait for keypress before closing

### You'll See:
```
========================================
  ? SINGLE-FILE INSTALLER CREATED!
========================================

?? File: ItemManager_Setup_v1.0.0.exe
?? Size: 85.43 MB
?? Location:
   C:\...\NSISInstaller\ItemManager_Setup_v1.0.0.exe

? Confirmed: This is a SINGLE self-contained installer

Installer Features:
  ? Professional NSIS installer
  ? Automatic .NET 8 installation
  ? Desktop & Start Menu shortcuts
  ? Built-in uninstaller
  ? Add/Remove Programs integration
  ? Modern UI with progress bars

========================================
  SINGLE FILE VERIFICATION
========================================

? This is a SINGLE self-contained .exe file!

What's included in this ONE file:
  ? ItemManager application
  ? .NET 8 Desktop Runtime installer
  ? Tesseract OCR data
  ? Documentation files
  ? Installation logic
  ? Uninstaller

Distribution:
  ?? Just distribute this ONE .exe file
  ?? Users double-click to install
  ?? Everything installs automatically

Opening output folder...

========================================
Press any key to close this window...
========================================
```

---

## ?? **What Happens**

### During Build:
1. Builds ItemManager (Release mode)
2. Prepares package folder (temporary)
3. Copies application files
4. Copies documentation
5. Includes .NET 8 installer
6. Generates NSIS script
7. **NSIS compresses everything into ONE .exe**
8. Opens output folder
9. Waits for your confirmation

### After Build:
- Window stays open
- Explorer shows the .exe file
- Press any key to close

---

## ?? **Tips**

### After Building:
```powershell
# The Package folder is temporary
# You can delete it after build:
Remove-Item "NSISInstaller\Package" -Recurse

# The .exe has everything embedded
# Keep only: ItemManager_Setup_v1.0.0.exe
```

### Testing:
```powershell
# Copy ONLY the .exe to test it:
Copy-Item "NSISInstaller\ItemManager_Setup_v1.0.0.exe" "C:\Temp\"

# Run from different location:
cd C:\Temp
.\ItemManager_Setup_v1.0.0.exe

# Should install without needing other files
```

### Troubleshooting:
```powershell
# If NSIS not found:
# Install from: https://nsis.sourceforge.io/
# Or: choco install nsis

# If build fails:
# Check error message in PowerShell window
# (Window stays open now)
```

---

## ?? **Comparison to 7-Zip SFX**

| Feature | 7-Zip SFX | NSIS |
|---------|-----------|------|
| **Single File** | ? Yes | ? Yes |
| **Script Execution** | ? Unreliable | ? Reliable |
| **Uninstaller** | ? No | ? Yes |
| **Add/Remove Programs** | ? No | ? Yes |
| **Professional UI** | ?? Basic | ? Modern |
| **Progress Bars** | ?? Basic | ? Detailed |
| **User Trust** | ?? OK | ? High |
| **Window Stays Open** | ? No | ? Yes |
| **Opens Output Folder** | ? Yes | ? Yes |

**Winner:** NSIS ?

---

## ?? **Next Steps**

1. **Run the script:**
   ```powershell
   .\CreateNSISInstaller.ps1
   ```

2. **Window stays open** - you'll see:
   - Build progress
   - Success confirmation
   - File location
   - Single-file verification
   - Output folder opens

3. **Press any key** when ready to close

4. **Find your installer:**
   ```
   NSISInstaller\ItemManager_Setup_v1.0.0.exe
   ```

5. **Test it:**
   - Copy to clean VM
   - Run installer
   - Verify everything works

6. **Distribute:**
   - Upload the single .exe
   - Share download link
   - Done!

---

## ?? **More Information**

- **Single File Confirmation:** `NSIS_SINGLE_FILE_CONFIRMATION.md`
- **Complete Guide:** `INSTALLER_DEVELOPMENT_WORKING_DOCUMENT.md`
- **Testing Procedures:** `INSTALLER_TESTING_CHECKLIST.md`

---

## ? **Summary**

### Build Command:
```powershell
.\CreateNSISInstaller.ps1
```

### Output:
```
ItemManager_Setup_v1.0.0.exe  ? Single file, ~70-130 MB
```

### What's New:
- ? Window stays open
- ? Clear success message
- ? Single-file verification
- ? Output folder opens automatically
- ? Pause before closing

### Distribution:
```
Just share: ItemManager_Setup_v1.0.0.exe
```

---

**Ready to build!** ??

*Run the script and window will stay open to show you the results.*
