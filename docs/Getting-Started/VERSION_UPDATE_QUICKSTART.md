# Quick Version Update Guide

## ?? How to Update Version (3 Simple Steps)

### Step 1: Edit Directory.Build.props
Open `Directory.Build.props` in the root directory and update:
```xml
<AppVersion>1.5.0</AppVersion>
<AppVersionMajor>1</AppVersionMajor>
<AppVersionMinor>5</AppVersionMinor>
<AppVersionPatch>0</AppVersionPatch>
```

### Step 2: Update CHANGELOG.md
Add a new section for your version:
```markdown
## [1.5.0] - 2025-XX-XX

### Added
- New feature description

### Fixed
- Bug fix description
```

### Step 3: Build and Test
```powershell
# Clean build
dotnet clean
dotnet build -c Release

# Test version reading
[xml]$props = Get-Content ".\Directory.Build.props"
$props.Project.PropertyGroup.AppVersion

# Create installer
.\Installers\App\CreateInstallerWithoutOCR.ps1
```

## ? What Updates Automatically

When you change the version in `Directory.Build.props`, these update automatically:

- ? Assembly version in DLL/EXE
- ? File version in DLL/EXE  
- ? Product version displayed in Properties
- ? Version shown in application UI
- ? Installer filename (`ItemManager_NoOCR_v1.5.0.exe`)
- ? Registry DisplayVersion
- ? Installer console output messages

## ?? What You DON'T Need to Update

You no longer need to manually update:
- ? ItemManager.csproj (inherits from Directory.Build.props)
- ? CreateInstallerWithoutOCR.ps1 (reads dynamically)
- ? CreateAppInstaller.ps1 (reads dynamically)
- ? Any assembly attributes (generated automatically)

## ?? Quick Verification

Check that version propagated correctly:
```powershell
# 1. Check build props
[xml]$props = Get-Content ".\Directory.Build.props"
$props.Project.PropertyGroup.AppVersion

# 2. Check assembly (after building)
$dll = "ItemManager\bin\Release\net8.0-windows\ItemManager.dll"
[System.Reflection.Assembly]::LoadFile((Resolve-Path $dll).Path).GetName().Version

# 3. Check installer (after running script)
Get-ChildItem "Installers\App\ItemManager_*.exe" | Select-Object Name
```

All three should show the same version!

## ?? Full Documentation
- `docs/CENTRALIZED_VERSION_MANAGEMENT.md` - Complete guide
- `docs/CENTRALIZED_VERSION_IMPLEMENTATION.md` - Technical details
