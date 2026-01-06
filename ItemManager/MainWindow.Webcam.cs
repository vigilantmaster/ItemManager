using AForge.Video;
using AForge.Video.DirectShow;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.IO;

namespace ItemManager
{
 public partial class MainWindow
 {
 // Webcam related fields
 // `_videoDevices` holds the list of detected video capture devices on the system.
 private FilterInfoCollection? _videoDevices;
 // `_videoSource` is the currently active video capture device instance.
 private VideoCaptureDevice? _videoSource;
  // Flag to suppress auto-start during initial camera list population
  private bool _isCameraListInitializing = false;
 // Tracks whether the webcam is currently running (used to toggle UI)
 private bool _isWebcamRunning = false;
 // `_writableBitmap` is the bitmap instance written to on each NewFrame event
 // and displayed in the WPF Image control. Using WriteableBitmap avoids
 // expensive conversions on every frame.
 private WriteableBitmap? _writableBitmap;
 // Volatile flag used to signal the NewFrame thread to stop copying frames
 // when the user chooses to freeze/capture a single frame.
 private volatile bool _isImageFrozen = false; // Signals the NewFrame thread to stop

 // `_frozenImage` stores the captured webcam frame when the user takes a picture.
 private BitmapSource? _frozenImage; // Stores the captured webcam frame
 
 // Frame counter for diagnostics
 private int _frameCount = 0;

 /// <summary>
 /// Discovers available video input devices and populates the camera ComboBox.
 /// If no devices are found, the capture button is disabled and the user is
 /// informed via a message box.
 /// </summary>
 private void LoadCameraDevices()
 {
 try
 {
 System.Diagnostics.Debug.WriteLine("[Webcam] Starting camera detection...");
  _isCameraListInitializing = true; // suppress SelectionChanged auto-start
 
 // Find all available video input devices
 _videoDevices = new FilterInfoCollection(FilterCategory.VideoInputDevice);

 System.Diagnostics.Debug.WriteLine($"[Webcam] Found {_videoDevices.Count} video device(s)");

 if (_videoDevices.Count >0)
 {
 foreach (FilterInfo device in _videoDevices)
 {
 CboCameras.Items.Add(device.Name);
 System.Diagnostics.Debug.WriteLine($"[Webcam] Added camera: {device.Name}");
 }
 CboCameras.SelectedIndex =0; // Select the first camera by default
 System.Diagnostics.Debug.WriteLine("[Webcam] Camera detection successful");
 }
 else
 {
 System.Diagnostics.Debug.WriteLine("[Webcam] No video devices found");
 MessageBox.Show(
 "No webcam detected.\n\n" +
 "Possible causes:\n" +
 "• No webcam is connected\n" +
 "• Webcam drivers not installed\n" +
 "• Camera privacy settings disabled\n" +
 "• Camera in use by another application\n\n" +
 "You can still use the app by selecting image files instead.",
 "No Webcam Found",
 MessageBoxButton.OK,
 MessageBoxImage.Information);
 BtnCaptureWebcam.IsEnabled = false; // Disable the button if no cameras exist
 }
  _isCameraListInitializing = false; // done populating
 }
 catch (Exception ex)
 {
 System.Diagnostics.Debug.WriteLine($"[Webcam] Error during camera detection: {ex.Message}");
 LogError("Failed to load camera devices", ex);
 MessageBox.Show(
 $"Error detecting webcam:\n\n{ex.Message}\n\n" +
 "You can still use the app by selecting image files instead.\n\n" +
 "Common causes:\n" +
 "• Missing AForge.Video.DirectShow.dll\n" +
 "• Camera driver issue\n" +
 "• Windows permission issue\n\n" +
 "Check ErrorLog.txt for details.",
 "Webcam Detection Error",
 MessageBoxButton.OK,
 MessageBoxImage.Warning);
 BtnCaptureWebcam.IsEnabled = false;
 }
 }

  /// <summary>
  /// Handles camera selection changes. If a webcam is currently running and this
  /// is not the initial population phase, the selected camera is started.
  /// </summary>
  private void CboCameras_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e)
  {
      try
      {
          if (_isCameraListInitializing) return; // ignore initial population events

          // Remember selection
          _lastUsedCameraIndex = CboCameras.SelectedIndex;

          if (_isWebcamRunning)
          {
              System.Diagnostics.Debug.WriteLine("[Webcam] Camera selection changed while running - restarting with new device");
              StartWebcam(); // StartWebcam stops current and starts new
          }
          else
          {
              System.Diagnostics.Debug.WriteLine("[Webcam] Camera selection changed (webcam inactive) - will use new device on next start");
          }
      }
      catch (Exception ex)
      {
          System.Diagnostics.Debug.WriteLine($"[Webcam] Error handling camera selection change: {ex.Message}");
      }
  }

