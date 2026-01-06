# Version 1.6.1 Release Checklist

## ? Completed Steps

### 1. Version Update
- [x] Updated `Directory.Build.props` from 1.6.0 to 1.6.1
- [x] Build successful with new version

### 2. Bug Fixes Implemented
- [x] Fixed Gemini API endpoint (v1beta ? v1, gemini-1.5-flash ? gemini-2.5-flash)
- [x] Fixed Find Value crop calculation (Image.ActualWidth + Canvas resize)
- [x] Added webcam live feed protection
- [x] Enhanced debug logging

### 3. Documentation
- [x] Created `VERSION_1.6.1_RELEASE_NOTES.md`
- [x] Updated installer script to version 1.6.1

### 4. Installer Creation
- [x] Updated `Installers\App\CreateSimpleNSISInstaller.ps1` to v1.6.1
- [ ] **Run installer script manually**: `.\Installers\App\CreateSimpleNSISInstaller.ps1`
- [ ] Verify installer created: `SimpleNSIS\ItemManager_Setup_v1.6.1.exe`

---

## ?? Next Steps - GitHub Push

### Step 5: Git Commit and Push

Once the installer is created, run these commands:

```bash
# Add all changes
git add .

# Commit with version message
git commit -m "Release v1.6.1: Fix Gemini API and Find Value crop

- Updated Gemini API to use gemini-2.5-flash model with v1 endpoint
- Fixed Find Value crop calculation for accurate second crops
- Added Canvas resize after crop to maintain coordinate system
- Added webcam live feed protection
- Enhanced debug logging for troubleshooting
- Updated version to 1.6.1"

# Push to feature branch
git push origin feature/gemini-value-search
```

### Step 6: Create GitHub Release

1. Go to: https://github.com/vigilantmaster/ItemManager/releases/new
2. Tag version: `v1.6.1`
3. Release title: `ItemManager v1.6.1 - Bug Fix Release`
4. Description: Copy from `VERSION_1.6.1_RELEASE_NOTES.md`
5. Upload: `SimpleNSIS\ItemManager_Setup_v1.6.1.exe`
6. Click "Publish release"

---

## ?? What's in This Release

### Fixes
? **Gemini API Error** - Now uses correct model and API version  
? **Find Value Crop** - Accurate multi-crop support  
? **Webcam Protection** - Clear warnings for live feed  
? **Debug Logging** - Better troubleshooting

### Files Changed
- `Directory.Build.props` - Version bump
- `ItemManager\GeminiHelper.cs` - API endpoint fix
- `ItemManager\MainWindow.FindValue.cs` - Crop calculation fix
- `CreateSimpleNSISInstaller.ps1` - Version update

---

## ?? Build Status

- **Build:** ? Successful
- **Version:** 1.6.1
- **Target:** .NET 8.0
- **Installer:** Pending (run script manually)

---

## ?? Verification Checklist

After pushing to GitHub:

- [ ] Check Actions tab for successful build
- [ ] Verify release appears in Releases section
- [ ] Download installer and test installation
- [ ] Test Gemini value search with cropped image
- [ ] Test multiple sequential crops on Find Value tab
- [ ] Verify version shows as 1.6.1 in About dialog

---

## ?? Post-Release

Consider:
- [ ] Merge `feature/gemini-value-search` to `main`
- [ ] Tag `main` branch with `v1.6.1`
- [ ] Announce release (if applicable)
- [ ] Update documentation site (if applicable)

---

**Current Status:** Ready for installer creation and GitHub push ?
