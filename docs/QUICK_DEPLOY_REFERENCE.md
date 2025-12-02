# ?? Quick Deployment Reference Card

## The Problem You're Having

```
? Copied bin\Debug folder ? App crashes
? Right-click crashes
? Can't edit items
```

**WHY:** You're missing the data files!

---

## ? The Fix (3 Steps)

### Step 1: Create Package (On Development Computer)

```powershell
# Run in PowerShell (in project root folder)
.\CreatePackage.ps1
```

**Result:** Creates `ItemManager_Package` folder with everything

### Step 2: Copy Package (To Target Computer)

Copy the entire `ItemManager_Package` folder to target computer
(USB drive, network share, etc.)

### Step 3: Deploy (On Target Computer)

```
1. Extract ItemManager_Package folder
2. Double-click Deploy.bat
3. Done! Run ItemManager.exe
```

---

## ?? What Gets Deployed

### Before (Missing Data):
```
Target Computer:
??? ItemManager.exe ? Crashes!
```

### After (Complete):
```
Target Computer:
??? ItemManager.exe ? Works!
??? C:\Users\<Name>\Pictures\Item manager\
    ??? Inventory.xlsx  ? Your database
    ??? Images\         ? Your images
```

---

## ?? If It Still Crashes

### Quick Check:
```powershell
# Run in PowerShell on target computer
$path = [Environment]::GetFolderPath("MyPictures")
Test-Path "$path\Item manager\Inventory.xlsx"
```

**Should say:** `True`
**If False:** Data not deployed! Run Deploy.bat again

### Check Error Log:
```
C:\Users\<YourName>\Pictures\Item manager\ErrorLog.txt
```

Open this file - it will tell you exactly what's wrong!

---

## ?? Files You Need

### ? Application Files (from bin\Debug):
- ItemManager.exe
- ItemManager.dll
- ClosedXML.dll
- All other .dll files

### ? Data Files (from Pictures\Item manager):
- Inventory.xlsx
- Images\ folder (all subfolders)
- Backups\ folder (optional)

### ? Don't Copy These:
- .pdb files (debugging files)
- .xml files (documentation)
- obj\ folder
- .vs\ folder

---

## ?? One-Line Solution

### On Dev Computer:
```powershell
.\CreatePackage.ps1
```

### On Target Computer:
```batch
Deploy.bat
```

**That's it!** ??

---

## ?? Emergency Manual Deploy

If scripts don't work:

### On Dev Computer:
1. Copy `bin\Debug\net8.0-windows\*` ? USB
2. Copy `C:\Users\vigil\Pictures\Item manager\*` ? USB

### On Target Computer:
1. Paste bin files ? `C:\ItemManager\`
2. Paste data files ? `C:\Users\<YourName>\Pictures\Item manager\`
3. Run ItemManager.exe

---

## ?? Checklist

### Before Copying:
- [ ] App works on dev computer
- [ ] Built successfully (Ctrl+Shift+B)
- [ ] Inventory.xlsx exists in Pictures folder
- [ ] Images folder has images

### After Deploying:
- [ ] ItemManager.exe starts
- [ ] View Items tab shows data
- [ ] Images display
- [ ] Right-click works
- [ ] Can edit items
- [ ] Can delete items

### If Any Fail:
1. Check `ErrorLog.txt` in `Pictures\Item manager\`
2. Verify `Inventory.xlsx` exists
3. Run Deploy.bat again
4. Try running as administrator

---

## ?? Pro Tips

### For Multiple Computers:
Create package once, deploy many times!

### For Updates:
Only need to copy new ItemManager.exe - data stays intact!

### For Backup:
Your data is in `Pictures\Item manager\` - back this up!

### For Portability:
Can't make truly portable (hardcoded paths) but deployment script handles it!

---

## ?? Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| App won't start | Run as administrator |
| Right-click crashes | Check Inventory.xlsx exists |
| Images don't show | Run Deploy.bat again |
| Can't edit | Check ErrorLog.txt |
| "File not found" error | Data not in Pictures folder |

---

## Summary

**Don't copy just bin\Debug!**

**Do this instead:**
1. Run `CreatePackage.ps1` (dev computer)
2. Copy `ItemManager_Package` folder (to target)
3. Run `Deploy.bat` (target computer)
4. Run `ItemManager.exe` ?

**That's the complete deployment!** ??
