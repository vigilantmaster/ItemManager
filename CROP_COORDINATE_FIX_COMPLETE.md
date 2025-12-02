# Crop Coordinate Misalignment Fix - Complete

## Issue Identified
The crop selection was not cropping at the correct location - it was cropping below where the selection box was drawn. This occurred especially when the window was maximized.

## Root Cause
The coordinate system mismatch between where mouse events were captured and how the crop area was calculated:

1. **Mouse coordinates were captured relative to `ImageCanvas`** 
   - `e.GetPosition(ImageCanvas)` in mouse event handlers
   
2. **Crop rectangle was positioned on `ImageCanvas`**
   - `Canvas.SetLeft/SetTop` used canvas coordinates
   
3. **BUT crop calculation used `ImgPreview` dimensions**
   - `source.PixelWidth / ImgPreview.ActualWidth`
   - This created a mismatch because ImageCanvas and ImgPreview can have different sizes

When `ImgPreview` has `Stretch="Uniform"` (which it does), it maintains aspect ratio and may not fill the entire canvas, leaving gaps. This caused the coordinates to be offset.

## Solution Implemented
Changed the coordinate system to consistently use `ImgPreview` as the reference:

### Changes in `MainWindow.Actions.cs`:

1. **`ImgPreview_MouseLeftButtonDown`** (line 757)
   - Changed: `Point position = e.GetPosition(ImageCanvas);`
   - To: `Point position = e.GetPosition(ImgPreview);`
   - Added: Translate position to canvas coordinates when positioning the visual rectangle
   ```csharp
   Point canvasPosition = ImgPreview.TranslatePoint(position, ImageCanvas);
   Canvas.SetLeft(CropRectangle, canvasPosition.X);
   Canvas.SetTop(CropRectangle, canvasPosition.Y);
   ```

2. **`ImgPreview_MouseMove`** (line 805)
   - Changed: `Point currentPoint = e.GetPosition(ImageCanvas);`
   - To: `Point currentPoint = e.GetPosition(ImgPreview);`
   - Added: Translate to canvas coordinates when updating rectangle position
   ```csharp
   Point canvasStart = ImgPreview.TranslatePoint(new Point(x, y), ImageCanvas);
   Canvas.SetLeft(CropRectangle, canvasStart.X);
   Canvas.SetTop(CropRectangle, canvasStart.Y);
   ```

3. **`ImgPreview_MouseLeftButtonUp`** (line 831)
   - Changed: Store crop rectangle in ImgPreview coordinates instead of canvas coordinates
   - From: `_cropRect = new Rect(Canvas.GetLeft(CropRectangle), Canvas.GetTop(CropRectangle), ...)`
   - To: Calculate directly from start and end points in ImgPreview coordinates
   ```csharp
   _cropRect = new Rect(
       Math.Min(_cropStartPoint.X, e.GetPosition(ImgPreview).X),
       Math.Min(_cropStartPoint.Y, e.GetPosition(ImgPreview).Y),
       CropRectangle.Width,
       CropRectangle.Height);
   ```

## Why This Works
Now the entire coordinate pipeline is consistent:

1. **Capture** mouse position relative to `ImgPreview` ?
2. **Draw** rectangle by translating to canvas coordinates (visual only) ?
3. **Store** crop area in `ImgPreview` coordinates ?
4. **Calculate** scale using `ImgPreview.ActualWidth/Height` ?
5. **Apply** crop to image using correctly scaled coordinates ?

The `TranslatePoint` method correctly handles the offset and transforms between the `ImgPreview` coordinate space and the `ImageCanvas` coordinate space.

## Testing Checklist
- [x] Build successful
- [ ] Test crop with normal window size
- [ ] Test crop with maximized window
- [ ] Test crop with different aspect ratio images
- [ ] Test crop with webcam-captured images
- [ ] Test crop with file-loaded images
- [ ] Verify crop rectangle draws at correct location
- [ ] Verify crop applies to selected area (not offset)

## Technical Note
The visual crop rectangle (`CropRectangle`) is still positioned on the `ImageCanvas` using canvas coordinates, which is correct - it needs to overlay the image visually. But the internal `_cropRect` is now stored in `ImgPreview` coordinates, which matches how the crop calculation works.

This separation of "visual coordinates" (canvas) and "logical coordinates" (ImgPreview/image) is now properly maintained throughout the code.

## Files Modified
- `ItemManager/MainWindow.Actions.cs` - Fixed coordinate system in mouse event handlers

---
**Status**: ? Implementation Complete  
**Build**: ? Successful  
**Ready for Testing**: Yes
