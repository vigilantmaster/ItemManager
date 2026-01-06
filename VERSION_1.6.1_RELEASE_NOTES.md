# ItemManager Version 1.6.1 - Bug Fix Release

**Release Date:** January 2025  
**Type:** Patch Release (Bug Fixes)

---

## ?? Bug Fixes

### Gemini API Integration
- **Fixed Gemini API endpoint error** - Updated from `gemini-1.5-flash` to `gemini-2.5-flash`
  - Resolved "404 model not found" error
  - Now uses the correct Gemini 2.5 Flash model with 1M token context window
  - Better performance and accuracy for product value estimation

### Find Value Tab - Image Cropping
- **Fixed crop calculation on Find Value tab** - Crop now accurately matches visual selection
  - Prioritizes Image.ActualWidth for scale calculation
  - Canvas automatically resizes after each crop
  - Second and subsequent crops now work correctly
  - No more "sides cut off" issue

- **Fixed webcam live feed crop protection** - Prevents cropping of live webcam feed
  - Shows clear warning message if user tries to crop before taking picture
  - Ensures stable operation

- **Enhanced debug logging** - Better diagnostics for crop operations
  - Logs Canvas dimensions, Image dimensions, and scale factors
  - Helps troubleshoot any future issues

---

## ?? What Was Fixed

### Issue 1: Gemini API Error
**Problem:** "models/gemini-1.5-flash is not found for API version v1beta"  
**Fix:** Updated to use `gemini-2.5-flash` model with v1 API  
**Result:** ? Gemini value search now works correctly

### Issue 2: Find Value Crop - Second Crop "Sides Cut Off"
**Problem:** After first crop, second crop was narrower than expected  
**Fix:** 
- Use Image.ActualWidth instead of Canvas for display dimensions
- Resize Canvas after each crop to maintain correct coordinate system
**Result:** ? Multiple sequential crops now work perfectly

### Issue 3: Webcam Live Feed Crop Warning
**Problem:** Users could try to crop while webcam was still active  
**Fix:** Added explicit check for `_writableBitmap` source  
**Result:** ? Clear warning message, prevents crashes

---

## ?? Technical Changes

### Files Modified
- `ItemManager\GeminiHelper.cs`
  - Changed API endpoint from v1beta to v1
  - Updated model from `gemini-1.5-flash` to `gemini-2.5-flash`

- `ItemManager\MainWindow.FindValue.cs`
  - Fixed crop scale calculation (use Image.ActualWidth)
  - Added Canvas resize after crop
  - Added webcam live feed check
  - Enhanced debug logging

- `Directory.Build.props`
  - Bumped version from 1.6.0 to 1.6.1

---

## ?? Testing Performed

### Gemini API
? Value search works with cropped product images  
? API returns accurate product information  
? No more 404 model errors

### Find Value Crop
? First crop works correctly  
? Second crop matches visual selection (no sides cut off)  
? Third+ crops continue to work  
? Canvas resizes properly after each crop  
? Webcam live feed protection works

---

## ?? Installation

### For Users
1. Download `ItemManager_v1.6.1_Setup.exe`
2. Run the installer
3. Application will update automatically

### For Developers
```bash
git pull origin feature/gemini-value-search
dotnet build
```

---

## ?? Upgrade Path

**From 1.6.0 to 1.6.1:**
- Direct upgrade
- No database changes
- Settings preserved
- Gemini API key preserved

---

## ?? Known Issues

None reported in this release.

---

## ?? Special Thanks

This release fixes critical issues that improve the user experience with:
- ? Reliable Gemini value search
- ? Accurate crop functionality on Find Value tab
- ? Better error messages and user guidance

---

## ?? Documentation

Updated documentation:
- `docs/Fixes/FIND_VALUE_SECOND_CROP_SIDES_FIX.md` - Crop fix details
- `docs/Fixes/FIND_VALUE_SECOND_CROP_FIX.md` - Diagnostic guide

---

## ?? Links

- **Repository:** https://github.com/vigilantmaster/ItemManager
- **Issues:** https://github.com/vigilantmaster/ItemManager/issues
- **Releases:** https://github.com/vigilantmaster/ItemManager/releases

---

**Full Changelog:** v1.6.0...v1.6.1
