# Find Value Crop Rectangle Offset Fix

## Issue
When drawing a crop selection on the Find Value tab, the rectangle was being drawn offset to the left of where the user was actually dragging the mouse.

## Root Cause
The mouse coordinates were being captured relative to the `ImgPreviewFindValue` Image control, but the crop rectangle was being positioned on the `ImageCanvasFindValue` Canvas. If the Image control was positioned anywhere other than (0,0) on the Canvas, this would cause a mismatch between where the user clicked and where the rectangle appeared.

## Solution Applied

### 1. Mouse Coordinate Reference Change
Changed all three mouse event handlers to capture coordinates relative to the Canvas instead of the Image:

**Before:**
```csharp
_cropStartPointFindValue = e.GetPosition(ImgPreviewFindValue);
Point currentPoint = e.GetPosition(ImgPreviewFindValue);
Point endPoint = e.GetPosition(ImgPreviewFindValue);
```

**After:**
```csharp
_cropStartPointFindValue = e.GetPosition(ImageCanvasFindValue);
Point currentPoint = e.GetPosition(ImageCanvasFindValue);
Point endPoint = e.GetPosition(ImageCanvasFindValue);
```

### 2. Crop Calculation Adjustment
Updated the `BtnCropImageFindValue_Click` method to use Canvas dimensions for proper scaling:

**The key insight:** Since the mouse coordinates are now captured relative to the Canvas, and the Canvas size is set to match the Image display size (see `FindValueTab_GotFocus` and `BtnChooseFileFindValue_Click`), we can scale directly from Canvas coordinates to bitmap pixels without needing to adjust for image offset.

**Before:**
```csharp
double scaleX = currentBitmap.PixelWidth / ImgPreviewFindValue.ActualWidth;
double scaleY = currentBitmap.PixelHeight / ImgPreviewFindValue.ActualHeight;

int x = (int)(_cropRectFindValue.X * scaleX);
int y = (int)(_cropRectFindValue.Y * scaleY);
```

**After:**
```csharp
// Use Canvas dimensions for proper scaling
double displayWidth = ImageCanvasFindValue.ActualWidth;
double displayHeight = ImageCanvasFindValue.ActualHeight;

// Calculate scale factors between display (canvas) and actual image
double scaleX = currentBitmap.PixelWidth / displayWidth;
double scaleY = currentBitmap.PixelHeight / displayHeight;

// Convert crop rectangle from canvas coordinates to image pixels
int x = (int)(_cropRectFindValue.X * scaleX);
int y = (int)(_cropRectFindValue.Y * scaleY);
```

## Files Modified
- `ItemManager\MainWindow.FindValue.cs`
  - `ImgPreviewFindValue_MouseLeftButtonDown()`
  - `ImgPreviewFindValue_MouseMove()`
  - `ImgPreviewFindValue_MouseLeftButtonUp()`
  - `BtnCropImageFindValue_Click()`

## Testing Recommendations
1. Load an image on the Find Value tab
2. Enable Crop Mode
3. Draw a crop rectangle by clicking and dragging
4. Verify the rectangle appears exactly where you drag, not offset to the left
5. Click the Crop button and verify the correct area is cropped
6. Test with different image sizes and aspect ratios

## Additional Notes
This fix ensures consistent behavior with the Submit tab's crop functionality and maintains proper coordinate transformation through the entire pipeline:
- **User Input Space:** Mouse coordinates on Canvas
- **Display Space:** Rectangle on Canvas (Canvas size = Image display size)
- **Bitmap Space:** Pixel coordinates for actual cropping operation

The key design principle: The Canvas dimensions are set to exactly match the Image display dimensions (see `FindValueTab_GotFocus`, `BtnFreezeCaptureFindValue_Click`, and `BtnChooseFileFindValue_Click` where `ImageCanvasFindValue.Width/Height` and `ImgPreviewFindValue.Width/Height` are set to the same calculated display size). This allows direct scaling from Canvas coordinates to bitmap pixels without intermediate adjustments.

The fix includes debug logging to help diagnose any future coordinate transformation issues.
