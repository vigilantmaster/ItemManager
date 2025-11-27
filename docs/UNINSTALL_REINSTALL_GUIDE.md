# ?? UNINSTALL & REINSTALL ITEMMANAGER v1.1.0

## ? NEW INSTALLER BUILT!

**File:** `SimpleNSIS\ItemManager_Setup_v1.1.0.exe`  
**Size:** 74.97 MB  
**Status:** ? Contains all latest code changes

---

## ?? WHY YOU NEED TO REINSTALL:

**Issue:** You installed from an **old installer** that was built **before** we made the code changes.

**What was updated:**
- ? Provider name: "Llama 90B" ? "Llama 11B Vision"
- ? Model path: Old 90B directory ? C:\llama\LlamaModel
- ? All 23 warnings fixed
- ? Version 1.1.0 properly built

**Old installer = Old code = Still shows "90B"**  
**New installer = New code = Shows "11B Vision"** ?

---

## ?? STEP-BY-STEP REINSTALL:

### **Step 1: Uninstall Old Version**

**Method A - Settings (Recommended):**
```
1. Press Windows key
2. Type: "Add or remove programs"
3. Find: "ItemManager"
4. Click: Uninstall
5. Confirm: Yes
```

**Method B - Control Panel:**
```
1. Open Control Panel
2. Programs and Features
3. Find "ItemManager"
4. Click Uninstall
5. Confirm
```

**Method C - Run Uninstaller:**
```
C:\Users\{YourName}\AppData\Local\ItemManager\Uninstall.exe
```

---

### **Step 2: Verify Clean Uninstall**

**Check these locations:**
```powershell
# Program folder (should be gone)
Test-Path "C:\Users\$env:USERNAME\AppData\Local\ItemManager"
# Should return: False

# Registry entry (should be gone)
Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" -ErrorAction SilentlyContinue
# Should return: Nothing
```

**If still exists:**
```powershell
# Manual cleanup
Remove-Item "C:\Users\$env:USERNAME\AppData\Local\ItemManager" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" -Force -ErrorAction SilentlyContinue
```

---

### **Step 3: Install NEW Version**

**Run the new installer:**
```
Location: .\SimpleNSIS\ItemManager_Setup_v1.1.0.exe
Action: Double-click
```

**Installer will:**
1. ? Check for .NET 8 (install if needed)
2. ? Install ItemManager with NEW code
3. ? Create shortcuts
4. ? Register in Windows

**Click through:**
```
Welcome ? Next
Choose directory ? Next
Installing ? Wait
Complete ? Finish
```

---

### **Step 4: Verify Installation**

**Check version:**
```
1. Open ItemManager
2. Go to Help tab
3. Check version: Should show "1.1.0"
```

**Check OCR dropdown:**
```
1. Look at OCR provider dropdown
2. Should show: "Llama 11B Vision - Available"
3. NOT: "Llama 90B"
```

**Test functionality:**
```
1. Load an image
2. Try Llama OCR scan
3. Should work correctly
```

---

## ? QUICK COMMANDS:

**Uninstall:**
```powershell
# Via uninstaller
& "$env:LOCALAPPDATA\ItemManager\Uninstall.exe"

# Manual cleanup (if needed)
Remove-Item "$env:LOCALAPPDATA\ItemManager" -Recurse -Force
```

**Install:**
```powershell
# From project directory
Start-Process ".\SimpleNSIS\ItemManager_Setup_v1.1.0.exe"
```

**Verify:**
```powershell
# Check installed
Test-Path "$env:LOCALAPPDATA\ItemManager\ItemManager.exe"

# Check version
(Get-Item "$env:LOCALAPPDATA\ItemManager\ItemManager.exe").VersionInfo.FileVersion
# Should show: 1.1.0.0
```

---

## ?? WHAT TO EXPECT AFTER REINSTALL:

### **Before (Old Installer):**
```
Dropdown: "Llama 90B - Available"
Version: 1.0.0 (or old 1.1.0 build)
Path: C:\llama\Llama-3.2-90B-Vision-Instruct
Warnings: 23 warnings
```

