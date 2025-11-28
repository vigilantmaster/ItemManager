using System;
using System.IO;
using System.Reflection;
using System.Windows;

namespace ItemManager
{
    /// <summary>
    /// MainWindow code-behind partial class.
    ///
    /// This file contains the primary constructor for the main window and wires up
    /// initial application state such as loading camera devices, ensuring the data
    /// folders and Excel file exist, and populating UI elements with existing data.
    /// The implementation is split across partial classes: Actions, Data, and Webcam
    /// to keep concerns separated (UI actions, data access, and webcam handling).
    /// </summary>
    public partial class MainWindow : Window
    {
        /// <summary>
        /// Initializes a new instance of the <see cref="MainWindow"/> class.
        /// The constructor performs startup tasks:
        /// - Initialize UI components (XAML)
        /// - Detect available camera devices and populate the camera ComboBox
        /// - Ensure data folders and the Inventory Excel file exist
        /// - Load known categories and existing inventory records into the grid
        /// - Register a handler to stop the webcam on window close
        /// Note: Migration is now manual from the Tools tab
        /// </summary>
        public MainWindow()
        {
            InitializeComponent();

            // Load version from assembly
            LoadVersionInfo();

            // Initialize camera list and UI
            LoadCameraDevices();

            // Ensure data directories and files exist
            Directory.CreateDirectory(_imagesPath);
            InitializeExcelFile();

            // Load existing data
            LoadCategories();
            LoadItemsToGrid();

            // Ensure any running webcam is stopped when the window closes
            this.Closing += MainWindow_Closing;
        }

        private void LoadVersionInfo()
        {
            try
            {
                var version = Assembly.GetExecutingAssembly().GetName().Version;
                if (version != null && TxtVersion != null)
                {
                    TxtVersion.Text = $"{version.Major}.{version.Minor}.{version.Build}";
                }
            }
            catch
            {
                // If version loading fails, keep default
            }
        }

        private async void Window_Loaded(object sender, RoutedEventArgs e)
        {
            InitializeCropOverlay();
            
            // Gemini removed - not needed for offline environment
            // UpdateGeminiStatus();
            
            // Initialize OCR provider dropdown
            await InitializeOcrProvidersAsync();
            
            // Check OCR status and update Tools tab
            await RefreshOcrStatusAsync();
            
            // Show one-time OCR notification if not available
            CheckOcrAvailabilityNotification();
            
            // Migration check removed - user can run Smart Migration manually from Tools tab
        }

        /// <summary>
        /// Refreshes the OCR status display in the Tools tab
        /// </summary>
        private async Task RefreshOcrStatusAsync()
        {
            try
            {
                var ocrStatusText = this.FindName("OcrStatusText") as System.Windows.Controls.TextBlock;
                var ocrSetupBorder = this.FindName("OcrSetupBorder") as System.Windows.Controls.Border;
                
                if (ocrStatusText == null || ocrSetupBorder == null) return;

                bool isAvailable = YoloOcrClient.IsAvailable();
                
                await Dispatcher.InvokeAsync(() =>
                {
                    if (isAvailable)
                    {
                        ocrStatusText.Text = "✅ OCR is installed and ready!\n\n" +
                                           "Status: YOLO + EasyOCR detected\n" +
                                           "You can now use the 'Scan' button to extract text from images.";
                        ocrSetupBorder.BorderBrush = new System.Windows.Media.SolidColorBrush(
                            (System.Windows.Media.Color)System.Windows.Media.ColorConverter.ConvertFromString("#4CAF50"));
                    }
                    else
                    {
                        ocrStatusText.Text = "⚠️ OCR is not currently available\n\n" +
                                           "Python and OCR packages need to be installed.\n" +
                                           "Click the button below to set up OCR text recognition.";
                        ocrSetupBorder.BorderBrush = new System.Windows.Media.SolidColorBrush(
                            (System.Windows.Media.Color)System.Windows.Media.ColorConverter.ConvertFromString("#FF9800"));
                    }
                });
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[OCR Status] Error updating status: {ex.Message}");
            }
        }

        /// <summary>
        /// Shows a one-time notification if OCR is not available (only on first run)
        /// </summary>
        private void CheckOcrAvailabilityNotification()
        {
            try
            {
                // Check if we've already shown this notification
                string appDataPath = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
                string appFolder = Path.Combine(appDataPath, "ItemManager");
                string notificationFile = Path.Combine(appFolder, ".ocr_notification_shown");

                if (File.Exists(notificationFile)) return; // Already shown

                // Check if OCR is available
                bool isAvailable = YoloOcrClient.IsAvailable();
                
                if (!isAvailable)
                {
                    // Show notification
                    var result = MessageBox.Show(
                        "Welcome to ItemManager!\n\n" +
                        "OCR text recognition is not currently available.\n\n" +
                        "OCR allows you to automatically extract text from product labels and images.\n\n" +
                        "Would you like to go to the Tools tab to set it up now?\n\n" +
                        "(You can also set it up later from the Tools tab)",
                        "OCR Setup Available",
                        MessageBoxButton.YesNo,
                        MessageBoxImage.Information);

                    // Mark notification as shown
                    Directory.CreateDirectory(appFolder);
                    File.WriteAllText(notificationFile, DateTime.Now.ToString());

                    // Navigate to Tools tab if user wants to
                    if (result == MessageBoxResult.Yes)
                    {
                        // Find and select the Tools tab
                        var tabControl = this.FindName("MainTabControl") as System.Windows.Controls.TabControl;
                        if (tabControl != null)
                        {
                            // Find Tools tab (should be index 2: Submit, View, Tools, Help)
                            for (int i = 0; i < tabControl.Items.Count; i++)
                            {
                                var tabItem = tabControl.Items[i] as System.Windows.Controls.TabItem;
                                if (tabItem?.Header?.ToString() == "Tools")
                                {
                                    tabControl.SelectedIndex = i;
                                    break;
                                }
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[OCR Notification] Error: {ex.Message}");
                // Silent fail - not critical
            }
        }
    }
}