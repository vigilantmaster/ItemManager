# ?? SCAN SELECTION FIX - Separate Crop and Scan Modes

## ? **ISSUES IDENTIFIED:**

### **Issue 1: Text Detection Uses Wrong OCR** ?
**Problem:**
- `PerformOcrScanAsync()` uses old `OcrHelper` class
- Doesn't respect selected OCR provider from dropdown
- Always uses Tesseract regardless of selection
- User selects Gemini/Llama but Tesseract runs

**Code Location:**
```csharp
// Line 1336-1338 in MainWindow.Actions.cs
if (_ocrHelper == null)
{
    _ocrHelper = new OcrHelper();  // ? Always Tesseract!
}
```

### **Issue 2: Crop and Scan Share Same Rectangle** ?
**Problem:**
- Crop mode and scan mode use same `_cropRect` and `CropRectangle`
- When cropping image, scan selection box appears
- Can't make scan selection when crop box is visible
- Two different workflows interfere with each other

**Symptoms:**
- Click "Scan" button
- Try to draw selection
- Old crop rectangle shows up
- Can't make new selection
- Confusing UX

---

## ? **THE FIX:**

### **Fix 1: Use Selected OCR Provider** ?

**What needs to change:**
1. Get selected provider from dropdown
2. Use `OcrClientFactory` instead of `OcrHelper`
3. Respect user's OCR provider choice
4. Use proper async pattern

**Updated code:**
```csharp
private async Task PerformOcrScanAsync()
{
    Window? progressWindow = null;
    try
    {
        // Get selected OCR provider
        if (CmbOcrProvider.SelectedItem is not OcrProviderStatus selectedProvider)
        {
            MessageBox.Show("Please select an OCR provider first.");
            return;
        }

        if (!selectedProvider.IsAvailable)
        {
            MessageBox.Show($"Provider {selectedProvider.DisplayName} is not available.");
            return;
        }

        // Show progress
        progressWindow = new Window { ... };
        progressWindow.Show();

        // Prepare bitmap
        BitmapSource? bitmapSource = ImgPreview.Source as BitmapSource ?? _originalImage;
        if (bitmapSource == null) return;
        
        if (!bitmapSource.IsFrozen && bitmapSource.CanFreeze)
            bitmapSource.Freeze();

        BitmapSource scanSource = bitmapSource;

        // Handle crop/scan selection
        if (_scanRect.Width > 0)  // ? Use separate _scanRect
        {
            // Crop to selected area
            var cropped = new CroppedBitmap(bitmapSource, 
                new Int32Rect((int)_scanRect.X, (int)_scanRect.Y, 
                             (int)_scanRect.Width, (int)_scanRect.Height));
            if (cropped.CanFreeze) cropped.Freeze();
            scanSource = cropped;
        }

        // ? Use OcrClientFactory with selected provider
        var ocrClient = OcrClientFactory.CreateClient(selectedProvider.Provider);
        
        // Run OCR
        var resultText = await Task.Run(async () =>
        {
            try
            {
                return await ocrClient.ExtractTextFromImageAsync(scanSource);
            }
            catch (Exception ex)
            {
                return $"[ERROR: {ex.Message}]";
            }
        });

        progressWindow.Close();

        // Handle result
        if (!string.IsNullOrWhiteSpace(resultText))
        {
            TxtName.Text = resultText.Trim();
            TxtName.Focus();
            TxtName.SelectAll();
        }
    }
    finally
    {
        progressWindow?.Close();
    }
}
```

---

### **Fix 2: Separate Crop and Scan Rectangles** ?

**What needs to change:**
1. Create separate fields for crop vs scan
2. Separate visual rectangles
3. Separate mode flags
4. Clear distinction between workflows

**New fields:**
```csharp
// Crop mode (for cropping/editing image)
private Rect _cropRect;
private bool _isCropModeActive = false;
// UI: CropRectangle (red dashed)

// Scan mode (for OCR selection)
private Rect _scanRect;
private bool _isScanModeActive = false;
// UI: ScanRectangle (green dashed - NEW!)
```

