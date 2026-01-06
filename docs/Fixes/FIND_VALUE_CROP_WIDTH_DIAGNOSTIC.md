# Find Value Crop Width Issue - Diagnostic Guide

## Current Problem
The cropped area on the Find Value tab is "too narrow" - the crop is selecting a smaller/narrower area than what was visually selected with the rectangle.

## Understanding the Issue

### Coordinate System Flow
```
User draws rectangle on Canvas
       ?
Rectangle coordinates: (x, y, width, height) in Canvas pixels
       ?
Scale to bitmap coordinates
       ?
Crop bitmap at calculated coordinates
```

### Key Question: What's the Display Size?

The scale factor depends on knowing the correct display size:
```
scaleX = bitmapWidth / displayWidth
scaleY = bitmapHeight / displayHeight
```

**If displayWidth is wrong, the scale is wrong, and the crop is wrong.**

## Potential Causes

### Cause 1: ActualWidth/ActualHeight Not Set
**Symptom:** Crop is much narrower than expected  
**Reason:** `ActualWidth` and `ActualHeight` are 0 or NaN because layout hasn't completed  
**Fix Applied:** Fallback to explicit `Width` and `Height` properties

### Cause 2: Canvas Size ? Image Size
**Symptom:** Crop is offset or wrong size  
**Reason:** Canvas and Image have different dimensions, but we assume they're the same  
**Check:** Verify in debug logs that Canvas.Width == ImgPreview.Width

### Cause 3: Wrong Reference Point
**Symptom:** Crop rectangle draws correctly but crops wrong area  
**Reason:** Using Canvas dimensions when should use Image dimensions (or vice versa)  
**Fix:** Use Image dimensions since crop rect is visually relative to image

## Debug Output to Check

When you click the Crop button, look for these lines in the Output window:

```
[FindValue Crop] Bitmap: 1920x1080, Display: 800x450
[FindValue Crop] Canvas: 800x450, Canvas Actual: 800x450
[FindValue Crop] Image: 800x450, Image Actual: 800x450
[FindValue Crop] CropRect: X=100, Y=100, Width=200, Height=150
[FindValue Crop] Calculated crop area: x=240, y=240, width=480, height=360
```

### What to Look For:

1. **Display dimensions match?**
   - Canvas.Width == Image.Width? Should be YES
   - Canvas.ActualWidth == Image.ActualWidth? Should be YES
   - If not, the sizing logic has a problem

2. **Scale calculation correct?**
   ```
   Expected scale = Bitmap / Display
   Example: 1920 / 800 = 2.4x
   ```

3. **Crop area calculation correct?**
   ```
   CropRect.X * scaleX = Bitmap X
   Example: 100 * 2.4 = 240
   ```

4. **Final crop dimensions reasonable?**
   - If you selected ~25% of image width, crop width should be ~25% of bitmap width
   - If crop width is much smaller (e.g., 10%), the scale is wrong

## Current Implementation

### Display Size Priority (New):
```csharp
// 1. Try Image ActualWidth/Height (most accurate if layout complete)
displayWidth = ImgPreviewFindValue.ActualWidth;
displayHeight = ImgPreviewFindValue.ActualHeight;

// 2. Fallback to explicit Width/Height
if (displayWidth <= 0) {
    displayWidth = ImgPreviewFindValue.Width;
    displayHeight = ImgPreviewFindValue.Height;
}

// 3. Fallback to Canvas dimensions
if (displayWidth <= 0) {
    displayWidth = ImageCanvasFindValue.Width;
    displayHeight = ImageCanvasFindValue.Height;
}
```

### Why This Should Work:
- Image and Canvas are sized to the same dimensions (see code below)
- Using Image dimensions directly maps visual selection to crop area
- Fallbacks ensure we always have valid dimensions

## Where Dimensions Are Set

### In `FindValueTab_GotFocus`:
```csharp
ImageCanvasFindValue.Width = displayWidth;
ImageCanvasFindValue.Height = displayHeight;
ImgPreviewFindValue.Width = displayWidth;
ImgPreviewFindValue.Height = displayHeight;
```

### In `BtnFreezeCaptureFindValue_Click`:
```csharp
ImageCanvasFindValue.Width = displayWidth;
ImageCanvasFindValue.Height = displayHeight;
ImgPreviewFindValue.Width = displayWidth;
ImgPreviewFindValue.Height = displayHeight;
```

### In `BtnChooseFileFindValue_Click`:
```csharp
ImageCanvasFindValue.Width = displayWidth;
ImageCanvasFindValue.Height = displayHeight;
ImgPreviewFindValue.Width = displayWidth;
ImgPreviewFindValue.Height = displayHeight;
```

