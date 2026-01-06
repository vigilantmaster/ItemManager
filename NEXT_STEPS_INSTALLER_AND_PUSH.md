# Next Steps - Create Installer and Push

## Step 1: Create Installer (Run in PowerShell)

```powershell
cd C:\Users\vigil\OneDrive\Projects\ItemManager
.\Installers\App\CreateSimpleNSISInstaller.ps1
```

**Expected Output:**
- Build successful
- Installer created: `SimpleNSIS\ItemManager_Setup_v1.6.1.exe`
- Explorer opens showing the installer
- File size: ~50-60 MB

## Step 2: Git Commit and Push

You can copy-paste this entire block:

```sh
git add .
git commit -m "Release v1.6.1: Fix Gemini API, Find Value crop, Add automatic updates

Bug Fixes:
- Fixed Gemini API endpoint (v1beta ? v1, gemini-1.5-flash ? gemini-2.5-flash)
- Fixed Find Value crop calculation (Image.ActualWidth + Canvas resize)
- Added Canvas resize after crop to maintain coordinate system
- Added webcam live feed protection
- Enhanced debug logging for troubleshooting

New Features:
- Added automatic update system (UpdateChecker.cs)
- Checks GitHub Releases API for new versions
- Downloads and installs updates automatically
- Works with private repos using GitHub PAT
- Configurable update check on startup
- One-click update installation

Version Updates:
- Updated version to 1.6.1
- Updated installer script
- Added update-related settings

Files Modified:
- ItemManager\GeminiHelper.cs
- ItemManager\MainWindow.FindValue.cs
- ItemManager\MainWindow.xaml.cs
- ItemManager\Properties\Settings.settings
- Directory.Build.props
- Installers\App\CreateSimpleNSISInstaller.ps1

Files Added:
- ItemManager\UpdateChecker.cs
- Complete documentation suite"

git push origin feature/gemini-value-search
```

## Step 3: Create GitHub Release

1. **Go to:** https://github.com/vigilantmaster/ItemManager/releases/new

2. **Fill in:**
   - **Tag:** `v1.6.1`
   - **Release title:** `ItemManager v1.6.1 - Bug Fix Release + Automatic Updates`
   - **Description:** (see below)

3. **Upload:** `SimpleNSIS\ItemManager_Setup_v1.6.1.exe`

4. **Click:** "Publish release"

### Release Description (Copy-Paste):

```markdown
# ItemManager v1.6.1 - Bug Fix Release + Automatic Updates

## ?? Bug Fixes

### Gemini API Integration
- **Fixed API endpoint error** - Updated from `v1beta` to `v1`
- **Updated model** - Now uses `gemini-2.5-flash` for better performance
- Resolves "404 model not found" errors
- Better accuracy for product value estimation

### Find Value Tab - Image Cropping
- **Fixed crop calculation** - Now uses Image.ActualWidth for accurate scaling
- **Added Canvas resize** - Maintains correct coordinate system after each crop
- **Fixed second crop issue** - No more "sides cut off" problem
- **Added webcam protection** - Prevents cropping of live webcam feed
- **Enhanced debug logging** - Better diagnostics for crop operations

## ? New Features

### Automatic Update System
- ? **Checks for updates on startup** (configurable)
- ? **Downloads new versions** automatically
- ? **One-click installation** from notification
- ? **Works with private repos** using GitHub PAT
- ? **Secure** - Token encrypted in user settings

**How it works:**
1. App checks GitHub Releases on startup
2. Notifies you if newer version available
3. Click "Yes" to download and install
4. Done! ?

## ?? Installation

**Download:** `ItemManager_Setup_v1.6.1.exe` (below)

**Requirements:**
- Windows 10/11
- .NET 8 Desktop Runtime (installer includes it)

**Upgrade from 1.6.0:**
- Direct upgrade - no data loss
- Settings preserved
- Automatic update system enabled

## ?? Technical Changes

### Files Modified
- `ItemManager\GeminiHelper.cs` - Gemini 2.5 Flash API
- `ItemManager\MainWindow.FindValue.cs` - Crop fixes
- `ItemManager\MainWindow.xaml.cs` - Update check integration
- `ItemManager\Properties\Settings.settings` - Update settings
- `Directory.Build.props` - Version 1.6.1

### Files Added
- `ItemManager\UpdateChecker.cs` - Automatic update logic
- Complete documentation suite

## ?? Documentation

- [Automatic Update System](AUTOMATIC_UPDATE_SYSTEM.md)
- [Quick Setup Guide](AUTOMATIC_UPDATE_QUICK_SETUP.md)
- [Release Notes](VERSION_1.6.1_RELEASE_NOTES.md)

## ?? Upgrade Path

**From 1.6.0 to 1.6.1:**
- Direct upgrade
- No database changes
- Settings preserved
- Gemini API key preserved

**Future Updates:**
- Will be notified automatically in the app!
- Just click "Yes" to update

---

**Full Changelog:** v1.6.0...v1.6.1
```

## Step 4: Verify

After GitHub release is published:

```sh
# Check that release exists
# Go to: https://github.com/vigilantmaster/ItemManager/releases

# Verify installer is attached
# Should see: ItemManager_Setup_v1.6.1.exe

# Test update check (optional)
# Run the app - it should check for updates
```

---

## Summary of Commands

**PowerShell (Create Installer):**
```powershell
.\Installers\App\CreateSimpleNSISInstaller.ps1
```

**Git Bash (Commit and Push):**
```sh
git add .
git commit -m "Release v1.6.1: Fix Gemini API, Find Value crop, Add automatic updates"
git push origin feature/gemini-value-search
```

**Browser (Create Release):**
- https://github.com/vigilantmaster/ItemManager/releases/new
- Tag: v1.6.1
- Upload: ItemManager_Setup_v1.6.1.exe
- Publish

---

## ? Checklist

- [x] Build successful
- [x] Settings added
- [ ] Installer created ? **NEXT STEP**
- [ ] Git push
- [ ] GitHub release

**You're ready to create the installer!** ??

Run: `.\Installers\App\CreateSimpleNSISInstaller.ps1`
