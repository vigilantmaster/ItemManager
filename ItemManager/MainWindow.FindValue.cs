using System;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media.Imaging;

namespace ItemManager
{
    /// <summary>
    /// MainWindow partial class for Find Value tab functionality
    /// </summary>
    public partial class MainWindow
    {
        private GeminiHelper? _geminiHelper;
        private string _lastGeminiResponse = string.Empty;
        private string _extractedValue = string.Empty;
        private bool _isGeminiSearching = false;

        // Shared image state between Submit New Item and Find Value tabs
        private class SharedImageState
        {
            public BitmapSource? CurrentImage { get; set; }
            public BitmapSource? OriginalImage { get; set; }
            public Rect CropRect { get; set; }
            public bool IsWebcamActive { get; set; }
            public string? ImagePath { get; set; }
            public bool IsCropModeActive { get; set; }
            public bool KeepCropSelection { get; set; }
        }

        private SharedImageState _sharedImageState = new SharedImageState();

        private void InitializeGemini()
        {
            try
            {
                string apiKey = Properties.Settings.Default.GeminiApiKey ?? string.Empty;
                if (!string.IsNullOrWhiteSpace(apiKey))
                {
                    _geminiHelper = new GeminiHelper(apiKey);
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Failed to initialize Gemini: {ex.Message}");
            }
        }

        private bool EnsureGeminiConfigured()
        {
            // Check if we already have a valid API key
            string apiKey = Properties.Settings.Default.GeminiApiKey ?? string.Empty;
            if (!string.IsNullOrWhiteSpace(apiKey))
            {
                if (_geminiHelper == null)
                {
                    _geminiHelper = new GeminiHelper(apiKey);
                }
                return true;
            }

            // Show setup dialog
            var setupDialog = new Views.GeminiSetupDialog
            {
                Owner = this
            };

            bool? result = setupDialog.ShowDialog();

            if (result == true && setupDialog.KeyWasSaved)
            {
                // Reinitialize with new key
                InitializeGemini();
                return _geminiHelper != null;
            }

            return false;
        }

        private void BtnGoToFindValue_Click(object sender, RoutedEventArgs e)
        {
            // Save current state from Submit New Item tab
            SaveSubmitTabState();
            
            // Switch to Find Value tab
            var tabControl = (TabControl)this.FindName("MainTabControl");
            if (tabControl != null)
            {
                tabControl.SelectedIndex = 1; // Find Value tab
            }

            // Trigger automatic search if internet is available
            if (GeminiHelper.IsInternetAvailable() && _sharedImageState.CurrentImage != null)
            {
                _ = PerformValueSearch();
            }
        }

        private void SaveSubmitTabState()
        {
            // Save the current image state
            if (ImgPreview.Source is BitmapSource currentImage)
            {
                _sharedImageState.CurrentImage = currentImage;
            }
            
            _sharedImageState.OriginalImage = _originalImage;
            _sharedImageState.CropRect = _cropRect;
            _sharedImageState.IsWebcamActive = _isWebcamRunning;
            _sharedImageState.ImagePath = _selectedImagePath;
            _sharedImageState.IsCropModeActive = _isCropping;
            _sharedImageState.KeepCropSelection = ChkKeepCropSelection?.IsChecked ?? true;
        }

        private void RestoreSubmitTabState()
        {
            // Restore the image state to Submit New Item tab
            if (_sharedImageState.CurrentImage != null)
            {
                ImgPreview.Source = _sharedImageState.CurrentImage;
            }
            
            _originalImage = _sharedImageState.OriginalImage;
            _cropRect = _sharedImageState.CropRect;
            _selectedImagePath = _sharedImageState.ImagePath;
            _isCropping = _sharedImageState.IsCropModeActive;
            
            // Restore crop mode UI state
            if (_isCropping)
            {
                BtnEnterCropMode.Content = "Disable Crop Mode";
                
                // If there's a crop selection, show it
                if (!_cropRect.IsEmpty)
                {
                    CropRectangle.Visibility = Visibility.Visible;
                    Canvas.SetLeft(CropRectangle, _cropRect.X);
                    Canvas.SetTop(CropRectangle, _cropRect.Y);
                    CropRectangle.Width = _cropRect.Width;
                    CropRectangle.Height = _cropRect.Height;
                    
                    BtnCropImage.Visibility = Visibility.Visible;
                    BtnCropImage.IsEnabled = true;
                    BtnClearSelection.Visibility = Visibility.Visible;
                }
            }
            else
            {
                BtnEnterCropMode.Content = "Enable Crop Mode";
            }
            
            // Sync "Keep crop selection" checkbox
            if (ChkKeepCropSelection != null)
            {
                ChkKeepCropSelection.IsChecked = _sharedImageState.KeepCropSelection;
            }
            
            // Note: Webcam state is handled separately to avoid conflicts
        }

        private void SubmitTab_GotFocus(object sender, RoutedEventArgs e)
        {
            // Save Find Value tab state when switching back to Submit tab
            if (_isCroppingFindValue)
            {
                _sharedImageState.IsCropModeActive = _isCroppingFindValue;
                _sharedImageState.CropRect = _cropRectFindValue;
                _sharedImageState.OriginalImage = _originalImageFindValue;
                _sharedImageState.KeepCropSelection = ChkKeepCropSelectionFindValue?.IsChecked ?? true;
            }
            
            if (ImgPreviewFindValue.Source is BitmapSource currentImage)
            {
                _sharedImageState.CurrentImage = currentImage;
            }
            
            // Restore Submit tab state
            RestoreSubmitTabState();
            
            System.Diagnostics.Debug.WriteLine("[Submit] Tab focus - state restored from Find Value");
        }

        private void FindValueTab_GotFocus(object sender, RoutedEventArgs e)
        {
            System.Diagnostics.Debug.WriteLine("[FindValue] Tab got focus");
            
            // Don't re-sync if we're already on this tab with active crop selection
            if (_isCroppingFindValue && !_cropRectFindValue.IsEmpty)
            {
                System.Diagnostics.Debug.WriteLine("[FindValue] Already on tab with active crop selection - preserving state");
                return;
            }
            
            // Don't re-sync if we have a cropped image (Reset button is visible)
            if (BtnResetCropFindValue != null && BtnResetCropFindValue.Visibility == Visibility.Visible && ImgPreviewFindValue.Source != null)
            {
                System.Diagnostics.Debug.WriteLine("[FindValue] Already on tab with cropped image - preserving state");
                return;
            }
            
            // DON'T sync crop rectangle coordinates - let each tab be independent
            // Only sync: crop mode enabled state and the actual image
            
            // Load state from Submit tab
            SaveSubmitTabState();
            
            // Sync camera list if not already populated
            if (CboCamerasFindValue.Items.Count == 0 && CboCameras.Items.Count > 0)
            {
                foreach (var item in CboCameras.Items)
                {
                    CboCamerasFindValue.Items.Add(item);
                }
                CboCamerasFindValue.SelectedIndex = CboCameras.SelectedIndex;
            }
            
            // Sync webcam state from Submit tab
            if (_sharedImageState.IsWebcamActive && _isWebcamRunning)
            {
                // Webcam is running in Submit tab, show the same in Find Value tab
                BtnCaptureWebcamFindValue.Content = "Stop Webcam";
                BtnFreezeCaptureFindValue.Visibility = Visibility.Visible;
                
                System.Diagnostics.Debug.WriteLine("[FindValue] Webcam synced - showing as active");
            }
            else
            {
                // Webcam not running
                BtnCaptureWebcamFindValue.Content = "Start Webcam";
                BtnFreezeCaptureFindValue.Visibility = Visibility.Collapsed;
            }
            
            // Sync crop mode ENABLED state from Submit tab (but NOT rectangle coordinates)
            _isCroppingFindValue = _sharedImageState.IsCropModeActive;
            _originalImageFindValue = _sharedImageState.OriginalImage;
            // DON'T sync _cropRectFindValue - each tab has independent rectangle
            
            // Update Find Value crop UI to match Submit tab's ENABLED state
            if (_isCroppingFindValue)
            {
                BtnEnterCropModeFindValue.Content = "Disable Crop Mode";
                StatusHintFindValue.Text = "Crop Mode Active: Click and drag to select area.";
                System.Diagnostics.Debug.WriteLine("[FindValue] Crop mode synced as enabled");
            }
            else
            {
                BtnEnterCropModeFindValue.Content = "Enable Crop Mode";
                System.Diagnostics.Debug.WriteLine("[FindValue] Crop mode synced as disabled");
            }
            
            // Sync "Keep crop selection" checkbox
            ChkKeepCropSelectionFindValue.IsChecked = _sharedImageState.KeepCropSelection;
            
            // Update Find Value tab UI
            if (_sharedImageState.CurrentImage != null)
            {
                ImgPreviewFindValue.Source = _sharedImageState.CurrentImage;
                
                // Size the Canvas and Image to match the loaded image dimensions
                Dispatcher.BeginInvoke(new Action(() =>
                {
                    var bitmap = _sharedImageState.CurrentImage;
                    if (bitmap != null && bitmap.PixelWidth > 0 && bitmap.PixelHeight > 0)
                    {
                        double maxWidth = 800;
                        double maxHeight = 550;
                        double scale = Math.Min(maxWidth / bitmap.PixelWidth, maxHeight / bitmap.PixelHeight);
                        
                        double displayWidth = bitmap.PixelWidth * scale;
                        double displayHeight = bitmap.PixelHeight * scale;
                        
                        ImageCanvasFindValue.Width = displayWidth;
                        ImageCanvasFindValue.Height = displayHeight;
                        ImgPreviewFindValue.Width = displayWidth;
                        ImgPreviewFindValue.Height = displayHeight;
                        
                        System.Diagnostics.Debug.WriteLine($"[FindValue] Image displayed: {displayWidth:F0}x{displayHeight:F0}");
                    }
                }), System.Windows.Threading.DispatcherPriority.Loaded);
            }
            
            // Check internet connectivity
            UpdateInternetStatus();
        }

        private void UpdateInternetStatus()
        {
            if (!GeminiHelper.IsInternetAvailable())
            {
                TxtGeminiResponse.Text = "No internet connection detected.\n\n" +
                                        "Please connect to the internet to use the value search feature.";
                BtnSearchValue.IsEnabled = false;
                BtnAskQuestion.IsEnabled = false;
            }
            else if (_geminiHelper == null)
            {
                TxtGeminiResponse.Text = "Gemini is not configured.\n\n" +
                                        "Click 'Search for Value' to set up your Google Gemini API key.";
                BtnSearchValue.IsEnabled = true; // Enable so user can trigger setup
                BtnAskQuestion.IsEnabled = false;
            }
            else
            {
                TxtGeminiResponse.Text = "Ready to search for item value.\n\n" +
                                        "Click 'Search for Value' to get an estimated value for this item.";
                BtnSearchValue.IsEnabled = true;
            }
        }

        private async void BtnSearchValue_Click(object sender, RoutedEventArgs e)
        {
            await PerformValueSearch();
        }

        private async Task PerformValueSearch()
        {
            if (_isGeminiSearching) return;

            try
            {
                _isGeminiSearching = true;
                BtnSearchValue.IsEnabled = false;
                BtnSearchValue.Content = "Searching...";

                BitmapSource? imageToSearch = null;

                // Check if we need to capture from webcam
                if (_sharedImageState.IsWebcamActive && ImgPreviewFindValue.Source == null)
                {
                    // Take a snapshot from the webcam
                    if (ImgPreview.Source is BitmapSource webcamImage)
                    {
                        imageToSearch = webcamImage.Clone();
                        ImgPreviewFindValue.Source = imageToSearch;
                        _sharedImageState.CurrentImage = imageToSearch;
                    }
                }
                else
                {
                    imageToSearch = ImgPreviewFindValue.Source as BitmapSource ?? _sharedImageState.CurrentImage;
                }

                if (imageToSearch == null)
                {
                    TxtGeminiResponse.Text = "No image available. Please capture or select an image first.";
                    return;
                }

                // Ensure Gemini is configured (this will show setup dialog if needed)
                if (!EnsureGeminiConfigured())
                {
                    TxtGeminiResponse.Text = "Gemini API setup was cancelled.\n\n" +
                                           "You need to configure your API key to use this feature.";
                    return;
                }

                if (_geminiHelper == null)
                {
                    TxtGeminiResponse.Text = "Gemini API is not configured. Please set up your API key.";
                    return;
                }

                var result = await _geminiHelper.SearchForItemValue(imageToSearch);

                if (result.Success)
                {
                    _lastGeminiResponse = result.FullResponse;
                    _extractedValue = result.Value;

                    TxtGeminiResponse.Text = result.FullResponse;
                    
                    if (!string.IsNullOrEmpty(result.Value))
                    {
                        TxtFoundValue.Text = result.Value;
                    }

                    BtnAskQuestion.IsEnabled = true;
                    BtnTransferValue.IsEnabled = true;
                }
                else
                {
                    TxtGeminiResponse.Text = result.FullResponse;
                    BtnAskQuestion.IsEnabled = false;
                    BtnTransferValue.IsEnabled = false;
                }
            }
            catch (Exception ex)
            {
                TxtGeminiResponse.Text = $"Error during search: {ex.Message}";
            }
            finally
            {
                _isGeminiSearching = false;
                BtnSearchValue.IsEnabled = true;
                BtnSearchValue.Content = "Search for Value";
            }
        }

        private async void BtnAskQuestion_Click(object sender, RoutedEventArgs e)
        {
            string question = TxtFollowUpQuestion.Text?.Trim() ?? string.Empty;
            
            if (string.IsNullOrWhiteSpace(question))
            {
                MessageBox.Show("Please enter a question first.", "No Question", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }

            try
            {
                BtnAskQuestion.IsEnabled = false;
                BtnAskQuestion.Content = "Asking...";

                var imageToUse = ImgPreviewFindValue.Source as BitmapSource;
                string response = await _geminiHelper!.AskFollowUpQuestion(question, _lastGeminiResponse, imageToUse);

                // Append the question and answer to the response text
                TxtGeminiResponse.Text += $"\n\n--- Follow-up Question ---\nQ: {question}\n\nA: {response}";
                
                // Update context for future questions
                _lastGeminiResponse = TxtGeminiResponse.Text;

                // Clear the question input
                TxtFollowUpQuestion.Text = string.Empty;
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Error asking question: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
            }
            finally
            {
                BtnAskQuestion.IsEnabled = true;
                BtnAskQuestion.Content = "Ask Question";
            }
        }

        private void BtnTransferValue_Click(object sender, RoutedEventArgs e)
        {
            string valueToTransfer = TxtFoundValue.Text?.Trim() ?? string.Empty;

            if (string.IsNullOrWhiteSpace(valueToTransfer))
            {
                MessageBox.Show("No value to transfer. Please search for a value first.", "No Value", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }

            // Transfer the value to the Submit New Item tab
            TxtValue.Text = valueToTransfer;

            // Restore the image state to Submit tab
            RestoreSubmitTabState();

            // Switch back to Submit New Item tab
            var tabControl = (TabControl)this.FindName("MainTabControl");
            if (tabControl != null)
            {
                tabControl.SelectedIndex = 0; // Submit New Item tab
            }

            MessageBox.Show($"Value ${valueToTransfer} has been transferred to the Submit New Item tab.", "Value Transferred", MessageBoxButton.OK, MessageBoxImage.Information);
        }

        private void TxtFoundValue_TextChanged(object sender, TextChangedEventArgs e)
        {
            // Update the extracted value when user modifies it
            _extractedValue = TxtFoundValue.Text?.Trim() ?? string.Empty;
        }

        private void BorderFindValue_SizeChanged(object sender, SizeChangedEventArgs e)
        {
            if (sender is not FrameworkElement border) return;
            
            // Only resize if we have an image
            if (ImgPreviewFindValue.Source is BitmapSource bitmap && bitmap.PixelWidth > 0 && bitmap.PixelHeight > 0)
            {
                // Calculate scale to fit within border while maintaining aspect ratio
                double maxWidth = border.ActualWidth;
                double maxHeight = border.ActualHeight;
                double scale = Math.Min(maxWidth / bitmap.PixelWidth, maxHeight / bitmap.PixelHeight);
                
                // Limit the maximum display size
                scale = Math.Min(scale, Math.Min(800.0 / bitmap.PixelWidth, 550.0 / bitmap.PixelHeight));
                
                double displayWidth = bitmap.PixelWidth * scale;
                double displayHeight = bitmap.PixelHeight * scale;
                
                ImageCanvasFindValue.Width = displayWidth;
                ImageCanvasFindValue.Height = displayHeight;
                ImgPreviewFindValue.Width = displayWidth;
                ImgPreviewFindValue.Height = displayHeight;
            }
        }

        // Webcam control handlers for Find Value tab
        private void CboCamerasFindValue_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            // Sync with Submit tab camera selection
            if (CboCamerasFindValue.SelectedIndex >= 0 && CboCamerasFindValue.SelectedIndex < CboCameras.Items.Count)
            {
                CboCameras.SelectedIndex = CboCamerasFindValue.SelectedIndex;
            }
        }

        private void BtnCaptureWebcamFindValue_Click(object sender, RoutedEventArgs e)
        {
            // Delegate to Submit tab's webcam button
            // This ensures the webcam state is managed in one place
            BtnCaptureWebcam_Click(sender, e);
            
            // Update Find Value UI to match
            if (_isWebcamRunning)
            {
                BtnCaptureWebcamFindValue.Content = "Stop Webcam";
                BtnFreezeCaptureFindValue.Visibility = Visibility.Visible;
            }
            else
            {
                BtnCaptureWebcamFindValue.Content = "Start Webcam";
                BtnFreezeCaptureFindValue.Visibility = Visibility.Collapsed;
            }
        }

        private async void BtnFreezeCaptureFindValue_Click(object sender, RoutedEventArgs e)
        {
            if (_writableBitmap == null || !_isWebcamRunning) return;

            System.Diagnostics.Debug.WriteLine("[FindValue] Starting freeze capture process...");

            // Signal the NewFrame thread to stop updating
            _isImageFrozen = true;

            // Give the frame handler time to stop processing
            await Task.Delay(50);

            // Clone the current bitmap
            _frozenImage = _writableBitmap.Clone();
            _frozenImage.Freeze(); // Make it thread-safe

            // Stop the webcam stream BEFORE setting the image source
            StopWebcam();
            
            // Wait for webcam to fully stop
            await Task.Delay(150);
            
            System.Diagnostics.Debug.WriteLine($"[FindValue] Webcam stopped. Frozen image: {_frozenImage.PixelWidth}x{_frozenImage.PixelHeight}");

            // Now set BOTH Image previews to the frozen image
            ImgPreview.Source = _frozenImage;
            ImgPreviewFindValue.Source = _frozenImage;
            
            // Store as original for cropping
            _originalImage = _frozenImage;
            _originalImageFindValue = _frozenImage;
            _sharedImageState.CurrentImage = _frozenImage;
            _sharedImageState.OriginalImage = _frozenImage;

            // Clear the file path (we are using webcam)
            _selectedImagePath = null;

            // Remember that webcam was active before freezing
            _wasWebcamRunning = true;
            _lastUsedCameraIndex = CboCameras.SelectedIndex;
            
            // Size the Canvas and Image to match the captured image
            if (_frozenImage.PixelWidth > 0 && _frozenImage.PixelHeight > 0)
            {
                double maxWidth = 800;
                double maxHeight = 550;
                double scale = Math.Min(maxWidth / _frozenImage.PixelWidth, maxHeight / _frozenImage.PixelHeight);
                
                double displayWidth = _frozenImage.PixelWidth * scale;
                double displayHeight = _frozenImage.PixelHeight * scale;
                
                ImageCanvasFindValue.Width = displayWidth;
                ImageCanvasFindValue.Height = displayHeight;
                ImgPreviewFindValue.Width = displayWidth;
                ImgPreviewFindValue.Height = displayHeight;
                
                System.Diagnostics.Debug.WriteLine($"[FindValue] Canvas sized to: {displayWidth:F0}x{displayHeight:F0}");
            }
            
            // Force layout update to ensure ActualWidth/ActualHeight are set
            ImageCanvasFindValue.UpdateLayout();
            ImgPreviewFindValue.UpdateLayout();
            
            // Wait for UI layout to complete
            await Task.Delay(200);
            
            // Verify layout is complete
            System.Diagnostics.Debug.WriteLine($"[FindValue] After layout - Canvas: {ImageCanvasFindValue.ActualWidth:F0}x{ImageCanvasFindValue.ActualHeight:F0}, Image: {ImgPreviewFindValue.ActualWidth:F0}x{ImgPreviewFindValue.ActualHeight:F0}");
            
            // Clear any existing crop state
            _cropRectFindValue = Rect.Empty;
            _sharedImageState.CropRect = Rect.Empty;
            CropRectangleFindValue.Visibility = Visibility.Collapsed;
            BtnCropImageFindValue.Visibility = Visibility.Collapsed;
            BtnClearSelectionFindValue.Visibility = Visibility.Collapsed;
            BtnResetCropFindValue.Visibility = Visibility.Collapsed;
            
            // Automatically activate crop mode (restored!)
            if (!_isCroppingFindValue)
            {
                _isCroppingFindValue = true;
                BtnEnterCropModeFindValue.Content = "Disable Crop Mode";
                StatusHintFindValue.Text = "Crop Mode Active: Click and drag on the image to select an area to crop.";
                _sharedImageState.IsCropModeActive = true;
                
                System.Diagnostics.Debug.WriteLine("[FindValue] Crop mode auto-activated - ready to draw");
            }
            
            System.Diagnostics.Debug.WriteLine($"[FindValue] Freeze complete. Crop mode: {_isCroppingFindValue}");
        }

        private async void BtnChooseFileFindValue_Click(object sender, RoutedEventArgs e)
        {
            // Stop any running webcam first
            if (_isWebcamRunning)
            {
                StopWebcam();
                BtnCaptureWebcamFindValue.Content = "Start Webcam";
                BtnFreezeCaptureFindValue.Visibility = Visibility.Collapsed;
            }

            var dlg = new Microsoft.Win32.OpenFileDialog { Filter = "Image files (*.png;*.jpeg;*.jpg)|*.png;*.jpeg;*.jpg|All files (*.*)|*.*" };
            if (dlg.ShowDialog() == true)
            {
                // Clear any existing image source first
                ImgPreviewFindValue.Source = null;
                
                _selectedImagePath = dlg.FileName;
                
                var bitmap = new BitmapImage();
                bitmap.BeginInit();
                bitmap.CacheOption = BitmapCacheOption.OnLoad;
                bitmap.UriSource = new Uri(_selectedImagePath);
                bitmap.EndInit();
                bitmap.Freeze();
                
                ImgPreviewFindValue.Source = bitmap;
                _sharedImageState.CurrentImage = bitmap;
                _sharedImageState.OriginalImage = bitmap;
                _originalImageFindValue = bitmap;
                
                // Size the image
                if (bitmap.PixelWidth > 0 && bitmap.PixelHeight > 0)
                {
                    double maxWidth = 800;
                    double maxHeight = 550;
                    double scale = Math.Min(maxWidth / bitmap.PixelWidth, maxHeight / bitmap.PixelHeight);
                    
                    double displayWidth = bitmap.PixelWidth * scale;
                    double displayHeight = bitmap.PixelHeight * scale;
                    
                    ImageCanvasFindValue.Width = displayWidth;
                    ImageCanvasFindValue.Height = displayHeight;
                    ImgPreviewFindValue.Width = displayWidth;
                    ImgPreviewFindValue.Height = displayHeight;
                    
                    System.Diagnostics.Debug.WriteLine($"[FindValue] Image sized to: {displayWidth:F0}x{displayHeight:F0}");
                }
                
                // Force layout update
                ImageCanvasFindValue.UpdateLayout();
                ImgPreviewFindValue.UpdateLayout();
                
                // Wait for layout to complete
                await Task.Delay(100);
                
                // Verify layout
                System.Diagnostics.Debug.WriteLine($"[FindValue] After layout - Image: {ImgPreviewFindValue.ActualWidth:F0}x{ImgPreviewFindValue.ActualHeight:F0}");
                
                // Automatically activate crop mode after loading image
                if (!_isCroppingFindValue)
                {
                    _isCroppingFindValue = true;
                    BtnEnterCropModeFindValue.Content = "Disable Crop Mode";
                    StatusHintFindValue.Text = "Crop Mode Active: Click and drag on the image to select an area to crop.";
                    _sharedImageState.IsCropModeActive = true;
                    
                    System.Diagnostics.Debug.WriteLine("[FindValue] Crop mode automatically activated after loading image");
                }
            }
        }

        // Find Value tab crop state variables
        private Point _cropStartPointFindValue;
        private bool _isCroppingFindValue = false;
        private BitmapSource? _originalImageFindValue;
        private Rect _cropRectFindValue;
        private bool _justResetCropFindValue = false;

        // Mouse event handlers for cropping in Find Value tab
        private void ImgPreviewFindValue_MouseLeftButtonDown(object sender, System.Windows.Input.MouseButtonEventArgs e)
        {
            // Early exit checks - must all pass
            if (!_isCroppingFindValue)
            {
                System.Diagnostics.Debug.WriteLine("[FindValue Crop] Mouse down ignored - crop mode not active");
                return;
            }
            
            if (_isWebcamRunning)
            {
                System.Diagnostics.Debug.WriteLine("[FindValue Crop] Mouse down ignored - webcam still running");
                return;
            }
            
            if (ImgPreviewFindValue.Source == null)
            {
                System.Diagnostics.Debug.WriteLine("[FindValue Crop] Mouse down ignored - no image");
                return;
            }
            
            // Don't allow drawing on active WriteableBitmap
            if (ImgPreviewFindValue.Source == _writableBitmap)
            {
                System.Diagnostics.Debug.WriteLine("[FindValue Crop] Mouse down ignored - active WriteableBitmap");
                MessageBox.Show(
                    "Please take a picture first before cropping.\n\nThe current image is still connected to the webcam feed.",
                    "Cannot Crop Live Feed",
                    MessageBoxButton.OK,
                    MessageBoxImage.Warning);
                return;
            }

            try
            {
                System.Diagnostics.Debug.WriteLine("[FindValue Crop] Starting crop selection...");
                
                // Get position relative to the Canvas to ensure proper alignment
                _cropStartPointFindValue = e.GetPosition(ImageCanvasFindValue);
                ImgPreviewFindValue.CaptureMouse();
                
                CropRectangleFindValue.Visibility = Visibility.Visible;
                Canvas.SetLeft(CropRectangleFindValue, _cropStartPointFindValue.X);
                Canvas.SetTop(CropRectangleFindValue, _cropStartPointFindValue.Y);
                CropRectangleFindValue.Width = 0;
                CropRectangleFindValue.Height = 0;
                
                // CRITICAL: Mark event as handled to prevent it from bubbling to parent elements
                // This stops the button from receiving the click event
                e.Handled = true;
                
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Crop started at: {_cropStartPointFindValue}");
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] MouseDown error: {ex.Message}");
                if (ImgPreviewFindValue.IsMouseCaptured)
                {
                    ImgPreviewFindValue.ReleaseMouseCapture();
                }
            }
        }

        private void ImgPreviewFindValue_MouseMove(object sender, System.Windows.Input.MouseEventArgs e)
        {
            if (!_isCroppingFindValue || !ImgPreviewFindValue.IsMouseCaptured) return;

            try
            {
                // Get position relative to the Canvas to ensure proper alignment
                Point currentPoint = e.GetPosition(ImageCanvasFindValue);
                
                double x = Math.Min(_cropStartPointFindValue.X, currentPoint.X);
                double y = Math.Min(_cropStartPointFindValue.Y, currentPoint.Y);
                double width = Math.Abs(currentPoint.X - _cropStartPointFindValue.X);
                double height = Math.Abs(currentPoint.Y - _cropStartPointFindValue.Y);
                
                Canvas.SetLeft(CropRectangleFindValue, x);
                Canvas.SetTop(CropRectangleFindValue, y);
                CropRectangleFindValue.Width = width;
                CropRectangleFindValue.Height = height;
            }
            catch
            {
                if (ImgPreviewFindValue.IsMouseCaptured)
                {
                    ImgPreviewFindValue.ReleaseMouseCapture();
                }
                CropRectangleFindValue.Visibility = Visibility.Collapsed;
            }
        }

        private void ImgPreviewFindValue_MouseLeftButtonUp(object sender, System.Windows.Input.MouseButtonEventArgs e)
        {
            System.Diagnostics.Debug.WriteLine($"[FindValue Crop] MouseUp fired. IsCropping: {_isCroppingFindValue}, IsMouseCaptured: {ImgPreviewFindValue.IsMouseCaptured}");
            
            if (!_isCroppingFindValue || !ImgPreviewFindValue.IsMouseCaptured)
            {
                System.Diagnostics.Debug.WriteLine("[FindValue Crop] MouseUp ignored - not cropping or no mouse capture");
                return;
            }

            try
            {
                ImgPreviewFindValue.ReleaseMouseCapture();
                
                // Get position relative to the Canvas to ensure proper alignment
                Point endPoint = e.GetPosition(ImageCanvasFindValue);
                
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] End point: {endPoint}");
                
                double x = Math.Min(_cropStartPointFindValue.X, endPoint.X);
                double y = Math.Min(_cropStartPointFindValue.Y, endPoint.Y);
                double width = Math.Abs(endPoint.X - _cropStartPointFindValue.X);
                double height = Math.Abs(endPoint.Y - _cropStartPointFindValue.Y);
                
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Calculated rectangle: x={x:F0}, y={y:F0}, width={width:F0}, height={height:F0}");
                
                if (width > 5 && height > 5)
                {
                    _cropRectFindValue = new Rect(x, y, width, height);
                    _sharedImageState.CropRect = _cropRectFindValue;
                    
                    BtnCropImageFindValue.Visibility = Visibility.Visible;
                    BtnCropImageFindValue.IsEnabled = true;
                    BtnClearSelectionFindValue.Visibility = Visibility.Visible;
                    
                    System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Rectangle saved: {_cropRectFindValue}");
                }
                else
                {
                    CropRectangleFindValue.Visibility = Visibility.Collapsed;
                    System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Rectangle too small: {width:F0}x{height:F0}");
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] MouseUp error: {ex.Message}");
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Stack trace: {ex.StackTrace}");
                CropRectangleFindValue.Visibility = Visibility.Collapsed;
            }
        }