 /// <summary>
 /// Handler for the Capture/Stop button. Starts or stops the webcam stream
 /// depending on the current state.
 /// </summary>
 private void BtnCaptureWebcam_Click(object sender, RoutedEventArgs e)
 {
 if (_isWebcamRunning)
 {
 StopWebcam();
 }
 else
 {
 StartWebcam();
 }
 }

 /// <summary>
 /// Freezes the current frame, stores it in `_frozenImage` and stops the
 /// webcam stream. The frozen image is then used as the image source for
 /// subsequent submit/save operations.
 /// Automatically triggers OCR to scan for product name.
 /// </summary>
 private async void BtnFreezeCapture_Click(object sender, RoutedEventArgs e)
 {
 if (_writableBitmap == null || !_isWebcamRunning) return;

 //1. Signal the NewFrame thread to stop updating
 _isImageFrozen = true;

 //2. Clone the current bitmap
 _frozenImage = _writableBitmap.Clone();
 _frozenImage.Freeze(); // Make it thread-safe

 //3. Set the Image preview to the frozen image
 ImgPreview.Source = _frozenImage;
 
 // Store as original for cropping
 _originalImage = _frozenImage;

 //4. Clear the file path (we are using webcam)
 _selectedImagePath = null;

 // Remember that webcam was active before freezing
 _wasWebcamRunning = true;
 _lastUsedCameraIndex = CboCameras.SelectedIndex;

 //5. Stop the webcam stream
 StopWebcam();
 
  //6. Show crop button (disabled until selection is made)
  BtnCropImage.Visibility = Visibility.Visible;
  BtnCropImage.IsEnabled = false;  // Disabled until selection
  BtnResetCrop.Visibility = Visibility.Collapsed;
  
  if (BtnClearSelection != null)
  {
      BtnClearSelection.Visibility = Visibility.Collapsed;
  }
  
  // Clear any existing crop rectangle from previous image
  _cropRect = Rect.Empty;
  _justResetCrop = false;
  CropRectangle.Visibility = Visibility.Collapsed;
  
  // Enter crop mode automatically so user can start drawing
  EnterCropMode();
 
 System.Diagnostics.Debug.WriteLine("[Webcam] Image frozen, Crop mode active, ready to draw");

 // OCR scan disabled temporarily
 // await TriggerOcrScanAsync();
 }

