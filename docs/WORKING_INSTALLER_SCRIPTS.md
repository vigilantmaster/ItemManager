# ? WORKING INSTALLER SCRIPTS - Use These!

## ?? **RECOMMENDED: Use CreateSimpleNSISInstaller.ps1**

### Why This One Works:
- ? **TESTED AND WORKING** - Successfully created installer earlier
- ? Simple, reliable NSIS script
- ? No complex string functions
- ? Professional installer with uninstaller
- ? Automatic .NET 8 detection from Resources

### Command:
```powershell
.\CreateSimpleNSISInstaller.ps1
```

### Output:
```
SimpleNSIS\ItemManager_Setup_v1.0.0.exe (~75 MB)
```

### Features:
- ? Professional wizard UI
- ? Automatic .NET 8 installation
- ? Built-in uninstaller
- ? Desktop & Start Menu shortcuts
- ? Add/Remove Programs integration

---

## ?? **DO NOT USE: CreateNSISInstaller.ps1**

### Why It Fails:
- ? Complex string function (StrContains)
- ? NSIS syntax errors
- ? `Exch` function issues
- ? Overcomplicated for no benefit

### Error You'll See:
```
Error in script "ItemManager.nsi" on line 63 -- aborting creation process
Usage: Exch [$(user_var)] | [stack_item_index]
```

### Solution:
**Don't use this script. Use CreateSimpleNSISInstaller.ps1 instead.**

---

## ?? **Alternative: 7-Zip Installer**

If you don't want to use NSIS:

### Command:
```powershell
.\CreateSingleFileInstaller_Clean.ps1
```

### Output:
```
PortableInstaller\ItemManager_Setup_v1.0.0.exe (~75 MB)
```

### Features:
- ? Single .exe file
- ? Automatic installation
- ? Includes .NET 8
- ? No built-in uninstaller (manual removal)

---

## ?? **Quick Comparison**

| Feature | CreateSimpleNSISInstaller.ps1 | CreateSingleFileInstaller_Clean.ps1 | CreateNSISInstaller.ps1 |
|---------|-------------------------------|-------------------------------------|------------------------|
| **Status** | ? **WORKING** | ? WORKING | ? **BROKEN** |
| **Uninstaller** | ? Yes | ? No | N/A |
| **UI Quality** | ? Professional | ?? Basic | N/A |
| **Add/Remove Programs** | ? Yes | ? No | N/A |
| **Complexity** | ? Simple | ? Simple | ? Overcomplicated |
| **Recommendation** | ? **USE THIS** | ? Fallback | ? **DO NOT USE** |

---

## ?? **Quick Start**

### Step 1: Ensure .NET 8 Resource is Set Up
```powershell
# Check if .NET 8 installer is in Resources:
Test-Path "ItemManager\Resources\Prerequisites\windowsdesktop-runtime-*.exe"

# If False, run:
.\SetupDotNet8Resource.ps1
```

### Step 2: Build NSIS Installer (Recommended)
```powershell
.\CreateSimpleNSISInstaller.ps1
```

### Step 3: Find Your Installer
```
SimpleNSIS\ItemManager_Setup_v1.0.0.exe
```

### Step 4: Test It
- Copy to Desktop or clean VM
- Double-click to install
- Verify everything works
- Test uninstaller from Add/Remove Programs

---

## ?? **What Each Script Does**

### CreateSimpleNSISInstaller.ps1 ?
**Purpose:** Create professional NSIS installer

**Process:**
```
1. Build ItemManager (Release)
2. Copy files to SimpleNSIS\Files\
3. Include .NET 8 from Resources
4. Generate SIMPLE NSIS script (no complex functions)
5. Compile with makensis.exe
6. Output: SimpleNSIS\ItemManager_Setup_v1.0.0.exe
```

**Result:** Professional installer that WORKS

---

### CreateNSISInstaller.ps1 ?
**Purpose:** Create NSIS installer (but fails)

**Problem:**
```
1. Tries to use complex StrContains function
2. NSIS doesn't like the syntax
3. Exch function errors
4. Script aborts
```

**Result:** Build fails, no installer created

---