        // Crop button handlers for Find Value tab
        private void BtnEnterCropModeFindValue_Click(object sender, RoutedEventArgs e)
        {
            System.Diagnostics.Debug.WriteLine($"[FindValue] Crop button clicked. Current state: {_isCroppingFindValue}, Webcam: {_isWebcamRunning}");
            
            // Check if webcam is running
            if (_isWebcamRunning)
            {
                MessageBox.Show(
                    "Please take a picture first before enabling crop mode.\n\n" +
                    "Click 'Take Picture' to freeze the current frame, then you can crop it.",
                    "Webcam Active",
                    MessageBoxButton.OK,
                    MessageBoxImage.Information);
                return;
            }
            
            if (ImgPreviewFindValue.Source == null)
            {
                MessageBox.Show("Please load an image first.", "No Image", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }

            // Toggle crop mode
            _isCroppingFindValue = !_isCroppingFindValue;
            
            if (_isCroppingFindValue)
            {
                // Entering crop mode
                BtnEnterCropModeFindValue.Content = "Disable Crop Mode";
                StatusHintFindValue.Text = "Crop Mode Active: Click and drag on the image to select an area to crop.";
                
                // Save original if not already saved
                if (_originalImageFindValue == null && ImgPreviewFindValue.Source is BitmapSource bitmap)
                {
                    _originalImageFindValue = bitmap;
                    _sharedImageState.OriginalImage = bitmap;
                }
                
                System.Diagnostics.Debug.WriteLine("[FindValue] Crop mode ENABLED");
            }
            else
            {
                // Exiting crop mode
                BtnEnterCropModeFindValue.Content = "Enable Crop Mode";
                StatusHintFindValue.Text = "Crop Mode Disabled";
                
                // Clear selection if "Keep crop selection" is unchecked
                if (ChkKeepCropSelectionFindValue.IsChecked != true)
                {
                    ClearCropSelectionFindValue();
                }
                
                System.Diagnostics.Debug.WriteLine("[FindValue] Crop mode DISABLED");
            }
            
            // Sync crop mode state back to shared state
            _sharedImageState.IsCropModeActive = _isCroppingFindValue;
            _sharedImageState.KeepCropSelection = ChkKeepCropSelectionFindValue.IsChecked ?? true;
        }

        private void BtnCropImageFindValue_Click(object sender, RoutedEventArgs e)
        {
            System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Attempting to crop. Rectangle: {_cropRectFindValue}, IsEmpty: {_cropRectFindValue.IsEmpty}");
            
            if (_cropRectFindValue.IsEmpty || _cropRectFindValue.Width <= 0 || _cropRectFindValue.Height <= 0)
            {
                MessageBox.Show($"Please select an area to crop first.\n\nCurrent selection: {_cropRectFindValue.Width:F0} x {_cropRectFindValue.Height:F0}", 
                    "No Selection", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }

            if (ImgPreviewFindValue.Source is not BitmapSource currentBitmap)
            {
                MessageBox.Show("No image to crop.", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
                return;
            }
            
            // Check if trying to crop live webcam feed
            if (ImgPreviewFindValue.Source == _writableBitmap)
            {
                MessageBox.Show(
                    "Please take a picture first before cropping.\n\nThe current image is still connected to the webcam feed.",
                    "Cannot Crop Live Feed",
                    MessageBoxButton.OK,
                    MessageBoxImage.Warning);
                return;
            }

            try
            {
                // CRITICAL FIX: The image might be smaller than the canvas after a crop
                // Use the IMAGE's ActualWidth/Height as the display reference, not Canvas
                double displayWidth = ImgPreviewFindValue.ActualWidth;
                double displayHeight = ImgPreviewFindValue.ActualHeight;
                
                // Fallback to Canvas if Image dimensions not available
                if (displayWidth <= 0 || displayHeight <= 0)
                {
                    displayWidth = ImageCanvasFindValue.ActualWidth;
                    displayHeight = ImageCanvasFindValue.ActualHeight;
                }
                
                // Last resort: explicit dimensions
                if (displayWidth <= 0 || displayHeight <= 0)
                {
                    displayWidth = ImageCanvasFindValue.Width;
                    displayHeight = ImageCanvasFindValue.Height;
                }
                
                if (displayWidth <= 0 || displayHeight <= 0)
                {
                    MessageBox.Show("Image display size not ready. Please wait a moment and try again.", 
                        "Display Not Ready", MessageBoxButton.OK, MessageBoxImage.Warning);
                    System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Display dimensions invalid: {displayWidth}x{displayHeight}");
                    return;
                }
                
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Bitmap: {currentBitmap.PixelWidth}x{currentBitmap.PixelHeight}");
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Canvas: Width={ImageCanvasFindValue.Width:F0}, ActualWidth={ImageCanvasFindValue.ActualWidth:F0}");
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Image: Width={ImgPreviewFindValue.Width:F0}, ActualWidth={ImgPreviewFindValue.ActualWidth:F0}");
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Display used for scale: {displayWidth:F0}x{displayHeight:F0}");
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] CropRect on canvas: {_cropRectFindValue}");
                
                // Calculate scale factors between display and bitmap
                double scaleX = currentBitmap.PixelWidth / displayWidth;
                double scaleY = currentBitmap.PixelHeight / displayHeight;
                
                // Validate scale factors
                if (double.IsInfinity(scaleX) || double.IsNaN(scaleX) || double.IsInfinity(scaleY) || double.IsNaN(scaleY))
                {
                    MessageBox.Show("Cannot calculate image scale. Please try again.", 
                        "Scale Error", MessageBoxButton.OK, MessageBoxImage.Error);
                    System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Invalid scale: scaleX={scaleX}, scaleY={scaleY}");
                    return;
                }
                
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Scale factors: {scaleX:F2}x{scaleY:F2}");
                
                // Convert crop rectangle from canvas coordinates to image pixels
                int x = (int)(_cropRectFindValue.X * scaleX);
                int y = (int)(_cropRectFindValue.Y * scaleY);
                int width = (int)(_cropRectFindValue.Width * scaleX);
                int height = (int)(_cropRectFindValue.Height * scaleY);
                
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Calculated crop area: x={x}, y={y}, width={width}, height={height}");
                
                // Clamp to image bounds
                x = Math.Max(0, Math.Min(x, currentBitmap.PixelWidth - 1));
                y = Math.Max(0, Math.Min(y, currentBitmap.PixelHeight - 1));
                width = Math.Min(width, currentBitmap.PixelWidth - x);
                height = Math.Min(height, currentBitmap.PixelHeight - y);
                
                if (width <= 0 || height <= 0)
                {
                    MessageBox.Show($"Invalid crop area.\n\nCalculated size: {width} x {height}\n\nThis usually happens when the crop rectangle is outside the image bounds.", 
                        "Crop Error", MessageBoxButton.OK, MessageBoxImage.Error);
                    System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Invalid dimensions after clamping: {width}x{height}");
                    return;
                }
                
                System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Final crop area: {width}x{height}");
                
                // Create cropped bitmap
                var croppedBitmap = new CroppedBitmap(currentBitmap, new System.Windows.Int32Rect(x, y, width, height));
                
                // Apply cropped image
                ImgPreviewFindValue.Source = croppedBitmap;
                _sharedImageState.CurrentImage = croppedBitmap;
                
                // IMPORTANT: Resize Canvas to match the new cropped image
                // This ensures subsequent crops use the correct coordinate system
                if (croppedBitmap.PixelWidth > 0 && croppedBitmap.PixelHeight > 0)
                {
                    double maxWidth = 800;
                    double maxHeight = 550;
                    double scale = Math.Min(maxWidth / croppedBitmap.PixelWidth, maxHeight / croppedBitmap.PixelHeight);
                    
                    double newDisplayWidth = croppedBitmap.PixelWidth * scale;
                    double newDisplayHeight = croppedBitmap.PixelHeight * scale;
                    
                    ImageCanvasFindValue.Width = newDisplayWidth;
                    ImageCanvasFindValue.Height = newDisplayHeight;
                    ImgPreviewFindValue.Width = newDisplayWidth;
                    ImgPreviewFindValue.Height = newDisplayHeight;
                    
                    System.Diagnostics.Debug.WriteLine($"[FindValue Crop] Resized canvas to: {newDisplayWidth:F0}x{newDisplayHeight:F0}");
                }
                
                // Clear crop rectangle
                ClearCropSelectionFindValue();
                
                // Show reset button
                BtnResetCropFindValue.Visibility = Visibility.Visible;
                
                StatusHintFindValue.Text = "Image cropped successfully. Use 'Reset Crop' to restore original.";
                
                System.Diagnostics.Debug.WriteLine($"[FindValue] Cropped successfully: {width}x{height}");
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Error cropping image: {ex.Message}\n\nSee debug output for details.", "Crop Error", MessageBoxButton.OK, MessageBoxImage.Error);
                System.Diagnostics.Debug.WriteLine($"[FindValue] Crop error: {ex}");
                System.Diagnostics.Debug.WriteLine($"[FindValue] Stack trace: {ex.StackTrace}");
            }
        }

        private void BtnResetCropFindValue_Click(object sender, RoutedEventArgs e)
        {
            if (_originalImageFindValue != null)
            {
                ImgPreviewFindValue.Source = _originalImageFindValue;
                _sharedImageState.CurrentImage = _originalImageFindValue;
                _sharedImageState.OriginalImage = _originalImageFindValue;
            }
            
            // IMPORTANT: Fully reset crop rectangle state
            CropRectangleFindValue.Visibility = Visibility.Collapsed;
            Canvas.SetLeft(CropRectangleFindValue, 0);
            Canvas.SetTop(CropRectangleFindValue, 0);
            CropRectangleFindValue.Width = 0;
            CropRectangleFindValue.Height = 0;
            
            _cropRectFindValue = Rect.Empty;
            _justResetCropFindValue = false;
            
            // Reset buttons
            BtnCropImageFindValue.Visibility = Visibility.Collapsed;
            BtnClearSelectionFindValue.Visibility = Visibility.Collapsed;
            BtnResetCropFindValue.Visibility = Visibility.Collapsed;
            
            _justResetCropFindValue = true;
            
            StatusHintFindValue.Text = "Crop reset. Original image restored.";
            
            System.Diagnostics.Debug.WriteLine("[FindValue] Reset crop - rectangle state cleared");
        }

        private void BtnClearSelectionFindValue_Click(object sender, RoutedEventArgs e)
        {
            ClearCropSelectionFindValue();
            StatusHintFindValue.Text = "Crop selection cleared.";
        }

        private void ClearCropSelectionFindValue()
        {
            CropRectangleFindValue.Visibility = Visibility.Collapsed;
            Canvas.SetLeft(CropRectangleFindValue, 0);
            Canvas.SetTop(CropRectangleFindValue, 0);
            CropRectangleFindValue.Width = 0;
            CropRectangleFindValue.Height = 0;
            
            _cropRectFindValue = Rect.Empty;
            _sharedImageState.CropRect = Rect.Empty;
            
            BtnCropImageFindValue.Visibility = Visibility.Collapsed;
            BtnClearSelectionFindValue.Visibility = Visibility.Collapsed;
            
            System.Diagnostics.Debug.WriteLine("[FindValue] Crop selection cleared - rectangle state reset");
        }
    }
}