 /// <summary>
 /// Starts the selected webcam device and prepares the WriteableBitmap used
 /// for rendering frames to the WPF Image control. Performs defensive checks
 /// in case the device does not expose video capability information.
 /// </summary>
 private void StartWebcam()
 {
 try
 {
 System.Diagnostics.Debug.WriteLine("[Webcam] Starting webcam...");
 
 //1. Check if a camera is selected
 if (CboCameras.SelectedIndex == -1)
 {
 MessageBox.Show("Please select a video device.");
 return;
 }

 // Check if video devices collection is valid
 if (_videoDevices == null || _videoDevices.Count == 0)
 {
 MessageBox.Show("No video devices available. Please restart the application.");
 return;
 }

 //2. Stop the current webcam if it's running
 StopWebcam();

 // Clear any previous capture
 _isImageFrozen = false;
 _frozenImage = null;
 _selectedImagePath = null;
 _originalImage = null;
 _frameCount = 0; // Reset frame counter
 
 // Hide crop buttons
 BtnCropImage.Visibility = Visibility.Collapsed;
 BtnResetCrop.Visibility = Visibility.Collapsed;
 CropRectangle.Visibility = Visibility.Collapsed;
 _cropRect = Rect.Empty;
 _justResetCrop = false;

 // Size Canvas and Image for webcam display (Submit tab)
 double maxWidth = 800;
 double maxHeight = 550;
 double scale = Math.Min(maxWidth / 640, maxHeight / 480);
 double displayWidth = 640 * scale;
 double displayHeight = 480 * scale;
 
 ImageCanvas.Width = displayWidth;
 ImageCanvas.Height = displayHeight;
 ImgPreview.Width = displayWidth;
 ImgPreview.Height = displayHeight;
 
 // Also size Find Value tab Canvas and Image
 ImageCanvasFindValue.Width = displayWidth;
 ImageCanvasFindValue.Height = displayHeight;
 ImgPreviewFindValue.Width = displayWidth;
 ImgPreviewFindValue.Height = displayHeight;
 
 System.Diagnostics.Debug.WriteLine($"[Webcam] Canvas sized to: {displayWidth:F0}x{displayHeight:F0}");
 
 //3. Get the selected device
 int selectedDeviceIndex = CboCameras.SelectedIndex;
 
 // Validate index
 if (selectedDeviceIndex < 0 || selectedDeviceIndex >= _videoDevices.Count)
 {
 MessageBox.Show($"Invalid camera selection. Please select a different camera.");
 return;
 }
 
 FilterInfo selectedDevice = _videoDevices[selectedDeviceIndex];
 string selectedDeviceMoniker = selectedDevice.MonikerString;
 
 if (string.IsNullOrEmpty(selectedDeviceMoniker))
 {
 MessageBox.Show("Cannot access selected camera. Please select a different camera.");
 return;
 }
 
 System.Diagnostics.Debug.WriteLine($"[Webcam] Creating video source for: {selectedDevice.Name}");
 
 // Create video source
 _videoSource = new VideoCaptureDevice(selectedDeviceMoniker);
 
 if (_videoSource == null)
 {
 MessageBox.Show("Failed to initialize camera.");
 return;
 }
 
 //4. Get video dimensions
 var videoCapability = _videoSource.VideoCapabilities?.FirstOrDefault();
 if (videoCapability == null)
 {
 MessageBox.Show("Cannot determine video resolution for this device.");
 _videoSource = null;
 return;
 }
 
 int width = videoCapability.FrameSize.Width;
 int height = videoCapability.FrameSize.Height;
 
 System.Diagnostics.Debug.WriteLine($"[Webcam] Video resolution: {width}x{height}");

 //5. Initialize WriteableBitmap
 _writableBitmap = new WriteableBitmap(width, height, 96, 96, PixelFormats.Bgr24, null);
 
 // Set the Image source for both tabs
 ImgPreview.Source = _writableBitmap;
 ImgPreview.Stretch = Stretch.Uniform;
 
 ImgPreviewFindValue.Source = _writableBitmap;
 ImgPreviewFindValue.Stretch = Stretch.Uniform;

 // Attach event handler with safe wrapper
 _videoSource.NewFrame += VideoSource_NewFrame_Safe;
 
 System.Diagnostics.Debug.WriteLine("[Webcam] Starting video source...");
 
 // Set the flag before starting so frames will be processed
 _isWebcamRunning = true;
 _isImageFrozen = false; // Make absolutely sure we're not frozen
 
 _videoSource.Start();

 // Give camera a moment to initialize
 System.Threading.Thread.Sleep(100);
 
 BtnCaptureWebcam.Content = "Stop Webcam";
 BtnFreezeCapture.Visibility = Visibility.Visible;
 
 System.Diagnostics.Debug.WriteLine("[Webcam] Webcam started successfully - displaying in both tabs");
 System.Diagnostics.Debug.WriteLine($"[Webcam] Flags: _isWebcamRunning={_isWebcamRunning}, _isImageFrozen={_isImageFrozen}");
 }
 catch (Exception ex)
 {
 System.Diagnostics.Debug.WriteLine($"[Webcam] Error starting webcam: {ex.Message}");
 LogError("Failed to start webcam", ex);
 
 MessageBox.Show(
 $"Error starting webcam:\n\n{ex.Message}\n\n" +
 "Try selecting a different camera or restart the application.",
 "Webcam Error",
 MessageBoxButton.OK,
 MessageBoxImage.Error);
 
 StopWebcam();
 }
 }

/// <summary>
 /// Stops the webcam gracefully and detaches event handlers. The method sets
 /// `_isImageFrozen` to true so the NewFrame handler will not write additional
 /// frames. The frozen preview is intentionally left in place so the user can
 /// submit the captured image without reloading it.
 /// </summary>
 private void StopWebcam()
 {
 try
 {
 System.Diagnostics.Debug.WriteLine("[Webcam] Stopping webcam...");
 
 // Signal to stop processing frames
 _isImageFrozen = true;

 if (_videoSource != null && _videoSource.IsRunning)
 {
 _videoSource.SignalToStop();
 _videoSource.WaitForStop();
 _videoSource.NewFrame -= VideoSource_NewFrame_Safe;
 _videoSource = null;
 System.Diagnostics.Debug.WriteLine("[Webcam] Video source stopped");
 }
 
 _isWebcamRunning = false;
 BtnCaptureWebcam.Content = "Start Webcam";
 BtnFreezeCapture.Visibility = Visibility.Collapsed;
 ImgPreview.Stretch = Stretch.Uniform;

 System.Diagnostics.Debug.WriteLine("[Webcam] Webcam stopped successfully");
 }
 catch (Exception ex)
 {
 System.Diagnostics.Debug.WriteLine($"[Webcam] Error stopping webcam: {ex.Message}");
 LogError("Error stopping webcam", ex);
 }
 }

