using System;
using System.IO;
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
        /// - Check for old ID formats and offer automatic migration
        /// - Register a handler to stop the webcam on window close
        /// </summary>
        public MainWindow()
        {
            InitializeComponent();

            // Initialize camera list and UI
            LoadCameraDevices();

            // Ensure data directories and files exist
            Directory.CreateDirectory(_imagesPath);
            InitializeExcelFile();

            // Load existing data
            LoadCategories();
            LoadItemsToGrid();

            // Check if migration is needed and prompt user
            CheckAndPromptForMigration();

            // Ensure any running webcam is stopped when the window closes
            this.Closing += MainWindow_Closing;
        }

        /// <summary>
        /// Checks if the database contains old ID formats (GUID or 3-digit)
        /// and prompts the user to migrate to the new 4-digit sequential format.
        /// </summary>
        private void CheckAndPromptForMigration()
        {
            try
            {
                var migrationUtility = new MigrationUtility(_excelFilePath, _imagesPath);

                // Check if migration is needed
                bool needsMigration = migrationUtility.IsMigrationNeeded(out string reason);

                if (needsMigration)
                {
                    // Prompt user to migrate
                    var result = MessageBox.Show(
                        "Old ID Format Detected!\n\n" +
                        $"{reason}\n\n" +
                        "Would you like to convert your inventory to the new 4-digit sequential ID format?\n\n" +
                        "Benefits:\n" +
                        "• Human-readable IDs (0001, 0002, 0003...)\n" +
                        "• Better organization and sorting\n" +
                        "• Unlimited capacity with automatic expansion\n\n" +
                        "A complete backup will be created before migration.\n\n" +
                        "Migrate now?",
                        "Database Migration Available",
                        MessageBoxButton.YesNo,
                        MessageBoxImage.Question);

                    if (result == MessageBoxResult.Yes)
                    {
                        // Perform migration
                        PerformAutomaticMigration(migrationUtility);
                    }
                }
            }
            catch (Exception ex)
            {
                // Log error but don't crash the application
                LogError("Failed to check for migration at startup", ex);
            }
        }

        /// <summary>
        /// Performs automatic migration with user feedback.
        /// </summary>
        private void PerformAutomaticMigration(MigrationUtility migrationUtility)
        {
            try
            {
                // Show progress message
                var progressWindow = new Window
                {
                    Title = "Migrating...",
                    Width = 400,
                    Height = 150,
                    WindowStartupLocation = WindowStartupLocation.CenterOwner,
                    Owner = this,
                    ResizeMode = ResizeMode.NoResize,
                    Content = new System.Windows.Controls.TextBlock
                    {
                        Text = "Migration in progress...\nPlease wait.",
                        FontSize = 16,
                        TextAlignment = TextAlignment.Center,
                        VerticalAlignment = VerticalAlignment.Center,
                        Margin = new Thickness(20)
                    }
                };

                progressWindow.Show();

                // Force UI update
                System.Windows.Threading.Dispatcher.CurrentDispatcher.Invoke(
                    System.Windows.Threading.DispatcherPriority.Background,
                    new Action(delegate { }));

                // Run migration
                var migrationResult = migrationUtility.MigrateToNewFormat();

                progressWindow.Close();

                // Show results
                if (migrationResult.Success)
                {
                    string detailedMessage = $"{migrationResult.Message}\n\n" +
                        $"Items converted: {migrationResult.ItemsConverted}\n" +
                        $"Files renamed: {migrationResult.FilesRenamed}\n\n";

                    if (!string.IsNullOrEmpty(migrationResult.BackupPath))
                    {
                        detailedMessage += $"Backup location:\n{migrationResult.BackupPath}\n\n";
                    }

                    detailedMessage += "Your inventory will now refresh with the new IDs.";

                    MessageBox.Show(detailedMessage, "Migration Complete",
                        MessageBoxButton.OK, MessageBoxImage.Information);

                    // Refresh the data
                    LoadItemsToGrid();
                    LoadCategories();
                }
                else
                {
                    string errorMessage = migrationResult.Message;
                    if (!string.IsNullOrEmpty(migrationResult.ErrorDetails))
                    {
                        errorMessage += $"\n\nDetails:\n{migrationResult.ErrorDetails}";
                    }

                    MessageBox.Show(errorMessage, "Migration Failed",
                        MessageBoxButton.OK, MessageBoxImage.Error);
                }
            }
            catch (Exception ex)
            {
                LogError("Automatic migration failed", ex);
                MessageBox.Show(
                    "Migration failed due to an unexpected error.\n\n" +
                    $"Error: {ex.Message}\n\n" +
                    $"Details have been logged to:\n{_errorLogPath}",
                    "Migration Error",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);
            }
        }

        private void Window_Loaded(object sender, RoutedEventArgs e)
        {
            InitializeCropOverlay();
        }
    }
}