using System;
using System.IO;
using System.Reflection;
using System.Windows;
using ItemManager.Views;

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
        // Forwarding properties for migrated Submit tab controls
        private ItemManager.Views.SubmitItemTab? _submitTabCache;
        private ItemManager.Views.SubmitItemTab? SubmitTabControl
        {
            get
            {
                if (_submitTabCache != null) return _submitTabCache;
                foreach (var child in LogicalTreeHelper.GetChildren(this))
                {
                    if (child is System.Windows.Controls.TabControl tc)
                    {
                        foreach (var item in tc.Items)
                        {
                            if (item is System.Windows.Controls.TabItem ti && ti.Content is ItemManager.Views.SubmitItemTab sit)
                            {
                                _submitTabCache = sit;
                                return sit;
                            }
                        }
                    }
                }
                return null;
            }
        }
        private System.Windows.Controls.Image ImgPreview => SubmitTabControl!.ImgPreview;
        private System.Windows.Controls.Canvas ImageCanvas => SubmitTabControl!.ImageCanvas;
        private System.Windows.Shapes.Rectangle CropRectangle => SubmitTabControl!.CropRectangle;
        private System.Windows.Controls.Button BtnCaptureWebcam => SubmitTabControl!.BtnCaptureWebcam;
        private System.Windows.Controls.Button BtnChooseFile => SubmitTabControl!.BtnChooseFile;
        private System.Windows.Controls.Button BtnFreezeCapture => SubmitTabControl!.BtnFreezeCapture;
        private System.Windows.Controls.ComboBox CboCameras => SubmitTabControl!.CboCameras;
        private System.Windows.Controls.TextBlock StatusHint => SubmitTabControl!.StatusHint;
        private System.Windows.Controls.Button BtnCropImage => SubmitTabControl!.BtnCropImage;
        private System.Windows.Controls.Button BtnResetCrop => SubmitTabControl!.BtnResetCrop;
        private System.Windows.Controls.Button BtnClearSelection => SubmitTabControl!.BtnClearSelection;
        private System.Windows.Controls.Button BtnEnterCropMode => SubmitTabControl!.BtnEnterCropMode;
        private System.Windows.Controls.Button BtnSubmit => SubmitTabControl!.BtnSubmit;
        private System.Windows.Controls.Button BtnCancelEdit => SubmitTabControl!.BtnCancelEdit;
        private System.Windows.Controls.TextBox TxtName => SubmitTabControl!.TxtName;
        private System.Windows.Controls.TextBox TxtCompany => SubmitTabControl!.TxtCompany;
        private System.Windows.Controls.TextBox TxtLocation => SubmitTabControl!.TxtLocation;
        private System.Windows.Controls.TextBox TxtDescription => SubmitTabControl!.TxtDescription;
        private System.Windows.Controls.TextBox TxtValue => SubmitTabControl!.TxtValue;
        private System.Windows.Controls.ComboBox CmbCategory => SubmitTabControl!.CmbCategory;
        private System.Windows.Controls.Button BtnScanName => SubmitTabControl!.BtnScanName;
        private System.Windows.Controls.ComboBox CmbOcrProvider => SubmitTabControl!.CmbOcrProvider;
        private System.Windows.Controls.Canvas OcrOverlayCanvas => SubmitTabControl!.OcrOverlayCanvas;
        private System.Windows.Shapes.Rectangle ScanRectangle => SubmitTabControl!.ScanRectangle;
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

            // Initialize camera list and UI (will be retried after loaded if SubmitTab not found yet)
            if (SubmitTabControl != null) LoadCameraDevices();

            // Ensure data directories and files exist
            Directory.CreateDirectory(_imagesPath);
            InitializeExcelFile();

            // Load existing data
            LoadCategories();
            LoadItemsToGrid();

            // Ensure any running webcam is stopped when the window closes
            this.Closing += MainWindow_Closing;
        }

        private void SetupSubmitTabBindings()
        {
            try
            {
                if (SubmitTabControl == null) return;

                // Hook events previously defined in XAML
                SubmitTabControl.ImgPreview.MouseLeftButtonDown += ImgPreview_MouseLeftButtonDown;
                SubmitTabControl.ImgPreview.MouseMove += ImgPreview_MouseMove;
                SubmitTabControl.ImgPreview.MouseLeftButtonUp += ImgPreview_MouseLeftButtonUp;

                SubmitTabControl.CboCameras.SelectionChanged += CboCameras_SelectionChanged;
                SubmitTabControl.BtnCaptureWebcam.Click += BtnCaptureWebcam_Click;
                SubmitTabControl.BtnChooseFile.Click += BtnChooseFile_Click;
                SubmitTabControl.BtnFreezeCapture.Click += BtnFreezeCapture_Click;

                SubmitTabControl.BtnScanName.Click += BtnScanName_Click;
                SubmitTabControl.CmbOcrProvider.SelectionChanged += CmbOcrProvider_SelectionChanged;

                SubmitTabControl.BtnSubmit.Click += BtnSubmit_Click;
                SubmitTabControl.BtnCancelEdit.Click += BtnCancelEdit_Click;
                SubmitTabControl.BtnEnterCropMode.Click += BtnEnterCropMode_Click;
                SubmitTabControl.BtnClearSelection.Click += BtnClearSelection_Click;
                SubmitTabControl.BtnCropImage.Click += BtnCropImage_Click;
                SubmitTabControl.BtnResetCrop.Click += BtnResetCrop_Click;
            }
            catch (Exception ex)
            {
                // Non-critical; log and continue
                LogError("SetupSubmitTabBindings failed", ex);
            }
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
            // Now visual tree is built; wire events
            SetupSubmitTabBindings();
            if (SubmitTabControl != null && CboCameras.Items.Count == 0)
            {
                LoadCameraDevices();
            }
            InitializeCropOverlay();
            
            // Gemini removed - not needed for offline environment
            // UpdateGeminiStatus();
            
            // OCR disabled – skip provider initialization and notifications
            
            // Migration check removed - user can run Smart Migration manually from Tools tab
        }

    }
}
