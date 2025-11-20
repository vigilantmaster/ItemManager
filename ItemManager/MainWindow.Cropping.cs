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

 private void InitializeCropOverlay()
 {
 // Create overlay panel dynamically and add to ImageCanvas's parent stackpanel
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

 // Place overlay after canvas in the same panel
 int index = parentPanel.Children.IndexOf(ImageCanvas);
 if (index >=0)
 {
 parentPanel.Children.Insert(index +1, _overlayPanel);
 }
 else
 {
 parentPanel.Children.Add(_overlayPanel);
 }

 // Prepare dash animation for CropRectangle stroke
 DoubleAnimation dashAnim = new DoubleAnimation
 {
 From =0,
 To =16,
 Duration = new Duration(TimeSpan.FromSeconds(0.8)),
 RepeatBehavior = RepeatBehavior.Forever
 };
 _dashAnimation = new Storyboard();
 _dashAnimation.Children.Add(dashAnim);
 Storyboard.SetTarget(dashAnim, CropRectangle);
 Storyboard.SetTargetProperty(dashAnim, new PropertyPath("StrokeDashOffset"));
 }

 private void ActivateCropMode()
 {
 if (StatusHint != null) StatusHint.Text = LocalizedStrings.CropHintStart;
 if (_overlayPanel != null) _overlayPanel.Visibility = Visibility.Visible;
 CropRectangle.StrokeDashArray = new DoubleCollection() {4,4 };
 CropRectangle.Visibility = Visibility.Visible;
 _dashAnimation?.Begin();
 this.PreviewKeyDown += MainWindow_PreviewKeyDown_CancelCrop;
 }

 private void DeactivateCropMode()
 {
 if (StatusHint != null) StatusHint.Text = string.Empty;
 if (_overlayPanel != null) _overlayPanel.Visibility = Visibility.Collapsed;
 CropRectangle.Visibility = Visibility.Collapsed;
 _dashAnimation?.Stop();
 this.PreviewKeyDown -= MainWindow_PreviewKeyDown_CancelCrop;
 }

 private void MainWindow_PreviewKeyDown_CancelCrop(object? sender, System.Windows.Input.KeyEventArgs e)
 {
 if (e.Key == System.Windows.Input.Key.Escape && _isCropping)
 {
 _isCropping = false;
 ImgPreview.ReleaseMouseCapture();
 CropRectangle.Visibility = Visibility.Collapsed;
 _cropRect = Rect.Empty;
 if (StatusHint != null) StatusHint.Text = string.Empty;
 e.Handled = true;
 }
 }
 }
}
