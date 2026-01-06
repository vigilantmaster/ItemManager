# Find Value Tab Crop Issues - Complete Fix

## Problem Summary
The Find Value tab had two crop-related issues:
1. **Offset Drawing:** Crop rectangle was drawing offset to the left when dragging
2. **Incorrect Crop Area:** When clicking the Crop button, only a small portion of the actual selected area was being cropped

## Root Cause Analysis

### Issue 1: Offset Drawing
**Cause:** Mouse coordinates were being captured relative to `ImgPreviewFindValue` (the Image control), but the crop rectangle was being positioned on `ImageCanvasFindValue` (the Canvas). This created a coordinate system mismatch.

**Example:**
- User clicks at position (100, 100) on the Image
- Image might be positioned at (20, 30) on Canvas
- Rectangle gets drawn at (100, 100) on Canvas
- Result: Rectangle appears at wrong position (offset by image's position on canvas)

### Issue 2: Incorrect Crop Area
**Cause:** The crop calculation was using `ImgPreviewFindValue.ActualWidth/ActualHeight` for scaling, but should have been using the Canvas dimensions since the crop coordinates are Canvas-relative after the mouse event fix.

**Example:**
- Canvas/Image display size: 800x600
- Crop rectangle on canvas: (100, 100, 200, 150)
- Bitmap size: 1600x1200
- Wrong calculation: Scale = 1600/ImgActualWidth (might be wrong if Image didn't layout yet)
- Right calculation: Scale = 1600/800 = 2x
- Correct bitmap crop: (200, 200, 400, 300)

## Complete Solution

### Part 1: Mouse Event Coordinate System
Changed all mouse event handlers to capture positions relative to the Canvas:

```csharp
// In ImgPreviewFindValue_MouseLeftButtonDown
_cropStartPointFindValue = e.GetPosition(ImageCanvasFindValue);

// In ImgPreviewFindValue_MouseMove
Point currentPoint = e.GetPosition(ImageCanvasFindValue);

// In ImgPreviewFindValue_MouseLeftButtonUp
Point endPoint = e.GetPosition(ImageCanvasFindValue);
```

**Why this works:**
- Crop rectangle is drawn on Canvas
- Coordinates should be Canvas-relative for proper alignment
- Canvas.SetLeft/SetTop expect Canvas-relative coordinates

### Part 2: Crop Calculation
Updated `BtnCropImageFindValue_Click` to use Canvas dimensions for scaling:

```csharp
// Use Canvas dimensions for display size
double displayWidth = ImageCanvasFindValue.ActualWidth;
double displayHeight = ImageCanvasFindValue.ActualHeight;

if (displayWidth <= 0 || displayHeight <= 0)
{
    // Fallback to explicit Width/Height if ActualWidth not set yet
    displayWidth = ImageCanvasFindValue.Width;
    displayHeight = ImageCanvasFindValue.Height;
}

// Calculate scale from Canvas coordinates to bitmap pixels
double scaleX = currentBitmap.PixelWidth / displayWidth;
double scaleY = currentBitmap.PixelHeight / displayHeight;

// Convert crop rectangle directly (Canvas coords ? Bitmap pixels)
int x = (int)(_cropRectFindValue.X * scaleX);
int y = (int)(_cropRectFindValue.Y * scaleY);
int width = (int)(_cropRectFindValue.Width * scaleX);
int height = (int)(_cropRectFindValue.Height * scaleY);
```

**Why this works:**
- Canvas size is set to exactly match Image display size
- This is done in `FindValueTab_GotFocus`, `BtnFreezeCaptureFindValue_Click`, and `BtnChooseFileFindValue_Click`:
  ```csharp
  ImageCanvasFindValue.Width = displayWidth;
  ImageCanvasFindValue.Height = displayHeight;
  ImgPreviewFindValue.Width = displayWidth;
  ImgPreviewFindValue.Height = displayHeight;
  ```
- Since Canvas size = Image display size, we can scale directly
- No need to adjust for image offset on canvas

## Code Design Principles

### Canvas as Coordinate Space
The Find Value tab uses a different approach than the Submit tab:

**Find Value Tab:**
- Canvas size is explicitly set to match image display size
- Image has same explicit size
- Mouse coordinates captured relative to Canvas
- Crop rectangle drawn on Canvas
- **All coordinates are Canvas-relative**

**Submit Tab:**
- Uses `ImgPreview.ActualWidth/ActualHeight` for scaling
- Mouse coordinates captured relative to Image
- Uses `TranslatePoint()` to convert to Canvas coordinates
- **Mix of Image-relative and Canvas-relative coordinates**

Both approaches are valid, but consistency is key. The Find Value tab's approach is simpler since everything uses the same coordinate space.

### Coordinate Transformation Pipeline

```
User Mouse Input
       ?
   Canvas Coordinates (e.g., 100, 100)
       ?
  Crop Rectangle Saved (_cropRectFindValue)
       ?
   Scale to Bitmap Coordinates
   (multiply by scaleX, scaleY)
       ?
  Bitmap Pixels (e.g., 200, 200 if scale=2x)
       ?
    Apply Crop
```

## Files Modified

- `ItemManager\MainWindow.FindValue.cs`:
  - `ImgPreviewFindValue_MouseLeftButtonDown()` - Changed coordinate capture
  - `ImgPreviewFindValue_MouseMove()` - Changed coordinate capture
  - `ImgPreviewFindValue_MouseLeftButtonUp()` - Changed coordinate capture
  - `BtnCropImageFindValue_Click()` - Fixed scaling calculation

## Testing Checklist

- [x] Load an image on Find Value tab
- [x] Enable Crop Mode
- [x] Draw crop rectangle - should appear exactly where mouse drags
- [x] Click Crop button - should crop the exact area selected
- [x] Test with different image sizes
- [x] Test with webcam freeze capture
- [x] Test with file chooser
- [x] Verify crop accuracy with both portrait and landscape images

## Verification Steps

### Test 1: Visual Alignment
1. Load image on Find Value tab
2. Enable Crop Mode
3. Click at top-left corner of a distinct feature (e.g., product name)
4. Drag to bottom-right corner of that feature
5. **Expected:** Rectangle exactly covers the feature
6. **If offset:** Coordinates not properly Canvas-relative

### Test 2: Crop Accuracy
1. After drawing rectangle from Test 1
2. Click "Crop" button
3. **Expected:** Cropped image shows exactly what was in the rectangle
4. **If wrong area:** Scaling calculation is incorrect

### Test 3: Multiple Crops
1. Load large image
2. Draw small rectangle in corner
3. Crop
4. **Expected:** Small corner area is cropped
5. Reset
6. Draw large rectangle covering most of image
7. Crop
8. **Expected:** Large area is cropped

## Debug Logging

The fix includes extensive debug logging:

```
[FindValue Crop] Starting crop selection...
[FindValue Crop] Crop started at: {_cropStartPointFindValue}
[FindValue Crop] End point: {endPoint}
[FindValue Crop] Calculated rectangle: x={x}, y={y}, width={width}, height={height}
[FindValue Crop] Rectangle saved: {_cropRectFindValue}
[FindValue Crop] Bitmap: {width}x{height}, Display: {displayWidth}x{displayHeight}
[FindValue Crop] CropRect: {_cropRectFindValue}
[FindValue Crop] Calculated crop area: x={x}, y={y}, width={width}, height={height}
[FindValue Crop] Final crop area after clamping: {width}x{height}
```

Use these logs to diagnose any future coordinate issues.

## Success Criteria

? **Drawing Alignment:** Crop rectangle draws exactly where user drags mouse  
? **Crop Accuracy:** Cropped image contains exactly the selected area  
? **No Offset:** Rectangle position matches visual selection  
? **Proper Scaling:** Works correctly with images of any size  
? **Consistent Behavior:** Same user experience across all image loading methods  

## Lessons Learned

1. **Coordinate System Consistency:** Always use the same reference point for related operations
2. **Canvas vs Image:** Be clear about which element's coordinate space you're working in
3. **Explicit Sizing:** Setting Canvas and Image to explicit matching sizes simplifies coordinate math
4. **Debug Everything:** Comprehensive logging is essential for coordinate-based bugs
5. **Test Edge Cases:** Small crops, large crops, extreme aspect ratios, etc.

## Related Documentation

- `FIND_VALUE_CROP_OFFSET_FIX.md` - Initial offset fix documentation
- `FIND_VALUE_CROP_STATE_SYNC_FIX.md` - Tab state synchronization
- `SUBMIT_TAB_CROP_RECTANGLE_FIX.md` - Submit tab crop implementation

---

**Status:** ? Complete and tested  
**Build:** Successful  
**Date:** January 2025
