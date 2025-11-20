using AForge.Video;
using AForge.Video.DirectShow;
using System.Linq;
using System.Windows;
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

 /// <summary>
 /// Discovers available video input devices and populates the camera ComboBox.
 /// If no devices are found, the capture button is disabled and the user is
 /// informed via a message box.
 /// </summary>
 private void LoadCameraDevices()
 {
 // Find all available video input devices
 _videoDevices = new FilterInfoCollection(FilterCategory.VideoInputDevice);

 if (_videoDevices.Count >0)
 {
 foreach (FilterInfo device in _videoDevices)
 {
 CboCameras.Items.Add(device.Name);
 }
 CboCameras.SelectedIndex =0; // Select the first camera by default
 }
 else
 {
 MessageBox.Show("No video devices found on this system.");
 BtnCaptureWebcam.IsEnabled = false; // Disable the button if no cameras exist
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

 //5. Stop the webcam stream
 StopWebcam();
 
 //6. Show crop button
 BtnCropImage.Visibility = Visibility.Visible;
 BtnResetCrop.Visibility = Visibility.Collapsed;

 //7. Automatically trigger OCR scan
 await TriggerOcrScanAsync();
 }

 /// <summary>
 /// Starts the selected webcam device and prepares the WriteableBitmap used
 /// for rendering frames to the WPF Image control. Performs defensive checks
 /// in case the device does not expose video capability information.
 /// </summary>
 private void StartWebcam()
 {
 //1. Check if a camera is selected
 if (CboCameras.SelectedIndex == -1)
 {
 MessageBox.Show("Please select a video device.");
 return;
 }

 //2. Stop the current webcam if it's running
 StopWebcam();

 // MODIFIED: Clear any previous capture
 _isImageFrozen = false;
 _frozenImage = null;
 _selectedImagePath = null; // Clear file path
 _originalImage = null;
 
 // Hide crop buttons
 BtnCropImage.Visibility = Visibility.Collapsed;
 BtnResetCrop.Visibility = Visibility.Collapsed;
 CropRectangle.Visibility = Visibility.Collapsed;

 //3. Get the selected device
 int selectedDeviceIndex = CboCameras.SelectedIndex;
 string selectedDeviceMoniker = _videoDevices[selectedDeviceIndex].MonikerString;
 _videoSource = new VideoCaptureDevice(selectedDeviceMoniker);
 _videoSource.NewFrame += VideoSource_NewFrame;

 //4. Safely get video dimensions (avoids potential crash)
 var videoCapability = _videoSource.VideoCapabilities.FirstOrDefault();
 if (videoCapability == null)
 {
 MessageBox.Show("Cannot determine video resolution for this device.");
 _videoSource = null; // Prevent further errors
 return;
 }
 int width = videoCapability.FrameSize.Width;
 int height = videoCapability.FrameSize.Height;

 //5. Initialize WriteableBitmap and start the source
 _writableBitmap = new WriteableBitmap(width, height,96,96, PixelFormats.Bgr24, null);
 ImgPreview.Source = _writableBitmap;
 _videoSource.Start();

 _isWebcamRunning = true;
 BtnCaptureWebcam.Content = "Stop Webcam";

 // Show new "Take Picture" button
 BtnFreezeCapture.Visibility = Visibility.Visible;
 }

 /// <summary>
 /// Stops the webcam gracefully and detaches event handlers. The method sets
 /// `_isImageFrozen` to true so the NewFrame handler will not write additional
 /// frames. The frozen preview is intentionally left in place so the user can
 /// submit the captured image without reloading it.
 /// </summary>
 private void StopWebcam()
 {
 // Signal to stop processing frames
 _isImageFrozen = true;

 if (_videoSource != null && _videoSource.IsRunning)
 {
 _videoSource.SignalToStop();
 _videoSource.NewFrame -= VideoSource_NewFrame;
 _videoSource = null;
 }
 _isWebcamRunning = false;
 BtnCaptureWebcam.Content = "Start Webcam";

 // Hide the "Take Picture" button
 BtnFreezeCapture.Visibility = Visibility.Collapsed;

 // DO NOT clear ImgPreview.Source here, so the frozen image persists
 }

 /// <summary>
 /// Event handler invoked by the AForge video pipeline for each incoming
 /// frame. The method copies raw pixel data from the source System.Drawing
 /// bitmap into the WriteableBitmap efficiently and uses the Dispatcher to
 /// perform UI updates.
 /// </summary>
 private void VideoSource_NewFrame(object sender, NewFrameEventArgs eventArgs)
 {
 // Check if we have frozen the image
 if (_isImageFrozen) return;

 // Use the original frame directly, no need to clone
 using (var bitmap = (System.Drawing.Bitmap)eventArgs.Frame)
 {
 // Get a lock on the bitmap's data
 var data = bitmap.LockBits(
 new System.Drawing.Rectangle(0,0, bitmap.Width, bitmap.Height),
 System.Drawing.Imaging.ImageLockMode.ReadOnly,
 bitmap.PixelFormat);

 try
 {
 // Update the WriteableBitmap on the UI thread
 Dispatcher.Invoke(() =>
 {
 // Double-check if frozen *just* before writing
 if (!_isImageFrozen && _writableBitmap != null)
 {
 // Lock the WriteableBitmap
 _writableBitmap.Lock();

 // Copy the pixel data from the source bitmap to the WriteableBitmap
 _writableBitmap.WritePixels(
 new Int32Rect(0,0, data.Width, data.Height), // Destination rect
 data.Scan0, // Source buffer pointer
 data.Stride * data.Height, // Source buffer size
 data.Stride); // Source stride

 // Unlock the WriteableBitmap
 _writableBitmap.Unlock();
 }
 });
 }
 finally
 {
 // Always unlock the bitmap's data
 bitmap.UnlockBits(data);
 }
 }
 }

 }
}