**Update XAML:**
```xaml
<!-- Existing crop rectangle -->
<Rectangle x:Name="CropRectangle"
           Stroke="Red"
           StrokeDashArray="4 2"
           StrokeThickness="2"
           Fill="Transparent"
           Visibility="Collapsed"/>

<!-- NEW: Scan rectangle for OCR -->
<Rectangle x:Name="ScanRectangle"
           Stroke="LimeGreen"
           StrokeDashArray="4 2"
           StrokeThickness="3"
           Fill="Transparent"
           Visibility="Collapsed"/>
```

**Mode management:**
```csharp
private void EnterScanMode()
{
    // Exit crop mode first
    ExitCropMode();
    
    _isScanModeActive = true;
    _scanRect = Rect.Empty;
    ScanRectangle.Visibility = Visibility.Collapsed;
    
    ImgCanvas.Cursor = Cursors.Cross;
    StatusHint.Text = "?? Draw a box around the text to scan";
}

private void ExitScanMode()
{
    _isScanModeActive = false;
    _scanRect = Rect.Empty;
    ScanRectangle.Visibility = Visibility.Collapsed;
    
    ImgCanvas.Cursor = Cursors.Arrow;
}
```

**Mouse handlers:**
```csharp
private void ImgCanvas_MouseLeftButtonDown(object sender, MouseButtonEventArgs e)
{
    Point clickPoint = e.GetPosition(ImgCanvas);

    if (_isCropModeActive)
    {
        // Handle crop mode
        _isCropping = true;
        _cropStartPoint = clickPoint;
        _cropRect = new Rect(clickPoint, new Size(0, 0));
        CropRectangle.Visibility = Visibility.Visible;
    }
    else if (_isScanModeActive)
    {
        // Handle scan mode
        _isScanDrawing = true;
        _scanStartPoint = clickPoint;
        _scanRect = new Rect(clickPoint, new Size(0, 0));
        ScanRectangle.Visibility = Visibility.Visible;
    }
}

private void ImgCanvas_MouseMove(object sender, MouseEventArgs e)
{
    if (_isCropping && e.LeftButton == MouseButtonState.Pressed)
    {
        // Update crop rectangle
        Point current = e.GetPosition(ImgCanvas);
        _cropRect = new Rect(_cropStartPoint, current);
        
        Canvas.SetLeft(CropRectangle, _cropRect.X);
        Canvas.SetTop(CropRectangle, _cropRect.Y);
        CropRectangle.Width = _cropRect.Width;
        CropRectangle.Height = _cropRect.Height;
    }
    else if (_isScanDrawing && e.LeftButton == MouseButtonState.Pressed)
    {
        // Update scan rectangle
        Point current = e.GetPosition(ImgCanvas);
        _scanRect = new Rect(_scanStartPoint, current);
        
        Canvas.SetLeft(ScanRectangle, _scanRect.X);
        Canvas.SetTop(ScanRectangle, _scanRect.Y);
        ScanRectangle.Width = _scanRect.Width;
        ScanRectangle.Height = _scanRect.Height;
    }
}

private void ImgCanvas_MouseLeftButtonUp(object sender, MouseButtonEventArgs e)
{
    if (_isCropping)
    {
        _isCropping = false;
        
        if (_cropRect.Width > 5 && _cropRect.Height > 5)
        {
            BtnCropImage.IsEnabled = true;
            BtnClearSelection.Visibility = Visibility.Visible;
            StatusHint.Text = "? Crop area selected. Click 'Crop Image' to crop.";
        }
    }
    else if (_isScanDrawing)
    {
        _isScanDrawing = false;
        
        if (_scanRect.Width > 5 && _scanRect.Height > 5)
        {
            BtnScanName.Content = "?? Scan Selected Area";
            BtnScanName.Background = (Brush)FindResource("AccentBrush");
            StatusHint.Text = "? Text area selected. Click 'Scan Selected Area' to extract text.";
        }
    }
}
```

---

## ?? **BUTTON BEHAVIOR:**

### **"??? Crop" Button:**
- Enters crop mode
- Shows red dashed rectangle
- Used for image editing
- When done: crops image permanently

