# ?? QUICK START: Portable Installer

## ? **WHAT YOU HAVE NOW:**

Two new files that solve your problem:

1. **`CreatePortableInstaller.ps1`** - Run on YOUR computer
2. **`Install.bat`** - Included in package for target computer

---

## ?? **3-STEP PROCESS:**

### **STEP 1: On Your Development Computer**
```powershell
.\CreatePortableInstaller.ps1
```
**Output:** `C:\Temp\ItemManager_Portable_Installer\` folder

**Optional:** Say "Y" when asked about ZIP file

---

### **STEP 2: Copy to Target Computer**

**Option A - Copy Folder:**
```
Copy entire folder: ItemManager_Portable_Installer\
To: USB drive, network, or target computer
```

**Option B - Use ZIP (Easier):**
```
Copy: ItemManager_Portable.zip
To: Target computer
Extract it
```

---

### **STEP 3: On Target Computer**
```
Right-click Install.bat
?
Select "Run as Administrator"
?
Follow prompts
?
Done! ?
```

---

## ?? **KEY FEATURES:**

? **Automatic .NET Installation**
   - Installer detects if .NET 8 is missing
   - Offers to download and install it automatically
   - No manual downloads needed!

? **Professional Installation**
   - Installs to Program Files
   - Creates desktop shortcut
   - Creates Start Menu shortcut
   - Sets up data folders
   - Creates uninstaller

? **Portable Option**
   - Can also run Run_Portable.bat
   - No installation needed
   - Perfect for USB drives

---

## ?? **WHAT GETS CREATED:**

```
ItemManager_Portable_Installer\
??? Install.bat          ? Run this as Admin
??? Run_Portable.bat     ? Or run this (no install)
??? README.txt
??? App\                 ? All application files
?   ??? ItemManager.exe
?   ??? All DLLs
?   ??? runtimes\        ? Native DLLs
??? Data\                ? Your data
    ??? Inventory.xlsx
    ??? Images\
```

**Size:** ~70-200 MB (depending on your data)
**ZIP Size:** ~40-100 MB (compressed)

---

## ? **SUPER QUICK VERSION:**

```powershell
# On dev computer
.\CreatePortableInstaller.ps1

# Copy to target computer (the whole folder or ZIP)

# On target computer
Right-click Install.bat ? Run as Administrator
```

**That's it!** ??

---

## ?? **TWO WAYS TO RUN:**

### **Method 1: Install** (Recommended)
```
Install.bat ? Permanent installation
Result: Desktop icon, Start Menu entry
```

### **Method 2: Portable**
```
Run_Portable.bat ? Temporary/USB use
Result: Runs directly, no traces
```

---

## ?? **WHAT THE INSTALLER DOES:**

```
[1/5] Check Windows version ?
[2/5] Check .NET Runtime ?
      ? If missing: Download and install automatically!
[3/5] Copy application files ?
[4/5] Create data folders ?
[5/5] Create shortcuts ?

Installation Complete!
Launch ItemManager? (Y/N)
```

---

## ?? **TROUBLESHOOTING:**

**Problem:** "Need Administrator privileges"
**Solution:** Right-click Install.bat ? "Run as Administrator"

**Problem:** ".NET not installed"
**Solution:** Let installer download it (choose Option 1)

**Problem:** Want to uninstall
**Solution:** Run Uninstall.bat in C:\Program Files\ItemManager\

---

## ? **READY TO GO!**

Just run:
```powershell
.\CreatePortableInstaller.ps1
```

Then copy the result to the other computer and run `Install.bat`!

**You now have a professional, easy-to-use installer!** ??
