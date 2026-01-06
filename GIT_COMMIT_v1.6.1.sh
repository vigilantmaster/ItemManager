# Git Commit Message for v1.6.1

```sh
git add .

git commit -m "Release v1.6.1: Fix Gemini API, Find Value crop, Add automatic updates

Bug Fixes:
- Fixed Gemini API endpoint (v1beta ? v1)
- Updated to gemini-2.5-flash model for better performance
- Fixed Find Value crop calculation using Image.ActualWidth
- Added Canvas resize after each crop for accurate multi-crop
- Added webcam live feed protection
- Enhanced debug logging for crop operations

New Features:
- Added automatic update system (UpdateChecker.cs)
- Checks GitHub Releases API on startup
- Downloads and installs updates automatically
- Works with private repos using GitHub PAT
- Configurable update check settings
- One-click update installation

Version Updates:
- Updated Directory.Build.props to 1.6.1
- Updated installer script to v1.6.1
- Added Settings: GitHubToken, CheckForUpdatesOnStartup, LastUpdateCheck

Files Modified:
- ItemManager/GeminiHelper.cs
- ItemManager/MainWindow.FindValue.cs
- ItemManager/MainWindow.xaml.cs
- ItemManager/Properties/Settings.settings
- Directory.Build.props
- Installers/App/CreateSimpleNSISInstaller.ps1

Files Added:
- ItemManager/UpdateChecker.cs
- AUTOMATIC_UPDATE_SYSTEM.md
- AUTOMATIC_UPDATE_QUICK_SETUP.md
- VERSION_1.6.1_RELEASE_NOTES.md
- Multiple documentation files

Tested:
- Build successful
- Gemini API working
- Find Value crop working
- Update checker ready for deployment"

git push origin feature/gemini-value-search
```
