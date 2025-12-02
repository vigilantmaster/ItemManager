# ?? PORTABLE INSTALLER - COMPLETE SOLUTION

## ? **WHAT YOU ASKED FOR:**
> "I want a folder or exe I can copy over to the other computer and run to install it on there"

## ?? **WHAT I CREATED:**

A **complete, self-contained portable installer** that you can copy to any computer and run!

---

## ?? **HOW TO USE (3 SIMPLE STEPS):**

### **On YOUR Computer (Development):**

```powershell
# Run this script once
.\CreatePortableInstaller.ps1
```

**This creates:** `C:\Temp\ItemManager_Portable_Installer\`

**Optional:** Create a ZIP file (script will ask) ? `ItemManager_Portable.zip`

---

### **Copy to Target Computer:**

**Option A:** Copy the folder
```
Copy: C:\Temp\ItemManager_Portable_Installer\
To: USB drive, network share, or target computer
```

**Option B:** Copy the ZIP file (easier)
```
Copy: C:\Temp\ItemManager_Portable.zip
To: Target computer
Extract: Right-click ? Extract All
```

---

### **On Target Computer:**

**METHOD 1: Full Installation (Recommended)**
```
1. Right-click Install.bat
2. Select "Run as Administrator"
3. Follow prompts
4. Done! ?
```

**METHOD 2: Portable Mode (No Installation)**
```
1. Double-click Run_Portable.bat
2. App runs immediately
3. No installation needed!
```

---

## ?? **PACKAGE STRUCTURE:**

```
ItemManager_Portable_Installer\
?
??? Install.bat                    ? RUN THIS AS ADMIN
??? Run_Portable.bat               ? OR RUN THIS (NO INSTALL)
??? README.txt                     ? Instructions
??? PACKAGE_INFO.txt               ? Package details
?
??? App\                           Application files
?   ??? ItemManager.exe            Main program
?   ??? *.dll                      All dependencies
?   ??? runtimes\                  Native DLLs
?       ??? win-x64\native\
?           ??? tesseract50.dll
?           ??? leptonica-1.82.0.dll
?
??? Data\                          Your data (optional)
    ??? Inventory.xlsx             Your inventory
    ??? Images\                    Product images
    ??? tessdata\                  OCR language data
```

---

## ?? **WHAT THE INSTALLER DOES:**

### **Automatic Features:**

1. **Checks Windows Version**
   - Verifies Windows 10/11

2. **Checks .NET Runtime**
   - Detects if .NET 8 Desktop Runtime is installed
   - If missing:
     - ? **Offers to download and install automatically!**
     - ? Downloads official Microsoft installer
     - ? Installs silently
     - ? No user action needed!

3. **Installs Application**
   - Copies to: `C:\Program Files\ItemManager\`
   - Creates data folder: `C:\Users\[Name]\Pictures\Item manager\`
   - Copies your inventory data
   - Copies images

4. **Creates Shortcuts**
   - Desktop shortcut
   - Start Menu shortcut

5. **Creates Uninstaller**
   - `C:\Program Files\ItemManager\Uninstall.bat`

---

## ?? **TWO INSTALLATION METHODS:**

### **Method 1: Full Installation**

**Best for:** Permanent installation on a computer

**What it does:**
- ? Installs to Program Files
- ? Creates shortcuts
- ? Creates uninstaller
- ? Auto-downloads .NET if needed
- ? Runs like a professional app

**How to:**
```
Right-click Install.bat ? Run as Administrator
```

---

### **Method 2: Portable Mode**

**Best for:** Running from USB, temporary use, or testing

**What it does:**
- ? No installation required
- ? Runs directly from folder
- ? Data stored locally
- ? Can run from USB drive
- ? Leaves no traces

**How to:**
```
Double-click Run_Portable.bat
```

**Note:** Still needs .NET 8 Runtime on the computer!

---

## ?? **INSTALLER FEATURES:**

### **Smart .NET Detection:**

```
Checking .NET Runtime...

[Option 1] Download and install automatically (RECOMMENDED)
[Option 2] Download manually and install
[Option 3] Continue without .NET (app will not work)
```

- **Option 1:** Installer downloads and installs .NET 8 for you!
- **Option 2:** Opens browser to download page
- **Option 3:** Skip (not recommended)

### **User-Friendly Prompts:**

```
Application will be installed to:
C:\Program Files\ItemManager

Data will be stored in:
C:\Users\YourName\Pictures\Item manager

Continue with installation? (Y/N):
```

### **Progress Indicators:**

```
[1/5] Checking system requirements...
[2/5] Checking .NET Runtime...
[3/5] Installing ItemManager application...
[4/5] Setting up data directories...
[5/5] Creating shortcuts...