### CreateSingleFileInstaller_Clean.ps1 ?
**Purpose:** Create 7-Zip SFX installer

**Process:**
```
1. Build ItemManager (Release)
2. Copy files to PortableInstaller\
3. Include .NET 8 from Resources
4. Create 7z archive
5. Combine with SFX module
6. Output: PortableInstaller\ItemManager_Setup_v1.0.0.exe
```

**Result:** Working installer, but no uninstaller

---

## ?? **Fixing the Broken Script**

If you really want CreateNSISInstaller.ps1 to work, the fix is:

### **DON'T FIX IT - USE CreateSimpleNSISInstaller.ps1 INSTEAD**

Why?
- ? CreateSimpleNSISInstaller.ps1 already works perfectly
- ? Does everything CreateNSISInstaller.ps1 tried to do
- ? Simpler, more maintainable
- ? No complex string functions needed

The "simple" version isn't missing features - it's just smarter about implementation.

---

## ?? **Understanding the Error**

### What Went Wrong:
```nsi
; In CreateNSISInstaller.ps1:
Function StrContains
  Exch $STR_NEEDLE      ? NSIS syntax error here
  Exch 1
  Exch $STR_HAYSTACK
  ...
FunctionEnd
```

### Why It Fails:
- NSIS `Exch` has strict syntax requirements
- PowerShell string escaping interferes
- Function is unnecessarily complex
- Simple approach works better

### The Fix:
**Use CreateSimpleNSISInstaller.ps1** - it doesn't need string functions:

```nsi
; In CreateSimpleNSISInstaller.ps1:
FindFirst $0 $1 "Files\Prerequisites\windowsdesktop-runtime-*.exe"
StrCmp $0 "" SkipDotNet    ? Simple, works perfectly
```

---

## ?? **Action Items**

### ? DO:
```powershell
# Use the working script:
.\CreateSimpleNSISInstaller.ps1
```

### ? DON'T:
```powershell
# Don't use the broken script:
.\CreateNSISInstaller.ps1
```

### ?? IF NEEDED:
```powershell
# Use 7-Zip installer instead:
.\CreateSingleFileInstaller_Clean.ps1
```

---

## ?? **Summary**

### Current Situation:
```
CreateNSISInstaller.ps1         ? ? BROKEN (NSIS syntax errors)
CreateSimpleNSISInstaller.ps1   ? ? WORKING (tested, reliable)
CreateSingleFileInstaller_Clean.ps1 ? ? WORKING (no uninstaller)
```

### What You Should Use:
```
PRIMARY: CreateSimpleNSISInstaller.ps1
FALLBACK: CreateSingleFileInstaller_Clean.ps1
IGNORE: CreateNSISInstaller.ps1
```

### Why:
- ? CreateSimpleNSISInstaller.ps1 is simpler
- ? CreateSimpleNSISInstaller.ps1 works perfectly
- ? CreateSimpleNSISInstaller.ps1 does everything you need
- ? CreateNSISInstaller.ps1 is overcomplicated
- ? CreateNSISInstaller.ps1 has NSIS syntax errors
- ? CreateNSISInstaller.ps1 provides no benefit

---

## ?? **Ready to Build**

### Command:
```powershell
.\CreateSimpleNSISInstaller.ps1
```

### Expected Output:
```
Building Simple NSIS Installer...
MSBuild version 17.x.x
  Restore succeeded
  ItemManager succeeded
.NET 8 installer found in Resources
  ? .NET 8 installer included (55.79 MB)
Compiling NSIS installer...
  Processing script file: "installer.nsi"
  Output: "ItemManager_Setup_v1.0.0.exe"
  Total size: 78609274 bytes (73.1%)

SUCCESS! Installer created:
  File: ItemManager_Setup_v1.0.0.exe
  Size: 74.97 MB
  Location: .\SimpleNSIS\ItemManager_Setup_v1.0.0.exe

Press any key to exit...
```

### Result:
? **Professional installer with uninstaller ready to distribute!**

---

**TL;DR:** Use `CreateSimpleNSISInstaller.ps1` - it works. Don't use `CreateNSISInstaller.ps1` - it's broken and unnecessary.