**All three methods set both Canvas and Image to the same dimensions.**

## Testing Steps

### Test 1: Verify Dimensions
1. Load an image on Find Value tab
2. Open Debug Output window (View ? Output)
3. Enable crop mode
4. Draw a selection (anywhere)
5. Click Crop button
6. **Check output:** Do Canvas and Image dimensions match?

### Test 2: Visual Verification
1. Load a test image with clear features (e.g., text, logos)
2. Draw rectangle around a specific feature
3. Measure rectangle visually (e.g., covers 1/4 of image width)
4. Click Crop
5. **Check result:** Does cropped image contain that feature at same relative size?

### Test 3: Math Check
1. Note the original image dimensions (e.g., 1920x1080)
2. Note the display dimensions from debug output (e.g., 800x450)
3. Calculate expected scale: 1920/800 = 2.4x, 1080/450 = 2.4x
4. Draw a 200px wide rectangle on screen
5. Expected crop width: 200 * 2.4 = 480 pixels
6. **Check debug output:** Does "Calculated crop area" show width ? 480?

## Common Scenarios

### Scenario A: "Crop is half the width it should be"
**Diagnosis:** Scale factor is 2x what it should be  
**Likely Cause:** Using wrong display dimension (maybe Canvas Actual when should use explicit Width)  
**Fix:** Ensure all dimension sources agree

### Scenario B: "Crop is in wrong location"
**Diagnosis:** Coordinate offset issue  
**Likely Cause:** Mixing coordinate systems (Canvas vs Image)  
**Status:** Already fixed by using Canvas for mouse input

### Scenario C: "Crop cuts off edges"
**Diagnosis:** Clamping is too aggressive  
**Likely Cause:** Bounds checking reduces crop area  
**Check:** Look at "Calculated crop area" vs "Final crop area after clamping"

## If Issue Persists

### Collect This Information:
1. Original bitmap size (from debug output)
2. Display dimensions (Canvas and Image, both Actual and explicit)
3. Crop rectangle coordinates (from debug output)
4. Calculated crop area (from debug output)
5. Final clamped crop area (from debug output)
6. Visual description of what's wrong (e.g., "1/4 width instead of 1/2 width")

### Try This Experiment:
```csharp
// Temporarily add this debug output right before creating CroppedBitmap:
System.Diagnostics.Debug.WriteLine($"[TEST] About to crop:");
System.Diagnostics.Debug.WriteLine($"  Bitmap: {currentBitmap.PixelWidth}x{currentBitmap.PixelHeight}");
System.Diagnostics.Debug.WriteLine($"  Display used: {displayWidth}x{displayHeight}");
System.Diagnostics.Debug.WriteLine($"  Crop rect on canvas: {_cropRectFindValue}");
System.Diagnostics.Debug.WriteLine($"  Scale: {scaleX}x{scaleY}");
System.Diagnostics.Debug.WriteLine($"  Crop rect in pixels: ({x}, {y}, {width}, {height})");
```

This will show exactly what's being calculated and where the problem is.

## Expected Behavior

### Example Calculation:
```
Bitmap: 1920x1080 pixels
Display: 800x450 pixels
Scale: 2.4x

User draws rectangle:
  Canvas coords: (100, 100, 400, 300)
  
Calculation:
  x = 100 * 2.4 = 240
  y = 100 * 2.4 = 240
  width = 400 * 2.4 = 960
  height = 300 * 2.4 = 720
  
Crop area: (240, 240, 960, 720) in bitmap pixels

Result:
  - Starts at 12.5% across (240/1920)
  - Starts at 22% down (240/1080)
  - Width is 50% of image (960/1920)
  - Height is 67% of image (720/1080)
```

The cropped image should show the same visual region that was inside the rectangle.

## Solution History

### Attempt 1: Use Canvas coordinates everywhere
- Fixed rectangle drawing offset
- But didn't fix crop calculation

### Attempt 2: Use Canvas ActualWidth for scaling
- Should work if Canvas.ActualWidth == Image.ActualWidth
- Might fail if ActualWidth not set yet

### Attempt 3 (Current): Use Image dimensions with fallbacks
- Most direct: Image dims map to visual selection
- Multiple fallbacks ensure valid dimensions
- Added comprehensive debug logging

---

**Next Steps:**
1. Test with current implementation
2. Check debug output for all dimension values
3. If still wrong, collect diagnostic info and analyze scale calculation
4. May need to add temporary `UpdateLayout()` call before getting ActualWidth

**Status:** Testing required to determine if current fix resolves the issue.
