# ?? .NET 8 Installer Resource Management

## ? **SOLUTION: Store .NET 8 Installer in Project Resources**

Instead of repeatedly downloading or manually tracking the .NET 8 installer, it's now stored as a project resource - just like the icon file!

---

## ?? **Benefits**

### Before (Old Way):
```
? Download .NET 8 installer every time
? Keep it somewhere on your computer
? Remember where you saved it
? Manually copy to installer scripts
? Risk losing or outdating the file
```

### After (New Way):
```
? Download once, use forever
? Stored in project: ItemManager\Resources\Prerequisites\
? Version controlled (in Git if you want)
? Automatically included in all installers
? Build anywhere, anytime - no re-download needed
```

---

## ?? **Quick Setup (One-Time)**

### Step 1: Download and Store .NET 8
```powershell
.\SetupDotNet8Resource.ps1
```

**What it does:**
- Downloads .NET 8 Desktop Runtime (~55 MB)
- Stores in `ItemManager\Resources\Prerequisites\`
- Verifies file integrity
- Ready to use!

### Step 2: Build Your Installer
```powershell
# NSIS Installer:
.\CreateSimpleNSISInstaller.ps1

# OR 7-Zip Installer:
.\CreateSingleFileInstaller_Clean.ps1
```

**What happens:**
- Script checks `ItemManager\Resources\Prerequisites\` first
- Finds .NET 8 installer automatically
- Includes it in the package
- Done!

---

## ?? **File Structure**

### Where Things Are Stored:

```
ItemManager/
??? ItemManager/
?   ??? Resources/
?       ??? museum.ico                          ? Icon (already there)
?       ??? Strings.resx                        ? Strings (already there)
?       ??? Prerequisites/                      ? NEW!
?           ??? windowsdesktop-runtime-8.0.11-win-x64.exe  (~55 MB)
?
??? SetupDotNet8Resource.ps1                    ? Download script
??? CreateSimpleNSISInstaller.ps1               ? NSIS builder (updated)
??? CreateSingleFileInstaller_Clean.ps1         ? 7-Zip builder (updated)
```

### Why `Resources/Prerequisites/`?
- ? Organized with other project resources
- ? Clear purpose (prerequisites for installation)
- ? Easy to find and manage
- ? Can be version controlled
- ? Consistent location across machines

---

## ?? **How It Works**

### SetupDotNet8Resource.ps1

**Purpose:** Download and store .NET 8 installer

**Process:**
```powershell
# 1. Check if already downloaded
if (Test-Path "ItemManager\Resources\Prerequisites\windowsdesktop-runtime-*.exe") {
    # Already have it - ask if want to re-download
}

# 2. Download from Microsoft
$url = "https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe"
Invoke-WebRequest -Uri $url -OutFile $resourcesPath

# 3. Verify download
if (FileSize > 40 MB) {
    # Good - it's a complete file
    # Show success message
}

# 4. Done - stored in Resources
```

**Run Once:** Download stays in project forever

---

### Updated Installer Scripts

#### CreateSimpleNSISInstaller.ps1
```powershell
# Check in Resources first (preferred location)
$resourceDotnet = Get-ChildItem -Path "ItemManager\Resources\Prerequisites" 
    -Filter "windowsdesktop-runtime-8.0*.exe"

if ($resourceDotnet) {
    # Found it! Use it.
    Copy-Item $resourceDotnet -Destination "$outputPath\Files\Prerequisites\"
} else {
    # Not found - show message
    Write-Host "Run: .\SetupDotNet8Resource.ps1 to download it"
}
```

#### CreateSingleFileInstaller_Clean.ps1
```powershell
# Check Resources directory first
$dotnetInstaller = Get-ChildItem -Path "ItemManager\Resources\Prerequisites"
    -Filter "windowsdesktop-runtime-8.0*.exe"

if ($dotnetInstaller) {
    # Found it! Include it.
    Copy-Item $dotnetInstaller -Destination "$packagePath\Prerequisites\"
} else {
    # Offer to download now or show setup instructions
}
```

---

## ?? **Comparison**

| Aspect | Old Way | New Way |
|--------|---------|---------|
| **Download** | Every time or manually | Once, then never again |
| **Storage** | Random location | `ItemManager\Resources\Prerequisites\` |
| **Access** | Hunt for file | Automatic - scripts find it |
| **Sharing** | Email file or re-download | Clone repo, it's there |
| **Updates** | Find and replace | Run setup script again |
| **Consistency** | Different versions possible | One version, everywhere |

---

## ?? **Usage Scenarios**

### Scenario 1: First Time Setup
```powershell
# 1. Clone repository
git clone https://github.com/vigilantmaster/ItemManager

# 2. Download .NET 8 installer (one-time)
.\SetupDotNet8Resource.ps1

# 3. Build installer
.\CreateSimpleNSISInstaller.ps1

# 4. Done! .NET 8 included automatically
```

### Scenario 2: New Machine
```powershell
# 1. Clone repository
git clone https://github.com/vigilantmaster/ItemManager

# 2. .NET 8 installer already in Resources (if committed)
#    OR run: .\SetupDotNet8Resource.ps1

# 3. Build installer
.\CreateSimpleNSISInstaller.ps1

# 4. Works immediately!
```

### Scenario 3: Update .NET 8 Version
```powershell
# When Microsoft releases .NET 8.0.12:

# 1. Run setup script
.\SetupDotNet8Resource.ps1
#    ? Asks to re-download
#    ? Downloads new version
#    ? Replaces old version