Installation Complete!
```

---

## ? **WHAT'S INCLUDED:**

| Component | Description | Size |
|-----------|-------------|------|
| **Application** | ItemManager.exe + all DLLs | ~50 MB |
| **Native DLLs** | Tesseract OCR components | ~15 MB |
| **Your Data** | Inventory + Images (if available) | Varies |
| **Installer** | Automatic installation script | < 1 MB |
| **Documentation** | README, guides | < 1 MB |

**Total Package:** ~70-200 MB (depending on data)

---

## ?? **ADVANTAGES:**

### **Over Manual Copying:**
- ? **Automatic .NET installation** - no manual downloads!
- ? **Proper file placement** - installs to correct locations
- ? **Shortcuts created** - easy access from desktop/start menu
- ? **Data setup** - creates all necessary folders
- ? **Uninstaller included** - clean removal if needed

### **Over Traditional Installers:**
- ? **No external installer needed** - just a batch file!
- ? **Works offline** - no internet required (except for .NET download)
- ? **Portable option** - can run without installation
- ? **Single folder** - easy to copy and distribute
- ? **ZIP option** - easy to email or share

---

## ?? **COMPARISON:**

| Feature | Manual Copy | This Installer | Traditional Installer |
|---------|-------------|----------------|----------------------|
| Easy to use | ? | ? | ? |
| Auto .NET install | ? | ? | ? |
| Shortcuts | ? | ? | ? |
| Uninstaller | ? | ? | ? |
| Portable mode | ? | ? | ? |
| No tools needed | ? | ? | ? |
| Single file | ? | ? (ZIP) | ? |

---

## ?? **TROUBLESHOOTING:**

### **"This installer needs Administrator privileges"**
**Solution:**
```
Right-click Install.bat ? "Run as Administrator"
```

### **".NET 8 Desktop Runtime is NOT installed"**
**Solution:**
```
Let the installer download it automatically (Option 1)
Or download manually from: https://dotnet.microsoft.com/download/dotnet/8.0
```

### **"Failed to copy application files"**
**Solution:**
```
1. Check if you have Admin rights
2. Check if antivirus is blocking
3. Try copying to a different location
4. Use portable mode instead
```

### **App won't start after installation**
**Solution:**
```
1. Verify .NET is installed: dotnet --list-runtimes
2. Check Windows Event Viewer for errors
3. Try running as Administrator
4. Check error log: Pictures\Item manager\ErrorLog.txt
```

---

## ?? **WHAT YOU GET:**

### **After Running CreatePortableInstaller.ps1:**

```
? Complete portable installer package
? Automatic .NET Runtime installer
? Full installation option
? Portable run option
? All dependencies included
? Your data packaged
? Professional documentation
? Optional ZIP file for easy transfer
```

### **Package Size:**
- Without data: ~65 MB
- With small data: ~100 MB
- With lots of images: ~200+ MB
- ZIP compressed: ~40-50% smaller

---

## ?? **QUICK START:**

**On Development Computer:**
```powershell
cd C:\Users\vigil\OneDrive\Projects\ItemManager
.\CreatePortableInstaller.ps1
# Choose Y when asked about ZIP
```

**Transfer:**
```
Copy ItemManager_Portable.zip to target computer
Extract it
```

**On Target Computer:**
```
Right-click Install.bat ? Run as Administrator
Follow prompts
Done! ?
```

---

## ?? **FILES CREATED:**

| File | Purpose |
|------|---------|
| `CreatePortableInstaller.ps1` | Creates the package on dev computer |
| `Install.bat` | Installer for target computer |
| `Run_Portable.bat` | Portable launcher (no install) |
| `README.txt` | User instructions |
| `PACKAGE_INFO.txt` | Package details |
| `Uninstall.bat` | Created during installation |

---

## ?? **USE CASES:**

### **Scenario 1: Install on Friend's Computer**
```
1. Run CreatePortableInstaller.ps1
2. Create ZIP file
3. Email or USB to friend
4. Friend extracts and runs Install.bat
5. Done in 5 minutes!
```

### **Scenario 2: Portable USB Version**
```
1. Run CreatePortableInstaller.ps1
2. Copy folder to USB drive
3. Run Run_Portable.bat from USB on any computer
4. No installation needed!
```

### **Scenario 3: Multiple Computers**
```
1. Create package once
2. Copy to all computers
3. Each computer runs Install.bat
4. All get same version!
```

---

## ? **SUMMARY:**

**What you wanted:**
> A folder or exe to copy and run

**What you got:**
- ? **Single folder** you can copy anywhere
- ? **One-click installer** (Install.bat)
- ? **Portable mode** (Run_Portable.bat)
- ? **Automatic .NET setup**
- ? **Professional installation**
- ? **Complete documentation**
- ? **Easy to distribute** (ZIP option)

**Result:** 
The **easiest possible way** to deploy your app to another computer! ??

---

**Run `CreatePortableInstaller.ps1` now and you'll have everything ready!** ??
