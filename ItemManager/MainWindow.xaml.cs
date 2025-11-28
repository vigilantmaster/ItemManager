using System;
using System.IO;
using System.Reflection;
using System.Windows;
using System.Windows.Controls;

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
            
            // Check OCR availability and update Tools tab status
            await UpdateOcrStatusAsync();
            
            // Show friendly notification if OCR is not available
            CheckOcrAvailabilityAndNotify();
            
            // Migration check removed - user can run Smart Migration manually from Tools tab
        }

        /// <summary>
        /// Checks if OCR is available and shows a friendly one-time notification if not
        /// </summary>
        private void CheckOcrAvailabilityAndNotify()
        {
            try
            {
                // Check if we've already shown the notification this session
                if (Application.Current.Properties.Contains("OcrNotificationShown"))
                {
                    return;
                }

                bool ocrAvailable = YoloOcrClient.IsAvailable();
                if (!ocrAvailable)
                {
                    // Mark as shown for this session
                    Application.Current.Properties["OcrNotificationShown"] = true;

                    var result = MessageBox.Show(
                        "👋 Welcome to ItemManager!\n\n" +
                        "📸 OCR Text Recognition is not set up yet.\n\n" +
                        "OCR allows you to automatically scan product names from images.\n" +
                        "It's fast (2-3 seconds), accurate, and works offline!\n\n" +
                        "Would you like to set up OCR now?\n\n" +
                        "(You can also set it up later from the Tools tab)",
                        "OCR Setup",
                        MessageBoxButton.YesNo,
                        MessageBoxImage.Information);

                    if (result == MessageBoxResult.Yes)
                    {
                        // Switch to Tools tab
                        var tabControl = this.FindName("MainTabControl") as TabControl;
                        if (tabControl != null)
                        {
                            // Find Tools tab (index 2: Submit, View, Tools)
                            tabControl.SelectedIndex = 2;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[OCR Notification] Error: {ex.Message}");
            }
        }
    }
}