 /// <summary>
 /// Event handler invoked by the AForge video pipeline for each incoming
 /// frame. The method copies raw pixel data from the source System.Drawing
 /// bitmap into the WriteableBitmap efficiently and uses the Dispatcher to
 /// perform UI updates.
 /// </summary>
 private void VideoSource_NewFrame(object sender, NewFrameEventArgs eventArgs)
 {
 try
 {
 // Check if we have frozen the image
 if (_isImageFrozen) return;

 // Check if we're still supposed to be running
 if (!_isWebcamRunning) return;

 // Clone the frame to ensure it stays valid
 using (var bitmap = (System.Drawing.Bitmap)eventArgs.Frame.Clone())
 {
 // Get a lock on the bitmap's data
 var data = bitmap.LockBits(
 new System.Drawing.Rectangle(0, 0, bitmap.Width, bitmap.Height),
 System.Drawing.Imaging.ImageLockMode.ReadOnly,
 bitmap.PixelFormat);

 try
 {
 // Capture the data pointer before dispatching
 IntPtr scan0 = data.Scan0;
 int dataWidth = data.Width;
 int dataHeight = data.Height;
 int dataStride = data.Stride;
 int bufferSize = dataStride * dataHeight;

 // Update the WriteableBitmap on the UI thread
 Dispatcher.BeginInvoke(new Action(() =>
 {
 try
 {
 // Triple-check if frozen *just* before writing
 if (!_isImageFrozen && _writableBitmap != null && _isWebcamRunning)
 {
 // Lock the WriteableBitmap
 _writableBitmap.Lock();

 try
 {
 // Copy the pixel data from the source bitmap to the WriteableBitmap
 _writableBitmap.WritePixels(
 new Int32Rect(0, 0, dataWidth, dataHeight),
 scan0,
 bufferSize,
 dataStride);

 // Add the dirty rect to trigger a render
 _writableBitmap.AddDirtyRect(new Int32Rect(0, 0, dataWidth, dataHeight));
 }
 finally
 {
 // Always unlock the WriteableBitmap
 _writableBitmap.Unlock();
 }
 }
 }
 catch (Exception ex)
 {
 System.Diagnostics.Debug.WriteLine($"[Webcam] Error updating frame: {ex.Message}");
 }
 }), System.Windows.Threading.DispatcherPriority.Normal);
 }
 finally
 {
 // Always unlock the bitmap's data
 bitmap.UnlockBits(data);
 }
 }
 }
 catch (Exception ex)
 {
 System.Diagnostics.Debug.WriteLine($"[Webcam] Error in NewFrame handler: {ex.Message}");
 // Don't crash - just log and continue
 }
 }

