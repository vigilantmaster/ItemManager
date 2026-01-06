# ItemManager v1.6.1 - Bug Fix Release + Automatic Updates

## ?? Bug Fixes

### Gemini API Integration
- **Fixed API endpoint error** - Updated from `v1beta` to `v1`
- **Updated to gemini-2.5-flash model** - 1M token context window for better performance
- Resolves "404 model not found" errors
- Improved accuracy for product value estimation

### Find Value Tab - Image Cropping
- **Fixed crop calculation** - Now uses Image.ActualWidth for accurate scaling
- **Added Canvas resize** - Maintains correct coordinate system after each crop
- **Fixed second crop issue** - No more "sides cut off" problem
- Multiple sequential crops now work perfectly
- **Added webcam live feed protection** - Clear warning before cropping active feed
- **Enhanced debug logging** - Better diagnostics for troubleshooting crop operations

## ? New Features

### ?? Automatic Update System
- ? **Checks for updates on startup** (configurable)
- ? **Downloads new versions automatically**
- ? **One-click installation** from notification dialog
- ? **Works with private repositories** using GitHub Personal Access Token
- ? **Secure** - Token encrypted in user settings with Windows DPAPI

**How it works:**
1. App checks GitHub Releases API on startup
2. Compares current version with latest release
3. Shows notification if newer version available
4. User clicks "Yes" to download installer
5. Installer runs automatically, app updates
6. Done! ?

**For users:** No more manual downloads - just click "Yes" when notified!

## ?? Installation

**Download:** `ItemManager_Setup_v1.6.1.exe` (below)

**Requirements:**
- Windows 10/11 (x64)
- .NET 8 Desktop Runtime (included in installer)

**New Installation:**
1. Download the installer
2. Run as administrator (if prompted)
3. Follow installation wizard
4. Launch ItemManager from desktop shortcut

**Upgrade from 1.6.0 or earlier:**
- Direct upgrade supported
- No data loss
- All settings preserved
- Gemini API key preserved
- Automatic update system enabled by default

## ?? Technical Details

### Version Information
- **Version:** 1.6.1
- **Build:** Release
- **Target Framework:** .NET 8.0 (Windows)
- **Architecture:** x64

### Files Modified
- `ItemManager\GeminiHelper.cs` - Gemini 2.5 Flash API integration
- `ItemManager\MainWindow.FindValue.cs` - Crop calculation fixes with Canvas resize
- `ItemManager\MainWindow.xaml.cs` - Update check integration on startup
- `ItemManager\Properties\Settings.settings` - Added update-related settings
- `Directory.Build.props` - Version bump to 1.6.1
- `Installers\App\CreateSimpleNSISInstaller.ps1` - Installer script updates

### Files Added
- `ItemManager\UpdateChecker.cs` - Complete automatic update logic
- `AUTOMATIC_UPDATE_SYSTEM.md` - Technical documentation
- `AUTOMATIC_UPDATE_QUICK_SETUP.md` - User setup guide
- `VERSION_1.6.1_RELEASE_NOTES.md` - This document

### New Settings
- `GitHubToken` (String) - Optional GitHub PAT for private repo access
- `CheckForUpdatesOnStartup` (Boolean) - Enable/disable auto-check (default: True)
- `LastUpdateCheck` (DateTime) - Tracks last update check time

## ?? Documentation

### For Users
- [Quick Start Guide](AUTOMATIC_UPDATE_QUICK_SETUP.md) - 5-minute setup
- [Release Notes](VERSION_1.6.1_RELEASE_NOTES.md) - Complete changelog

### For Developers
- [Automatic Update System](AUTOMATIC_UPDATE_SYSTEM.md) - Technical details
- [Release Checklist](RELEASE_CHECKLIST_v1.6.1.md) - Deployment process

## ?? Upgrade Path

### From 1.6.0 ? 1.6.1
- ? Direct upgrade
- ? No database schema changes
- ? All settings preserved
- ? Gemini API key retained
- ? Automatic updates enabled

### From 1.5.x or earlier
- ? Compatible upgrade
- ? Data migration automatic
- ? Settings upgraded
- ? Automatic updates enabled

## ?? What's Next

### For v1.6.1 Users
- You'll receive automatic update notifications for future releases!
- No more manual downloads
- Just click "Yes" when notified

### For Next Release (v1.6.2+)
When we release v1.6.2:
1. **All v1.6.1 users get notified automatically**
2. Click "Yes" in notification
3. Installer downloads and runs
4. App updates to v1.6.2
5. Done!

## ?? Known Issues

None reported in this release.

## ?? Breaking Changes

None. This is a backward-compatible bug fix and feature release.

## ?? Statistics

- **Files Changed:** 11
- **Lines Added:** ~600
- **Lines Removed:** ~50
- **Build Status:** ? Successful
- **Tests:** ? Manual testing completed

## ?? Security

### Update System Security
- GitHub PAT stored encrypted with Windows DPAPI
- HTTPS-only communication with GitHub API
- User approval required before downloading
- Installer verification before execution
- No automatic installation without user consent

### Data Privacy
- No telemetry or analytics
- No data sent to external services (except GitHub API for updates)
- All user data remains local

## ?? Changelog

### Added
- Automatic update system with GitHub integration
- Update check on app startup (configurable)
- GitHub PAT support for private repositories
- Enhanced crop calculation using Image.ActualWidth
- Canvas resize after crop for coordinate system maintenance
- Webcam live feed protection for crop operations
- Comprehensive debug logging for crop operations

### Changed
- Gemini API endpoint from v1beta to v1
- Gemini model from 1.5-flash to 2.5-flash
- Crop calculation logic to use Image dimensions
- Installer version to 1.6.1

### Fixed
- Gemini API 404 errors
- Find Value second crop "sides cut off" issue
- Crop coordinate calculation across multiple crops
- Webcam live feed crop conflicts

### Removed
- None

## ?? Testing Performed

- ? Gemini API connectivity
- ? Value search with cropped images
- ? Multiple sequential crops on Find Value tab
- ? Webcam capture and freeze
- ? Crop after webcam freeze
- ? Update check functionality
- ? Installer creation and deployment
- ? Settings persistence
- ? Cross-tab state synchronization

## ?? Download

**Installer:** `ItemManager_Setup_v1.6.1.exe` (72.42 MB)

**Checksums:**
- MD5: *(generated after upload)*
- SHA256: *(generated after upload)*

---

**Full Changelog:** [`v1.6.0...v1.6.1`](https://github.com/vigilantmaster/ItemManager/compare/v1.6.0...v1.6.1)

**Repository:** https://github.com/vigilantmaster/ItemManager

**Support:** Check repository issues for questions or bug reports

---

*Released: January 2025*  
*Build: Release*  
*Platform: Windows x64*  
*Framework: .NET 8.0*