### **"?? Scan" Button:**
- First click: Enters scan mode OR auto-detects
- Shows green dashed rectangle
- Used for OCR text selection
- When done: extracts text (doesn't modify image)

### **Clear Separation:**
```
Crop Mode:          Scan Mode:
?????????????????  ?????????????????
Red rectangle       Green rectangle
_cropRect           _scanRect
_isCropModeActive   _isScanModeActive
CropRectangle       ScanRectangle
For editing image   For selecting text
Modifies image      Doesn't modify image
```

---

## ?? **COMPLETE CHANGES NEEDED:**

### **1. Add New Fields:**
```csharp
// In MainWindow.Actions.cs partial class
private Rect _scanRect;
private bool _isScanModeActive = false;
private bool _isScanDrawing = false;
private Point _scanStartPoint;
```

### **2. Add XAML Element:**
```xaml
<!-- In MainWindow.xaml, inside ImgCanvas -->
<Rectangle x:Name="ScanRectangle"
           Stroke="LimeGreen"
           StrokeDashArray="4 2"
           StrokeThickness="3"
           Fill="Transparent"
           Visibility="Collapsed"/>
```

### **3. Update Methods:**
- `BtnScanName_Click` - Enter scan mode instead of crop mode
- `PerformOcrScanAsync` - Use `_scanRect` and selected provider
- `AutoDetectTextArea` - Use `_scanRect` and `ScanRectangle`
- Mouse handlers - Support both modes

### **4. Update DetectTextBoundingBox:**
```csharp
// Use selected provider for detection too
private async Task<Rect> DetectTextBoundingBox(BitmapSource bitmap)
{
    // Get selected provider
    var selectedProvider = CmbOcrProvider.SelectedItem as OcrProviderStatus;
    if (selectedProvider == null || !selectedProvider.IsAvailable)
    {
        return Rect.Empty;
    }

    // Use the selected OCR client for detection
    var ocrClient = OcrClientFactory.CreateClient(selectedProvider.Provider);
    
    // Run detection using the OCR provider
    // (implementation depends on provider capabilities)
    ...
}
```

---

## ? **EXPECTED BEHAVIOR AFTER FIX:**

### **Crop Workflow:**
1. Click "??? Crop" button
2. Red dashed rectangle appears
3. Draw crop area
4. Click "Crop Image"
5. Image is cropped
6. Crop rectangle disappears

### **Scan Workflow:**
1. Select OCR provider (Tesseract/Gemini/Llama)
2. Click "?? Scan" button
3. Choose: Auto-detect, Manual, or Full image
4. If manual: Green dashed rectangle appears
5. Draw scan area
6. Click "?? Scan Selected Area"
7. **Selected OCR provider runs** (respects choice!)
8. Text extracted to Name field
9. Scan rectangle disappears
10. Image unchanged (not cropped)

---

## ?? **WHY THIS MATTERS:**

**Problem 1 (Wrong OCR):**
- User selects Gemini (better accuracy)
- But Tesseract runs instead
- Poor OCR results
- User thinks Gemini doesn't work
- Actually Tesseract was running!

**Problem 2 (Shared Rectangle):**
- User wants to scan text
- Old crop rectangle appears
- Can't draw new selection
- Workflow blocked
- Confusing and frustrating

**After Fix:**
- ? OCR provider selection works
- ? Gemini/Llama actually run when selected
- ? Crop and scan are independent
- ? Clear visual distinction (red vs green)
- ? Both workflows work smoothly

---

## ?? **IMPLEMENTATION STEPS:**

1. Add new scan rectangle fields
2. Add ScanRectangle XAML element
3. Create EnterScanMode/ExitScanMode methods
4. Update mouse handlers for both modes
5. Fix PerformOcrScanAsync to use selected provider
6. Fix AutoDetectTextArea to use scan rectangle
7. Update BtnScanName_Click to enter scan mode
8. Test both workflows independently
9. Verify OCR provider selection works

---

**This fix separates the two workflows completely and ensures the selected OCR provider is actually used!** ??
