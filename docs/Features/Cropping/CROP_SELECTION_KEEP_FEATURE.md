# Crop Feature Upgrade - Keep Crop Selection

## Branch
Created new branch: `crop-feature-upgrade`

## Summary
Implemented a "Keep crop selection" checkbox feature that allows users to keep the crop box visible after cropping, enabling them to crop the same area again without having to redraw the box.

## Changes Made

### 1. XAML Changes (MainWindow.xaml)
- Added a new CheckBox control named `ChkKeepCropSelection`
- Located between the "Enable Crop Mode" button and the crop action buttons
- **Checked by default** (IsChecked="True")
- Includes a tooltip explaining the feature
- Styled to match the application theme with ForegroundBrush

### 2. Cropping Logic Changes (MainWindow.Actions.cs)

#### BtnCropImage_Click Handler
- Modified to check the state of `ChkKeepCropSelection` checkbox
- **When checkbox is checked:**
  - Crop rectangle stays visible after cropping
  - Crop button remains visible and enabled
  - Clear Selection button stays visible
  - Reset Crop button becomes visible
  - User can press Crop button again to crop the same area
  - Status hint updated to reflect the kept selection
  - Stays in crop mode
  
- **When checkbox is unchecked:**
  - Original behavior - crop rectangle is hidden after cropping
  - Exits crop mode
  - User must redraw to crop again

#### BtnResetCrop_Click Handler
- Modified to check the state of `ChkKeepCropSelection` checkbox
- **When checkbox is checked:**
  - Restores original image
  - Keeps the previous crop selection visible
  - Crop button stays enabled
  - Clear Selection button stays visible
  - User can immediately crop the restored image with the same selection
  
- **When checkbox is unchecked:**
  - Original behavior - clears the selection
  - User must redraw selection after reset

#### ImgPreview_MouseLeftButtonDown Handler
- Modified to respect the "Keep crop selection" setting
- **When checkbox is checked:**
  - If there's an existing selection, mouse clicks are ignored
  - User must explicitly click "Clear Selection" to redraw
  - Prevents accidental redrawing of the crop box
  
- **When checkbox is unchecked:**
  - Original behavior - clicking automatically clears previous selection and starts new one

## User Experience

### Default Behavior (Checkbox Checked)
1. User loads an image
2. User draws a crop box
3. User clicks "Crop" button
4. Image is cropped, but the crop box stays visible
5. User can click "Crop" again to crop further (progressive cropping)
6. User can click "Reset Crop" to restore original while keeping the selection
7. User must click "Clear Selection" if they want to redraw the crop box

### Alternative Behavior (Checkbox Unchecked)
1. User loads an image
2. User draws a crop box
3. User clicks "Crop" button
4. Image is cropped and crop box is hidden
5. User cannot crop again without redrawing
6. Clicking on the image after crop would start a new selection

## Benefits
- **Faster workflow**: Users can crop the same area multiple times without redrawing
- **Progressive cropping**: Users can refine their crop by cropping multiple times
- **Precision**: Maintains exact crop dimensions across multiple operations
- **Flexibility**: Users can toggle the feature on/off based on their needs
- **User-friendly default**: The feature is enabled by default for the best experience

## Technical Details
- The crop rectangle position and dimensions are stored in `_cropRect` field
- The checkbox state is checked before modifying UI elements after crop operations
- Crop mode state is properly managed to ensure the UI stays consistent
- Debug logging included for troubleshooting

## Bug Fixes Applied
### Issue: Crop box not showing up for initial crop
**Root Cause**: The logic was checking for any visible crop rectangle, not validating if there was an actual valid selection (width/height > 5). When "Keep crop selection" was checked by default, it would block initial drawing if the rectangle had any visibility or dimensions.

**Solution**: 
1. Changed the mouse down handler to only block redrawing when there's a **valid** selection (width > 5 AND height > 5)
2. Added explicit clearing of `_cropRect` and hiding of `CropRectangle` when loading new images (both from file and webcam)
3. This ensures:
   - Initial crop drawing always works
   - Valid selections are protected when "Keep crop selection" is enabled
   - New images start with a clean slate