 /// <summary>
 /// Safe wrapper for NewFrame event that copies frame data to managed byte array
 /// before dispatching to UI thread, preventing pointer access violations.
 /// </summary>
 private void VideoSource_NewFrame_Safe(object sender, NewFrameEventArgs eventArgs)
 {
 try
 {
 // Increment frame counter
 _frameCount++;
 
 // Log every 30 frames (about once per second at 30fps)
 if (_frameCount % 30 == 0)
 {
 System.Diagnostics.Debug.WriteLine($"[Webcam] Frame {_frameCount} received and processing...");
 }
 
 // Quick checks before doing any work
 if (_isImageFrozen)
 {
 if (_frameCount % 30 == 0)
 System.Diagnostics.Debug.WriteLine("[Webcam] Skipping frame - image is frozen");
 return;
 }
 
 if (!_isWebcamRunning)
 {
 if (_frameCount % 30 == 0)
 System.Diagnostics.Debug.WriteLine("[Webcam] Skipping frame - webcam not running");
 return;
 }
 
 if (_writableBitmap == null)
 {
 if (_frameCount % 30 == 0)
 System.Diagnostics.Debug.WriteLine("[Webcam] Skipping frame - WritableBitmap is null");
 return;
 }

 // Clone the frame and copy to byte array immediately
 using (var bitmap = (System.Drawing.Bitmap)eventArgs.Frame.Clone())
 {
 int width = bitmap.Width;
 int height = bitmap.Height;
 
 if (_frameCount == 1 || _frameCount % 30 == 0)
 {
 System.Diagnostics.Debug.WriteLine($"[Webcam] Frame {_frameCount}: {width}x{height}, Format: {bitmap.PixelFormat}, IsWebcamRunning: {_isWebcamRunning}, IsFrozen: {_isImageFrozen}");
 }
 
 // Ensure bitmap is in the correct format (24bppRgb)
 System.Drawing.Bitmap? convertedBitmap = null;
 System.Drawing.Bitmap sourceBitmap = bitmap;
 
 if (bitmap.PixelFormat != System.Drawing.Imaging.PixelFormat.Format24bppRgb)
 {
 if (_frameCount == 1)
 System.Diagnostics.Debug.WriteLine($"[Webcam] Converting from {bitmap.PixelFormat} to Format24bppRgb");
 
 // Convert to 24bpp RGB
 convertedBitmap = new System.Drawing.Bitmap(width, height, System.Drawing.Imaging.PixelFormat.Format24bppRgb);
 using (var g = System.Drawing.Graphics.FromImage(convertedBitmap))
 {
 g.DrawImage(bitmap, 0, 0, width, height);
 }
 sourceBitmap = convertedBitmap;
 }
 
 try
 {
 // Lock the bitmap data
 var bmpData = sourceBitmap.LockBits(
 new System.Drawing.Rectangle(0, 0, width, height),
 System.Drawing.Imaging.ImageLockMode.ReadOnly,
 System.Drawing.Imaging.PixelFormat.Format24bppRgb);

 try
 {
 int stride = bmpData.Stride;
 int bytes = Math.Abs(stride) * height;
 
 if (_frameCount == 1)
 {
 System.Diagnostics.Debug.WriteLine($"[Webcam] Stride: {stride}, Total bytes: {bytes}");
 }
 
 // Copy to managed byte array (safe to pass across threads)
 byte[] pixelData = new byte[bytes];
 System.Runtime.InteropServices.Marshal.Copy(bmpData.Scan0, pixelData, 0, bytes);
 
 if (_frameCount == 1)
 {
 System.Diagnostics.Debug.WriteLine($"[Webcam] Pixel data copied to byte array, dispatching to UI thread...");
 }
 
 // Now dispatch the safe byte array to UI thread
 Dispatcher.BeginInvoke(new Action(() =>
 {
 try
 {
 // Final check before updating
 if (_isImageFrozen || !_isWebcamRunning || _writableBitmap == null)
 {
 return;
 }
 
 if (_frameCount == 1)
 {
 System.Diagnostics.Debug.WriteLine($"[Webcam] UI thread: About to update WriteableBitmap");
 }
 
 // Lock and update the WriteableBitmap
 _writableBitmap.Lock();
 try
 {
 // Copy from byte array to WriteableBitmap
 var rect = new Int32Rect(0, 0, width, height);
 _writableBitmap.WritePixels(rect, pixelData, stride, 0);
 _writableBitmap.AddDirtyRect(rect);
 
 if (_frameCount == 1)
 {
 System.Diagnostics.Debug.WriteLine($"[Webcam] UI thread: WriteableBitmap updated successfully!");
 }
 }
 finally
 {
 _writableBitmap.Unlock();
 }
 
 if (_frameCount % 30 == 0)
 {
 System.Diagnostics.Debug.WriteLine($"[Webcam] Frame {_frameCount} displayed successfully");
 }
 }
 catch (Exception uiEx)
 {
 // UI thread exception - don't crash
 System.Diagnostics.Debug.WriteLine($"[Webcam] UI update error on frame {_frameCount}: {uiEx.Message}");
 }
 }), System.Windows.Threading.DispatcherPriority.Render);
 }
 finally
 {
 sourceBitmap.UnlockBits(bmpData);
 }
 }
 finally
 {
 convertedBitmap?.Dispose();
 }
 }
 }
 catch (Exception ex)
 {
 // Frame processing exception - don't crash, just skip this frame
 System.Diagnostics.Debug.WriteLine($"[Webcam] Frame {_frameCount} processing error: {ex.Message}");
 }
 }

 }
}
