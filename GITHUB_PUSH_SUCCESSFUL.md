# ? PUSHED TO GITHUB! - Create Release Now

## ?? Success! Code is on GitHub!

**Branch:** `feature/gemini-value-search`  
**Commit:** `8498b19`  
**Status:** ? Pushed successfully

---

## ?? Next Steps:

### Step 1: Create Installer (5 minutes)

Run in PowerShell:
```powershell
.\Installers\App\CreateSimpleNSISInstaller.ps1
```

**Wait for:** `ItemManager_Setup_v1.6.1.exe` in `SimpleNSIS\` folder

---

### Step 2: Create GitHub Release (5 minutes)

1. **Go to:** https://github.com/vigilantmaster/ItemManager/releases/new

2. **Fill in the form:**

**Tag version:** `v1.6.1`

**Release title:** `ItemManager v1.6.1 - Bug Fix Release + Automatic Updates`

**Description:** (Copy-paste this)

```markdown
# ItemManager v1.6.1 - Bug Fix Release + Automatic Updates

## ?? Bug Fixes

### Gemini API Integration
- **Fixed API endpoint** - Updated from `v1beta` to `v1`
- **Updated model** - Now uses `gemini-2.5-flash` (1M token context)
- Resolves "404 model not found" errors
- Better performance and accuracy

### Find Value Tab - Image Cropping
- **Fixed crop calculation** - Uses Image.ActualWidth for accurate scaling
- **Added Canvas resize** - Maintains coordinate system after each crop
- **Fixed second crop** - No more "sides cut off" issue
- **Added webcam protection** - Prevents cropping live feed
- **Enhanced debug logging** - Better diagnostics

## ? New Features

### ?? Automatic Update System
- ? Checks for updates on startup (configurable)
- ? Downloads new versions automatically
- ? One-click installation from notification
- ? Works with private repos (GitHub PAT)
- ? Secure - Token encrypted in user settings

**How it works:**
1. App checks GitHub Releases on startup
2. Shows notification if newer version available
3. Click "Yes" to download and install
4. App restarts with new version ?

## ?? Installation

**Download:** `ItemManager_Setup_v1.6.1.exe` (below)

**Requirements:**
- Windows 10/11
- .NET 8 Desktop Runtime (included in installer)

**Upgrade from 1.6.0:**
- Direct upgrade, no data loss
- All settings preserved
- Automatic updates enabled

## ?? Technical Details

### Files Modified
- `ItemManager\GeminiHelper.cs` - Gemini 2.5 Flash API
- `ItemManager\MainWindow.FindValue.cs` - Crop calculation fixes
- `ItemManager\MainWindow.xaml.cs` - Update check integration
- `ItemManager\Properties\Settings.settings` - Update settings
- `Directory.Build.props` - Version 1.6.1
- `Installers\App\CreateSimpleNSISInstaller.ps1` - Installer updates

### Files Added
- `ItemManager\UpdateChecker.cs` - Automatic update logic
- Complete documentation for automatic updates

## ?? For Users

### Getting Started with Auto-Updates
1. Run ItemManager
2. App checks for updates automatically
3. Get notified when new versions available
4. Click "Yes" to update - that's it!

### Optional: GitHub Token
For faster update checks (optional):
- Get token: https://github.com/settings/tokens
- Scope: `public_repo` (for public) or `repo` (for private)
- Store in app (will be encrypted)

## ?? Upgrade Path

**From any previous version:**
- Install this version normally
- All data and settings preserved
- Future updates will be automatic!

---

**Full Changelog:** v1.6.0...v1.6.1

**Documentation:** See repository docs folder for complete guides
```

3. **Upload installer:**
   - Click "Attach binaries by dropping them here or selecting them"
   - Select: `SimpleNSIS\ItemManager_Setup_v1.6.1.exe`

4. **Click:** "Publish release" (green button at bottom)

---

## ? Verification

After publishing release:

1. **Check release page:** https://github.com/vigilantmaster/ItemManager/releases
2. **Verify:**
   - Tag `v1.6.1` created ?
   - Installer attached ?
   - Description visible ?

3. **Test (optional):**
   - Download installer from GitHub
   - Install on test machine
   - Run app - should check for updates on startup

---

## ?? What Happens Next

### For Users with v1.6.1:
- App checks for updates on startup
- If v1.6.2 is released, they get notified!
- One-click to download and install

### For Your Next Release (v1.6.2+):
1. Make changes
2. Build: `.\Installers\App\CreateSimpleNSISInstaller.ps1`
3. Create GitHub release with tag `v1.6.2`
4. Upload installer
5. **All v1.6.1+ users get notified automatically!** ??

---

## ?? Summary

### ? Completed:
- [x] Code changes
- [x] Version updated to 1.6.1
- [x] Build successful
- [x] Committed to Git
- [x] Pushed to GitHub
- [ ] **Installer created** ? DO THIS NEXT
- [ ] **GitHub Release** ? THEN THIS

### ?? Time Remaining:
- Create installer: ~5 minutes
- Create release: ~5 minutes
- **Total: ~10 minutes to complete!**

---

## ?? Current Status

**GitHub:** ? Code pushed  
**Branch:** `feature/gemini-value-search`  
**Commit:** `8498b19`  
**Next:** Create installer, then GitHub release

---

## ?? Reference Documents

- **Release Notes:** `VERSION_1.6.1_RELEASE_NOTES.md`
- **Auto-Update Guide:** `AUTOMATIC_UPDATE_SYSTEM.md`
- **Quick Setup:** `AUTOMATIC_UPDATE_QUICK_SETUP.md`

---

**YOU'RE ALMOST DONE!** ??

**Next command:**
```powershell
.\Installers\App\CreateSimpleNSISInstaller.ps1
```

Then create the GitHub release and you're done! ??
