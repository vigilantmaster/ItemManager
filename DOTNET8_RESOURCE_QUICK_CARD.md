# ? .NET 8 Resource Setup - Quick Card

## ?? **One-Time Setup**

```powershell
# Download and store .NET 8 installer:
.\SetupDotNet8Resource.ps1
```

**Result:** .NET 8 installer stored in `ItemManager\Resources\Prerequisites\`

---

## ? **What You Get**

### Before Setup:
```
? Must download .NET 8 every time
? Or manually track the file
```

### After Setup:
```
? .NET 8 installer in project resources
? Automatically included in all installers
? Build anywhere, anytime
```

---

## ?? **Building Installers**

### NSIS Installer (Recommended):
```powershell
.\CreateSimpleNSISInstaller.ps1
```

### 7-Zip Installer:
```powershell
.\CreateSingleFileInstaller_Clean.ps1
```

**Both automatically:**
- Find .NET 8 in Resources
- Include it in package
- No prompts needed!

---

## ?? **File Sizes**

```
.NET 8 Installer:    ~56 MB
ItemManager App:     ~15 MB
Tesseract Data:      ~10 MB
-----------------------------------
Total Installer:     ~75 MB
```

---

## ?? **Commands**

### Setup:
```powershell
.\SetupDotNet8Resource.ps1
```

### Check Status:
```powershell
Test-Path "ItemManager\Resources\Prerequisites\windowsdesktop-runtime-*.exe"
```

### Update:
```powershell
.\SetupDotNet8Resource.ps1
# Choose "Yes" to re-download
```

---

## ?? **Tips**

### Do This Once:
```powershell
# After cloning repository:
.\SetupDotNet8Resource.ps1

# Then build installers anytime:
.\CreateSimpleNSISInstaller.ps1
```

### Share With Team:
```bash
# Option 1: Commit to Git
git add ItemManager/Resources/Prerequisites/*.exe
git commit -m "Add .NET 8 installer resource"

# Option 2: Use Git LFS (better for large files)
git lfs track "ItemManager/Resources/Prerequisites/*.exe"
git add .gitattributes
git commit -m "Track .NET installer with LFS"
```

---

## ?? **How It Works**

```
SetupDotNet8Resource.ps1
    ?
Downloads from Microsoft
    ?
Saves to: ItemManager\Resources\Prerequisites\
    ?
Installer scripts check Resources first
    ?
Find it automatically
    ?
Include in package
    ?
Done!
```

---

## ? **Success Indicators**

When running installer script, you should see:

### NSIS:
```
.NET 8 installer found in Resources
  ? .NET 8 installer included (55.79 MB)
```

### 7-Zip:
```
[6/7] Including .NET 8 Desktop Runtime...
  ? Found in Resources: windowsdesktop-runtime-8.0.11-win-x64.exe (55.79 MB)
```

---

## ?? **If Not Found**

If you see:
```
??  .NET 8 installer not found
```

**Solution:**
```powershell
.\SetupDotNet8Resource.ps1
```

---

## ?? **More Info**

See: `DOTNET8_RESOURCE_MANAGEMENT.md` for complete guide

---

**TL;DR:** Run `.\SetupDotNet8Resource.ps1` once, then all installers automatically include .NET 8!