### **After (New Installer):**
```
Dropdown: "Llama 11B Vision - Available" ?
Version: 1.1.0
Path: C:\llama\LlamaModel ?
Warnings: 0 warnings ?
```

---

## ?? TROUBLESHOOTING:

### **Still Shows "90B" After Reinstall:**

**Check if old DLL cached:**
```powershell
# Delete cached files
Remove-Item "$env:LOCALAPPDATA\ItemManager\*.dll" -Force
Remove-Item "$env:LOCALAPPDATA\ItemManager\*.exe" -Force

# Reinstall
Start-Process ".\SimpleNSIS\ItemManager_Setup_v1.1.0.exe"
```

**Verify installer is new:**
```powershell
# Check installer timestamp
(Get-Item ".\SimpleNSIS\ItemManager_Setup_v1.1.0.exe").LastWriteTime
# Should be recent (today)
```

**Check what's inside installed app:**
```powershell
# After installing, check DLL version
(Get-Item "$env:LOCALAPPDATA\ItemManager\ItemManager.dll").VersionInfo.FileVersion
# Should be: 1.1.0.0
```

---

### **Uninstaller Not Found:**

**Manual uninstall:**
```powershell
# Remove folder
Remove-Item "$env:LOCALAPPDATA\ItemManager" -Recurse -Force

# Remove registry
Remove-Item "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ItemManager" -Force

# Remove Start Menu shortcut
Remove-Item "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\ItemManager.lnk" -Force
```

---

### **Installer Won't Run:**

**Check:**
1. Antivirus blocking it?
2. Run as administrator?
3. .NET 8 already installed?
4. Disk space available?

**Force reinstall:**
```powershell
# Uninstall first
& "$env:LOCALAPPDATA\ItemManager\Uninstall.exe"

# Wait for completion
Start-Sleep -Seconds 5

# Install new
Start-Process ".\SimpleNSIS\ItemManager_Setup_v1.1.0.exe" -Wait
```

---

## ? VERIFICATION CHECKLIST:

After reinstall, verify:

- [ ] Old version uninstalled completely
- [ ] New installer used (check file date)
- [ ] Installation completed successfully
- [ ] Version shows 1.1.0 in Help tab
- [ ] Dropdown shows "Llama 11B Vision"
- [ ] OCR functionality works
- [ ] No "90B" anywhere in UI

---

## ?? FILE LOCATIONS:

**Old Installer (Don't use):**
```
Any ItemManager_Setup_v1.0.0.exe
Any old ItemManager_Setup_v1.1.0.exe from before today
```

**New Installer (Use this):**
```
.\SimpleNSIS\ItemManager_Setup_v1.1.0.exe
Created: November 26, 2025
Size: 74.97 MB
```

**Installed Location:**
```
C:\Users\{YourName}\AppData\Local\ItemManager\
```

---

## ?? QUICK START:

```powershell
# 1. Uninstall
& "$env:LOCALAPPDATA\ItemManager\Uninstall.exe"

# 2. Wait
Start-Sleep -Seconds 5

# 3. Install NEW version
Start-Process ".\SimpleNSIS\ItemManager_Setup_v1.1.0.exe"

# 4. Run and verify
Start-Process "$env:LOCALAPPDATA\ItemManager\ItemManager.exe"
```

---

## ?? SUCCESS INDICATORS:

**You'll know it worked when:**
1. ? Uninstall completes (ItemManager folder gone)
2. ? New install completes successfully
3. ? Version shows 1.1.0
4. ? Dropdown shows "Llama 11B Vision"
5. ? No "90B" text anywhere
6. ? OCR works correctly

---

**The new installer is ready in:** `.\SimpleNSIS\ItemManager_Setup_v1.1.0.exe`

**Just uninstall the old version and install this new one!** ??

**Created:** November 26, 2025  
**Installer:** ItemManager_Setup_v1.1.0.exe  
**Size:** 74.97 MB  
**Status:** ? Ready to install
