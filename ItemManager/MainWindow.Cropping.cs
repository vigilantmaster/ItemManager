using System;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Animation;
using System.Windows.Controls;

namespace ItemManager
{
 public partial class MainWindow
 {
 private Border? _overlayPanel;
 private Storyboard? _dashAnimation;
 private bool _isCropModeActive = false;
 private Border? _cropActiveBorder;

 private void InitializeCropOverlay()
 {
 // Create overlay and active border elements
 var parentPanel = ImageCanvas.Parent as Panel;
 if (parentPanel == null) return;

 _overlayPanel = new Border
 {
 Background = new SolidColorBrush(Color.FromArgb(160,0,0,0)),
 CornerRadius = new CornerRadius(4),
 Padding = new Thickness(8),
 Visibility = Visibility.Collapsed,
 HorizontalAlignment = HorizontalAlignment.Stretch,
 Child = new TextBlock
 {
 Text = LocalizedStrings.CropOverlayText,
 Foreground = (Brush)FindResource("ForegroundBrush"),
 FontWeight = FontWeights.Bold,
 TextWrapping = TextWrapping.Wrap
 }
 };

 _cropActiveBorder = new Border
 {
 BorderBrush = new SolidColorBrush(Colors.Orange),
 BorderThickness = new Thickness(2),
 CornerRadius = new CornerRadius(6),
 Opacity =0.0,
 Visibility = Visibility.Collapsed,
 IsHitTestVisible = false
 };

 int index = parentPanel.Children.IndexOf(ImageCanvas);
 if (index >=0)
 {
 parentPanel.Children.Insert(index +1, _overlayPanel);
 parentPanel.Children.Insert(index +2, _cropActiveBorder);
 }
 else
 {
 parentPanel.Children.Add(_overlayPanel);
 parentPanel.Children.Add(_cropActiveBorder);
 }

 // Prepare dash animation for CropRectangle stroke offset
 DoubleAnimation dashAnim = new DoubleAnimation
 {
 From =0,
 To =16,
 Duration = new Duration(TimeSpan.FromSeconds(0.8)),
 RepeatBehavior = RepeatBehavior.Forever
 };
 _dashAnimation = new Storyboard();
 _dashAnimation.Children.Add(dashAnim);
 // When Storyboard.Target is set at runtime we must use SetTarget later
 Storyboard.SetTargetProperty(dashAnim, new PropertyPath("StrokeDashOffset"));
 }

 private void EnterCropMode()
 {
 if (_isCropModeActive) return;
 _isCropModeActive = true;
 StatusHint.Text = LocalizedStrings.CropHintStart;
 if (_overlayPanel != null) _overlayPanel.Visibility = Visibility.Visible;
 if (_cropActiveBorder != null)
 {
 // Position the border around the ImageCanvas container
 _cropActiveBorder.Visibility = Visibility.Visible;
 _cropActiveBorder.Opacity =0.9;
 // Stretch to parent
 _cropActiveBorder.HorizontalAlignment = HorizontalAlignment.Stretch;
 _cropActiveBorder.VerticalAlignment = VerticalAlignment.Stretch;
 }
 // Show dashed rectangle to indicate crop mode is on
 CropRectangle.StrokeDashArray = new DoubleCollection() {6,4 };
 CropRectangle.Visibility = Visibility.Visible;
 // Start dash animation and bind target
 if (_dashAnimation != null && _dashAnimation.Children.Count >0)
 {
 var anim = _dashAnimation.Children[0];
 Storyboard.SetTarget(anim, CropRectangle);
 _dashAnimation.Begin();
 }
 // Register ESC key handler
 this.PreviewKeyDown += MainWindow_PreviewKeyDown_CancelCrop;
 // Update enter/exit button content if present
 var btn = this.FindName("BtnEnterCropMode") as Button;
 if (btn != null) btn.Content = "Disable Crop";
 }

 private void ExitCropMode()
 {
 if (!_isCropModeActive) return;
 _isCropModeActive = false;
 StatusHint.Text = string.Empty;
 if (_overlayPanel != null) _overlayPanel.Visibility = Visibility.Collapsed;
 if (_cropActiveBorder != null)
 {
 _cropActiveBorder.Visibility = Visibility.Collapsed;
 _cropActiveBorder.Opacity =0.0;
 }
 CropRectangle.Visibility = Visibility.Collapsed;
 _dashAnimation?.Stop();
 this.PreviewKeyDown -= MainWindow_PreviewKeyDown_CancelCrop;
 var btn = this.FindName("BtnEnterCropMode") as Button;
 if (btn != null) btn.Content = "Enable Crop";
 }

 // Scan mode methods (separate from crop mode)
 private void EnterScanMode()
 {
     // Exit crop mode first to avoid conflicts
     if (_isCropModeActive)
     {
         ExitCropMode();
     }

     if (_isScanModeActive) return;
     
     _isScanModeActive = true;
     _scanRect = Rect.Empty;
     
     // Show scan rectangle (green)
     var scanRect = this.FindName("ScanRectangle") as System.Windows.Shapes.Rectangle;
     if (scanRect != null)
     {
         scanRect.Visibility = Visibility.Collapsed; // Will be shown when user draws
     }
     
     ImageCanvas.Cursor = System.Windows.Input.Cursors.Cross;
     StatusHint.Text = "?? Click and drag to select the text area to scan";
     
     System.Diagnostics.Debug.WriteLine("[Scan] Entered scan mode");
 }

 private void ExitScanMode()
 {
     if (!_isScanModeActive) return;
     
     _isScanModeActive = false;
     _scanRect = Rect.Empty;
     _isScanDrawing = false;
     
     // Hide scan rectangle
     var scanRect = this.FindName("ScanRectangle") as System.Windows.Shapes.Rectangle;
     if (scanRect != null)
     {
         scanRect.Visibility = Visibility.Collapsed;
     }
     
     ImageCanvas.Cursor = System.Windows.Input.Cursors.Arrow;
     StatusHint.Text = string.Empty;
     
     System.Diagnostics.Debug.WriteLine("[Scan] Exited scan mode");
 }

 private void MainWindow_PreviewKeyDown_CancelCrop(object? sender, System.Windows.Input.KeyEventArgs e)
 {
 if (e.Key == System.Windows.Input.Key.Escape)
 {
 if (_isCropping)
 {
 // If actively dragging, cancel that selection
 _isCropping = false;
 ImgPreview.ReleaseMouseCapture();
 _cropRect = Rect.Empty;
 }
 if (_isScanDrawing)
 {
 // If actively dragging scan selection, cancel it
 _isScanDrawing = false;
 ImgPreview.ReleaseMouseCapture();
 _scanRect = Rect.Empty;
 }
 // Exit both modes when Esc pressed
 ExitCropMode();
 ExitScanMode();
 e.Handled = true;
 }
 }
 }
}
