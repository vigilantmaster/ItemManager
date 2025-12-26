# ItemManager Version 1.5.0 Release Notes

**Release Date:** January 2025  
**Build Status:** ? Complete  
**Installers Created:** ? Both variants

---

## ?? What's New in Version 1.5.0

### Major Feature: Enhanced Crop Selection System

This release focuses on significant improvements to the image cropping workflow, making it more flexible, intuitive, and powerful.

#### ?? Key Improvements

1. **Flexible Selection Behavior**
   - Users can now BOTH click "Crop" to use existing selection OR click and drag to draw new one
   - No more mandatory "Clear Selection" clicks
   - Selection clears automatically when dragging starts (lazy clearing)

2. **Fixed Reset Crop Issues**
   - Reset Crop now works correctly after multiple crop operations
   - Always crops from original image when "Keep selection" is enabled
   - Proper coordinate mapping maintained across reset cycles

3. **Better User Experience**
   - After Reset Crop: Can immediately crop with same selection OR redraw
   - After Crop: Can crop again or drag to redraw (no extra buttons needed)
   - Selection persists intelligently across operations

4. **Technical Enhancements**
   - Added `_justResetCrop` flag for better state tracking
   - Improved display size recalculation on reset
   - Enhanced scale factor calculations
   - Comprehensive debug logging for troubleshooting

---

## ?? Version Management

### Centralized Version System

Version is now managed in a single location for consistency:

**Primary Version File:** `Directory.Build.props`
```xml
<AppVersion>1.5.0</AppVersion>
```

**Inheriting Projects:**
- `ItemManager.csproj` - Inherits version from Directory.Build.props
- All installer scripts - Read version from Directory.Build.props

**Benefits:**
- ? Single source of truth for version
- ? No version conflicts
- ? Easier version updates
- ? Automatic propagation to all components

---

## ?? Installers Available

### 1. Standard Installer (With OCR)
**File:** `ItemManager_App_v1.5.0.exe`  
**Size:** ~5.2 MB  
**Location:** `.\Installers\App\`

**Includes:**
- ? ItemManager v1.5.0 (Full features)
- ? .NET 8 Desktop Runtime
- ? OCR dependency checker (interactive)
- ? YOLO-based OCR support
- ?? EasyOCR models download on first use (~100 MB)

**Best For:**
- Users who need text scanning from product labels
- Full feature set requirements
- OCR functionality needed

---

### 2. Lightweight Installer (No OCR)
**File:** `ItemManager_NoOCR_v1.5.0.exe`  
**Size:** ~5.2 MB  
**Location:** `.\Installers\App\`

**Includes:**
- ? ItemManager v1.5.0 (Core features)
- ? .NET 8 Desktop Runtime
- ? No OCR functionality
- ? No Python packages
- ? No EasyOCR models
- ? No OCR dependency checks

**Best For:**
- Users who don't need text scanning
- Faster, lightweight installations
- Minimal installation requirements
- Quick deployments

---

## ?? Technical Details

### Files Changed
- `Directory.Build.props` - Updated to version 1.5.0
- `ItemManager/ItemManager.csproj` - Removed duplicate version, now inherits
- `ItemManager/MainWindow.Actions.cs` - Enhanced crop logic
- `ItemManager/MainWindow.Webcam.cs` - Added state management

### Build Information
- **Target Framework:** .NET 8.0
- **Build Configuration:** Release
- **Platform:** Windows (x64)
- **Build Warnings:** 1 (unused field - safe to ignore)

---

## ?? Bugs Fixed

1. **Reset crop didn't work after multiple crops**
   - Issue: After cropping twice, reset crop would fail
   - Fix: Always crop from original image when keep selection enabled

2. **Couldn't redraw selection after reset**
   - Issue: Users had to click "Clear Selection" before redrawing
   - Fix: Selection clears automatically on drag start

3. **Coordinate mapping errors after reset**
   - Issue: Crop coordinates misaligned after reset
   - Fix: Added display size recalculation on reset

---

## ?? Upgrade Instructions

### For End Users

**New Installation:**
1. Download `ItemManager_App_v1.5.0.exe` or `ItemManager_NoOCR_v1.5.0.exe`
2. Run the installer
3. Follow installation prompts
4. Launch ItemManager from desktop or start menu

**Upgrading from Previous Version:**
1. Uninstall previous version (optional - installer will upgrade)
2. Download new installer
3. Run installer - will upgrade existing installation
4. Your data files are preserved

### For Developers

**Building from Source:**
```powershell
# Update version (already done in Directory.Build.props)
dotnet build ItemManager\ItemManager.csproj -c Release

# Create installers
.\Installers\App\CreateAppInstaller.ps1         # With OCR
.\Installers\App\CreateInstallerWithoutOCR.ps1  # Without OCR
```

---

## ?? Usage Examples

### Crop Workflow (New in 1.5.0)

**Scenario 1: Multiple Crops with Same Selection**
```
1. Load image
2. Draw crop box
3. Click "Crop" ? Image cropped, selection stays
4. Click "Crop" again ? Cropped more with same area
5. Click "Crop" again ? Cropped more with same area
```

**Scenario 2: Reset and Re-crop**
```
1. Draw crop box ? Click "Crop"
2. Click "Reset Crop" ? Original restored, selection visible
3. Click "Crop" ? Crops same area from original
```

**Scenario 3: Reset and Redraw**
```
1. Draw crop box ? Click "Crop"
2. Click "Reset Crop" ? Original restored, selection visible
3. Click and drag on image ? Old selection clears, draw new one
4. Click "Crop" ? Crops with new selection
```

---

## ?? Future Enhancements

Potential features for future releases:
- Crop history/undo functionality
- Preset crop aspect ratios
- Crop templates (save/load selections)
- Batch cropping for multiple images
- Advanced crop preview options

---

## ?? Support

**GitHub Repository:** https://github.com/vigilantmaster/ItemManager  
**Issues:** https://github.com/vigilantmaster/ItemManager/issues  
**Documentation:** See `docs/` folder in repository

---

## ?? License

Copyright © 2025. All rights reserved.

---

## ? Verification Checklist

- [x] Version updated to 1.5.0 in Directory.Build.props
- [x] Duplicate version removed from ItemManager.csproj
- [x] Application builds successfully
- [x] Both installers created successfully
- [x] Git committed and pushed to master
- [x] Release notes documented
- [x] Feature improvements tested
- [x] No breaking changes introduced

---

**Version:** 1.5.0  
**Released:** January 2025  
**Status:** ? Production Ready