# 2. Build installer
.\CreateSimpleNSISInstaller.ps1
#    ? Automatically uses new version

# 3. Done!
```

---

## ?? **Advanced: Version Control**

### Should You Commit the .NET 8 Installer to Git?

#### Option A: Commit It ?
```gitignore
# In .gitignore, DON'T exclude it:
# (no exclusion = it gets committed)
```

**Pros:**
- ? Clone repo = instant complete setup
- ? No separate download needed
- ? Guaranteed same version everywhere
- ? Offline building possible

**Cons:**
- ? Large file in repo (~55 MB)
- ? Slower clone times
- ? Uses GitHub storage

**Best for:** 
- Small teams
- Want everything in one place
- Consistent environment critical

#### Option B: Exclude It (Use Git LFS) ??
```gitignore
# In .gitignore:
ItemManager/Resources/Prerequisites/*.exe
```

**Pros:**
- ? Smaller repo size
- ? Faster clone times

**Cons:**
- ? Must run SetupDotNet8Resource.ps1 after clone
- ? Extra setup step

**Best for:**
- Large teams
- Public repositories
- Bandwidth concerns

#### Option C: Use Git LFS ?? (Recommended)
```bash
# Track large files with Git LFS
git lfs track "ItemManager/Resources/Prerequisites/*.exe"

# Commit .gitattributes
git add .gitattributes
git commit -m "Track .NET installer with Git LFS"
```

**Pros:**
- ? File in repo (but efficiently)
- ? Fast cloning
- ? Automatic download when needed
- ? Best of both worlds

**Best for:**
- Most projects
- Professional setup
- Team environments

---

## ?? **Troubleshooting**

### Problem: "File not found" when building
```powershell
# Check if file exists:
Test-Path "ItemManager\Resources\Prerequisites\windowsdesktop-runtime-8.0*.exe"

# If False:
.\SetupDotNet8Resource.ps1
```

### Problem: "Download failed"
```powershell
# Manual download:
# 1. Go to: https://dotnet.microsoft.com/download/dotnet/8.0
# 2. Download: "Desktop Runtime" ? "x64" (Windows)
# 3. Save to: ItemManager\Resources\Prerequisites\
```

### Problem: "File too small" error
```powershell
# The download was corrupted
# Solution:
Remove-Item "ItemManager\Resources\Prerequisites\windowsdesktop-runtime-*.exe"
.\SetupDotNet8Resource.ps1
```

### Problem: "Wrong version included"
```powershell
# Check what's there:
Get-ChildItem "ItemManager\Resources\Prerequisites\"

# Update to latest:
.\SetupDotNet8Resource.ps1
# ? Choose "Yes" to re-download
```

---

## ?? **Quick Commands**

### Setup (One-Time):
```powershell
.\SetupDotNet8Resource.ps1
```

### Check Status:
```powershell
Get-ChildItem "ItemManager\Resources\Prerequisites\" | 
    Select-Object Name, @{Name="SizeMB";Expression={[math]::Round($_.Length/1MB,2)}}
```

### Update:
```powershell
.\SetupDotNet8Resource.ps1
# Choose "Yes" when asked to re-download
```

### Manual Placement:
```powershell
# If you already have it downloaded:
Copy-Item "C:\Downloads\windowsdesktop-runtime-8.0.11-win-x64.exe" `
    -Destination "ItemManager\Resources\Prerequisites\"
```

---

## ? **Summary**

### What Changed:
- ? Created `SetupDotNet8Resource.ps1` - One-time download script
- ? Added `ItemManager\Resources\Prerequisites\` - Storage location
- ? Updated `CreateSimpleNSISInstaller.ps1` - Auto-detects Resources
- ? Updated `CreateSingleFileInstaller_Clean.ps1` - Auto-detects Resources
- ? Updated `ItemManager.csproj` - Includes in build output

### Benefits:
- ? Download once, use forever
- ? Automatic inclusion in installers
- ? No manual file management
- ? Consistent across all builds
- ? Professional workflow

### Next Steps:
```powershell
# 1. Download .NET 8 installer:
.\SetupDotNet8Resource.ps1

# 2. Build your installer:
.\CreateSimpleNSISInstaller.ps1
# OR
.\CreateSingleFileInstaller_Clean.ps1

# 3. Done! .NET 8 included automatically.
```

---

## ?? **Best Practices**

### Do's:
- ? Run `SetupDotNet8Resource.ps1` once per machine
- ? Keep installer updated (re-run setup script periodically)
- ? Use Git LFS if committing to version control
- ? Verify file size (~55 MB) after download

### Don'ts:
- ? Don't manually edit files in `Resources/Prerequisites/`
- ? Don't delete and expect scripts to auto-download (they won't without setup script)
- ? Don't commit large files without Git LFS to public repos
- ? Don't mix versions (one installer per Resources folder)

---

## ?? **Related Documentation**

- **NSIS Installer:** `NSIS_QUICK_START.md`
- **7-Zip Installer:** `SINGLE_FILE_INSTALLER_QUICK_REFERENCE.md`
- **Installer Comparison:** `INSTALLER_BUILDER_STATUS.md`
- **Troubleshooting:** `NSIS_NOT_FOUND_FIX.md`

---

**The .NET 8 installer is now a project resource, just like the icon!** ??

*Download once with `SetupDotNet8Resource.ps1`, then build installers anytime without re-downloading.*
