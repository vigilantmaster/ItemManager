using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Threading.Tasks;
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
            
            // Load last used category from settings
            LoadLastCategory();

            // Ensure any running webcam is stopped when the window closes
            this.Closing += MainWindow_Closing;
        }

        // Events are wired in XAML; no additional bindings required
        
        private void LoadLastCategory()
        {
            try
            {
                string? lastCategory = Properties.Settings.Default.LastCategory;
                if (!string.IsNullOrWhiteSpace(lastCategory))
                {
                    _lastUsedCategory = lastCategory;
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Failed to load last category: {ex.Message}");
            }
        }
        
        private void SaveLastCategory(string category)
        {
            try
            {
                Properties.Settings.Default.LastCategory = category;
                Properties.Settings.Default.Save();
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Failed to save last category: {ex.Message}");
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
            // Ensure cameras loaded
            if (CboCameras.Items.Count == 0)
            {
                LoadCameraDevices();
            }
            InitializeCropOverlay();
            
            // Initialize autocomplete for form fields
            InitializeAutocomplete();
            
            // Initialize Gemini for value search
            InitializeGemini();
            
            // Gemini removed - not needed for offline environment
            // UpdateGeminiStatus();
            
            // OCR disabled – skip provider initialization and notifications
            
            // Migration check removed - user can run Smart Migration manually from Tools tab
            
            // Check for updates on startup (silent - only shows if update available)
            if (Properties.Settings.Default.CheckForUpdatesOnStartup)
            {
                _ = CheckForUpdatesAsync(silent: true);
            }
        }

        private void InitializeAutocomplete()
        {
            // Setup autocomplete for Name field
            AutocompleteHelper.Attach(TxtName, (input) => GetNameSuggestions(input));
            
            // Setup autocomplete for Company field
            AutocompleteHelper.Attach(TxtCompany, (input) => GetCompanySuggestions(input));
            
            // Setup autocomplete for Location field
            AutocompleteHelper.Attach(TxtLocation, (input) => GetLocationSuggestions(input));
            
            // Setup autocomplete for Category ComboBox
            AutocompleteHelper.AttachToComboBox(CmbCategory, (input) => GetCategorySuggestions(input));
        }

        private IEnumerable<string> GetNameSuggestions(string input)
        {
            if (string.IsNullOrWhiteSpace(input)) return Enumerable.Empty<string>();
            
            return ItemsCollection
                .Where(item => !string.IsNullOrWhiteSpace(item.Name) && 
                              item.Name.StartsWith(input, StringComparison.OrdinalIgnoreCase))
                .Select(item => item.Name)
                .Distinct()
                .OrderBy(name => name)
                .Take(10);
        }

        private IEnumerable<string> GetCompanySuggestions(string input)
        {
            if (string.IsNullOrWhiteSpace(input)) return Enumerable.Empty<string>();
            
            return ItemsCollection
                .Where(item => !string.IsNullOrWhiteSpace(item.Company) && 
                              item.Company.StartsWith(input, StringComparison.OrdinalIgnoreCase))
                .Select(item => item.Company)
                .Distinct()
                .OrderBy(company => company)
                .Take(10);
        }

        private IEnumerable<string> GetLocationSuggestions(string input)
        {
            if (string.IsNullOrWhiteSpace(input)) return Enumerable.Empty<string>();
            
            return ItemsCollection
                .Where(item => !string.IsNullOrWhiteSpace(item.Location) && 
                              item.Location.StartsWith(input, StringComparison.OrdinalIgnoreCase))
                .Select(item => item.Location)
                .Distinct()
                .OrderBy(location => location)
                .Take(10);
        }

        private IEnumerable<string> GetCategorySuggestions(string input)
        {
            if (string.IsNullOrWhiteSpace(input)) return Enumerable.Empty<string>();
            
            return ItemsCollection
                .Where(item => !string.IsNullOrWhiteSpace(item.Category) && 
                              item.Category.StartsWith(input, StringComparison.OrdinalIgnoreCase))
                .Select(item => item.Category)
                .Distinct()
                .OrderBy(category => category)
                .Take(10);
        }

        /// <summary>
        /// Tracks mouse movement over the Submit tab to detect hover over decorative image.
        /// Changes image opacity based on mouse position to reveal buttons underneath.
        /// </summary>
        private void SubmitTabGrid_MouseMove(object sender, System.Windows.Input.MouseEventArgs e)
        {
            if (DecorativeImage == null || SubmitTabGrid == null) return;

            // Get mouse position relative to the grid
            var mousePos = e.GetPosition(SubmitTabGrid);
            
            // Get the decorative image's position and size
            var imagePos = DecorativeImage.TransformToAncestor(SubmitTabGrid).Transform(new Point(0, 0));
            var imageWidth = DecorativeImage.ActualWidth;
            var imageHeight = DecorativeImage.ActualHeight;
            
            // Check if mouse is over the image area
            bool isOverImage = mousePos.X >= imagePos.X && 
                              mousePos.X <= imagePos.X + imageWidth &&
                              mousePos.Y >= imagePos.Y && 
                              mousePos.Y <= imagePos.Y + imageHeight;
            
            // Update opacity based on hover state
            DecorativeImage.Opacity = isOverImage ? 0.15 : 0.85;
        }

        /// <summary>
        /// Handles mouse entering the decorative image area (not used with IsHitTestVisible=False).
        /// Kept for potential future use.
        /// </summary>
        private void DecorativeImage_MouseEnter(object sender, System.Windows.Input.MouseEventArgs e)
        {
            if (DecorativeImage != null)
            {
                DecorativeImage.Opacity = 0.15;
            }
        }

        /// <summary>
        /// Handles mouse leaving the decorative image area (not used with IsHitTestVisible=False).
        /// Kept for potential future use.
        /// </summary>
        private void DecorativeImage_MouseLeave(object sender, System.Windows.Input.MouseEventArgs e)
        {
            if (DecorativeImage != null)
            {
                DecorativeImage.Opacity = 0.85;
            }
        }

        /// <summary>
        /// Check for application updates from GitHub Releases
        /// </summary>
        private async Task CheckForUpdatesAsync(bool silent)
        {
            try
            {
                string currentVersion = Assembly.GetExecutingAssembly()
                    .GetName().Version?.ToString(3) ?? "1.6.1";
                
                var checker = new UpdateChecker(currentVersion);
                var updateInfo = await checker.CheckForUpdatesAsync();

                if (updateInfo == null)
                {
                    if (!silent)
                    {
                        MessageBox.Show("Unable to check for updates.\n\nPlease check your internet connection.", 
                            "Update Check Failed", MessageBoxButton.OK, MessageBoxImage.Warning);
                    }
                    return;
                }

                if (!updateInfo.IsUpdateAvailable)
                {
                    if (!silent)
                    {
                        MessageBox.Show($"You have the latest version ({updateInfo.CurrentVersion})!", 
                            "No Updates", MessageBoxButton.OK, MessageBoxImage.Information);
                    }
                    return;
                }

                // Show update notification
                var releaseNotes = updateInfo.ReleaseNotes.Length > 300 
                    ? updateInfo.ReleaseNotes.Substring(0, 300) + "..." 
                    : updateInfo.ReleaseNotes;

                var result = MessageBox.Show(
                    $"A new version is available!\n\n" +
                    $"Current version: {updateInfo.CurrentVersion}\n" +
                    $"Latest version: {updateInfo.LatestVersion}\n\n" +
                    $"Release Notes:\n{releaseNotes}\n\n" +
                    $"Would you like to download and install this update?",
                    "Update Available",
                    MessageBoxButton.YesNo,
                    MessageBoxImage.Information);

                if (result == MessageBoxResult.Yes)
                {
                    // Download and install
                    var progress = new Progress<int>();
                    bool success = await checker.DownloadAndInstallUpdateAsync(updateInfo, progress);
                    
                    if (!success)
                    {
                        MessageBox.Show("Update download was cancelled or failed.", 
                            "Update", MessageBoxButton.OK, MessageBoxImage.Information);
                    }
                }
            }
            catch (Exception ex)
            {
                if (!silent)
                {
                    MessageBox.Show($"Error checking for updates: {ex.Message}", 
                        "Update Error", MessageBoxButton.OK, MessageBoxImage.Error);
                }
                System.Diagnostics.Debug.WriteLine($"[Update] Error: {ex}");
            }
        }

        /// <summary>
        /// Manual update check triggered by user (from Help menu)
        /// </summary>
        private async void BtnCheckForUpdates_Click(object sender, RoutedEventArgs e)
        {
            await CheckForUpdatesAsync(silent: false);
        }

    }
}

