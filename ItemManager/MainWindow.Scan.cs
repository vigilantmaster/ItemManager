using System;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Input;
using System.Windows.Controls;

namespace ItemManager
{
    /// <summary>
    /// Scan mode functionality - handles OCR text selection workflow.
    /// Separate from crop mode to avoid interference between workflows.
    /// </summary>
    public partial class MainWindow
    {
        // Scan mode state (separate from crop mode)
        private Rect _scanRect;
        private bool _isScanModeActive = false;
        private bool _isScanDrawing = false;
        private Point _scanStartPoint;

        /// <summary>
        /// Enters scan selection mode for OCR text extraction.
        /// Shows green rectangle for text area selection.
        /// </summary>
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
            
            ImageCanvas.Cursor = Cursors.Cross;
            StatusHint.Text = "Click and drag to select the text area to scan";
            
            System.Diagnostics.Debug.WriteLine("[Scan] Entered scan mode");
        }

        /// <summary>
        /// Exits scan selection mode and clears scan rectangle.
        /// </summary>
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
            
            ImageCanvas.Cursor = Cursors.Arrow;
            StatusHint.Text = string.Empty;
            
            System.Diagnostics.Debug.WriteLine("[Scan] Exited scan mode");
        }

        /// <summary>
        /// Handles mouse button down for scan rectangle drawing.
        /// Called from main mouse handler when in scan mode.
        /// </summary>
        private void HandleScanMouseDown(Point position)
        {
            if (!_isScanModeActive) return;

            _isScanDrawing = true;
            _scanStartPoint = position;
            _scanRect = new Rect(position, new Size(0, 0));
            
            var scanRect = this.FindName("ScanRectangle") as System.Windows.Shapes.Rectangle;
            if (scanRect != null)
            {
                scanRect.Visibility = Visibility.Visible;
            }
        }

        /// <summary>
        /// Handles mouse move for scan rectangle drawing.
        /// Called from main mouse handler when in scan mode.
        /// </summary>
        private void HandleScanMouseMove(Point position)
        {
            if (!_isScanDrawing) return;

            _scanRect = new Rect(_scanStartPoint, position);
            
            var scanRect = this.FindName("ScanRectangle") as System.Windows.Shapes.Rectangle;
            if (scanRect != null)
            {
                Canvas.SetLeft(scanRect, _scanRect.X);
                Canvas.SetTop(scanRect, _scanRect.Y);
                scanRect.Width = _scanRect.Width;
                scanRect.Height = _scanRect.Height;
            }
        }

        /// <summary>
        /// Handles mouse button up for scan rectangle drawing.
        /// Called from main mouse handler when in scan mode.
        /// </summary>
        private void HandleScanMouseUp()
        {
            if (!_isScanDrawing) return;

            _isScanDrawing = false;
            
            if (_scanRect.Width > 5 && _scanRect.Height > 5)
            {
                BtnScanName.Content = "Scan Selected Area";
                BtnScanName.Background = (Brush)FindResource("AccentBrush");
                StatusHint.Text = "Text area selected. Click 'Scan Selected Area' to extract text.";
            }
        }
    }
}
