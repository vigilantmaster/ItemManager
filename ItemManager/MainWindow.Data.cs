using ClosedXML.Excel;
using System;
using System.Collections.ObjectModel;
using System.Data;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace ItemManager
{
 public partial class MainWindow
 {
 // Base paths used by the app. Files are stored under the user's Pictures
 // folder in a dedicated `Item manager` directory so images and the workbook
 // are easy to find and grouped with other user photos.
 private readonly string _baseDataPath = Path.Combine(
 Environment.GetFolderPath(Environment.SpecialFolder.MyPictures),
 "Item manager");

 // Path where imported or captured images are saved. Images are organized
 // into subfolders per category under the base path.
 private readonly string _imagesPath = Path.Combine(
 Environment.GetFolderPath(Environment.SpecialFolder.MyPictures),
 "Item manager", "Images");

 // Full path to the Excel workbook used to persist inventory metadata.
 // The app uses ClosedXML to read/write an .xlsx file located here.
 private readonly string _excelFilePath = Path.Combine(
 Environment.GetFolderPath(Environment.SpecialFolder.MyPictures),
 "Item manager", "Inventory.xlsx");

 // Path to the error log file
 private readonly string _errorLogPath = Path.Combine(
 Environment.GetFolderPath(Environment.SpecialFolder.MyPictures),
 "Item manager", "ErrorLog.txt");

 // Observable collection used as DataGrid ItemsSource
 public ObservableCollection<ItemRow> ItemsCollection { get; } = new ObservableCollection<ItemRow>();

 // Track loading state
 private bool _isLoadingItems = false;

 /// <summary>
 /// Logs an error message to the error log file with timestamp.
 /// </summary>
 private void LogError(string context, Exception ex)
 {
 try
 {
 string logEntry = $"[{DateTime.Now:yyyy-MM-dd HH:mm:ss}] {context}\n" +
 $"Exception Type: {ex.GetType().Name}\n" +
 $"Message: {ex.Message}\n" +
 $"Stack Trace: {ex.StackTrace}\n" +
 $"-----------------------------------\n\n";

 File.AppendAllText(_errorLogPath, logEntry);
 }
 catch
 {
 // If logging fails, silently continue (don't crash on logging failure)
 }
 }

 /// <summary>
 /// Checks if the Excel file is currently open/locked by another process.
 /// Returns true if the file is accessible for reading and writing.
 /// Logs the error if the file is locked.
 /// </summary>
 private bool IsExcelFileAvailable(out string errorReason)
 {
 errorReason = string.Empty;

 if (!File.Exists(_excelFilePath))
 {
 return true; // File doesn't exist, so it's "available"
 }

 try
 {
 // Try to open the file with exclusive access
 using (FileStream stream = new FileStream(_excelFilePath, FileMode.Open, FileAccess.ReadWrite, FileShare.None))
 {
 stream.Close();
 }
 return true;
 }
 catch (IOException ex)
 {
 // File is locked/open in another application
 errorReason = $"File is locked by another process. {ex.Message}";
 LogError("Excel file access check failed", ex);
 return false;
 }
 catch (Exception ex)
 {
 // Other unexpected errors
 errorReason = $"Unexpected error accessing file. {ex.Message}";
 LogError("Unexpected error during Excel file access check", ex);
 return false;
 }
 }

 /// <summary>
 /// Checks if Excel file is available and prompts user to close it if locked.
 /// Returns true if file is ready for writing, false if user cancels or file remains locked.
 /// </summary>
 private bool EnsureExcelFileIsAvailable()
 {
 if (IsExcelFileAvailable(out string errorReason))
 {
 return true; // File is available, proceed
 }

 // File is locked - alert the user
 MessageBox.Show(
 "The Inventory.xlsx file is currently open in another application (such as Microsoft Excel).\n\n" +
 "Please close the file to continue saving.",
 "File In Use",
 MessageBoxButton.OK,
 MessageBoxImage.Warning);

 // After user acknowledges, give them a chance to retry
 var result = MessageBox.Show(
 "Have you closed the Excel file?\n\n" +
 "Click Yes to retry saving, or No to cancel.",
 "Ready to Save?",
 MessageBoxButton.YesNo,
 MessageBoxImage.Question);

 if (result == MessageBoxResult.Yes)
 {
 // Check again
 if (IsExcelFileAvailable(out errorReason))
 {
 return true; // Success - file is now available
 }
 else
 {
 MessageBox.Show(
 "Saving was not possible. The file is still in use.\n\n" +
 $"Reason: {errorReason}\n\n" +
 "Please restart the application and try again.\n\n" +
 $"Error details have been logged to:\n{_errorLogPath}",
 "File Still In Use",
 MessageBoxButton.OK,
 MessageBoxImage.Error);
 return false;
 }
 }

 return false; // User cancelled
 }

 /// <summary>
 /// Ensures the Inventory.xlsx workbook exists and initializes a header row
 /// when the file is missing. Uses ClosedXML to create a simple tabular
 /// worksheet with columns: ID, Category, Name, Company, Location, Description, Value, ImagePath.
 /// Sets the Value column to currency format.
 /// </summary>
 private void InitializeExcelFile()
 {
 // Ensure base directories exist (creates parents as needed)
 Directory.CreateDirectory(_baseDataPath);
 Directory.CreateDirectory(_imagesPath);

 if (!File.Exists(_excelFilePath))
 {
 try
 {
 using (var workbook = new XLWorkbook())
 {
 var worksheet = workbook.Worksheets.Add("Inventory");
 // Column order aligned with the DataGrid and UI
 worksheet.Cell(1,1).Value = "ID";
 worksheet.Cell(1,2).Value = "Category";
 worksheet.Cell(1,3).Value = "Name";
 worksheet.Cell(1,4).Value = "Company";
 worksheet.Cell(1,5).Value = "Location";
 worksheet.Cell(1,6).Value = "Description";
 worksheet.Cell(1,7).Value = "Value";
 worksheet.Cell(1,8).Value = "ImagePath";

 var headerRange = worksheet.Range("A1:H1");
 headerRange.Style.Font.Bold = true;
 headerRange.Style.Fill.BackgroundColor = XLColor.LightGray;

 // Set Value column (column G / 7) to currency format
 worksheet.Column(7).Style.NumberFormat.Format = "$#,##0.00";

 workbook.SaveAs(_excelFilePath);
 }
 }
 catch (Exception ex)
 {
 LogError("Failed to initialize Excel file", ex);
 MessageBox.Show(
 "Failed to create the Inventory.xlsx file.\n\n" +
 "Please restart the application and try again.\n\n" +
 $"Error details have been logged to:\n{_errorLogPath}",
 "Initialization Error",
 MessageBoxButton.OK,
 MessageBoxImage.Error);
 }
 }
 }

 /// <summary>
 /// Loads inventory rows from the Excel file into a DataTable and binds it
 /// to the ItemsDataGrid. The method skips the header row and converts the
 /// remaining rows into DataTable rows for easy DataGrid consumption.
 /// Also calculates and updates the running total of all item values.
 /// </summary>
 private async void LoadItemsToGrid()
 {
 // Prevent concurrent loads
 if (_isLoadingItems)
 {
 System.Diagnostics.Debug.WriteLine("[LoadItems] Already loading, skipping duplicate call");
 return;
 }
 
 try
 {
 _isLoadingItems = true;
 
 // Show loading indicator
 //if (LoadingIndicator != null)
 //{
 //    LoadingIndicator.Visibility = Visibility.Visible;
 //}
 
 // Disable edit/delete buttons during load
 if (BtnEditItem != null) BtnEditItem.IsEnabled = false;
 if (BtnDeleteItem != null) BtnDeleteItem.IsEnabled = false;
 
 // Don't clear collection if we already have items (prevents flicker)
 bool hadItems = ItemsCollection.Count > 0;
 
 // Create temporary collection
 var tempCollection = new ObservableCollection<ItemRow>();

 if (!File.Exists(_excelFilePath))
 {
 ItemsCollection.Clear();
 ItemsDataGrid.ItemsSource = ItemsCollection;
 return;
 }

 decimal totalValue = 0;

 await Task.Run(() =>
 {
 try
 {
 using (var workbook = new XLWorkbook(_excelFilePath))
 {
 var worksheet = workbook.Worksheet("Inventory");
 if (worksheet.IsEmpty()) return;

 foreach (var row in worksheet.RowsUsed().Skip(1))
 {
 try
 {
 var item = new ItemRow
 {
 ID = row.Cell(1).GetString(),
 Category = row.Cell(2).GetString(),
 Name = row.Cell(3).GetString(),
 Company = row.Cell(4).GetString(),
 Location = row.Cell(5).GetString(),
 Description = row.Cell(6).GetString(),
 Value = row.Cell(7).GetString(),
 ImagePath = row.Cell(8).GetString().Trim()  // Trim whitespace from path
 };

 // Accumulate total
 if (decimal.TryParse(row.Cell(7).GetString(), out decimal val))
 {
 totalValue += val;
 }

 // Add to temp collection on UI thread
 Application.Current.Dispatcher.Invoke(() => tempCollection.Add(item));
 }
 catch (Exception rowEx)
 {
 System.Diagnostics.Debug.WriteLine($"[LoadItems] Skipping bad row: {rowEx.Message}");
 }
 }
 }
 }
 catch (Exception ex)
 {
 Application.Current.Dispatcher.Invoke(() =>
 {
 LogError("Error during data load", ex);
 });
 }
 });

 // Update collection on UI thread
 ItemsCollection.Clear();
 foreach (var item in tempCollection)
 {
 ItemsCollection.Add(item);
 }
 
 // Update UI binding
 ItemsDataGrid.ItemsSource = ItemsCollection;
 UpdateTotalValue(totalValue);
 
 System.Diagnostics.Debug.WriteLine($"[LoadItems] Loaded {ItemsCollection.Count} items successfully");
 }
 catch (Exception ex)
 {
 LogError("Failed to load items from Excel", ex);
 MessageBox.Show(
 "Failed to load inventory data.\n\n" +
 "Please restart the application and try again.\n\n" +
 $"Error details have been logged to:\n{_errorLogPath}",
 "Load Error",
 MessageBoxButton.OK,
 MessageBoxImage.Error);
 }
 finally
 {
 // ALWAYS reset loading state
 _isLoadingItems = false;
 
 // Hide loading indicator
 //if (LoadingIndicator != null)
 //{
 //    LoadingIndicator.Visibility = Visibility.Collapsed;
 //}
 
 // Re-enable buttons
 if (BtnEditItem != null) BtnEditItem.IsEnabled = true;
 if (BtnDeleteItem != null) BtnDeleteItem.IsEnabled = true;
 
 System.Diagnostics.Debug.WriteLine("[LoadItems] Load complete, state reset");
 }
 }

 /// <summary>
 /// Updates the total value display in the UI.
 /// </summary>
 private void UpdateTotalValue(decimal totalValue)
 {
 if (TxtTotalValue != null)
 {
 TxtTotalValue.Text = $"${totalValue:N2}";
 }
 }

 /// <summary>
 /// Ensures the Value column in the Excel worksheet has currency formatting applied.
 /// This should be called after any modifications to the worksheet.
 /// </summary>
 private void ApplyCurrencyFormatToValueColumn(IXLWorksheet worksheet)
 {
 // Set Value column (column G / 7) to currency format
 worksheet.Column(7).Style.NumberFormat.Format = "$#,##0.00";
 }

 /// <summary>
 /// Scans the images folder for subdirectories and populates the Category
 /// ComboBox with the names of those folders. This allows the user to pick
 /// existing categories or type a new one (the ComboBox is editable).
 /// </summary>
 private void LoadCategories()
 {
 CmbCategory.Items.Clear();
 if (Directory.Exists(_imagesPath))
 {
 var directories = Directory.GetDirectories(_imagesPath)
 .Select(Path.GetFileName);
 foreach (var dir in directories)
 {
 CmbCategory.Items.Add(dir);
 }
 }
 }
}

// Lightweight POCO for binding
public class ItemRow
{
 public string ID { get; set; } = string.Empty;
 public string Category { get; set; } = string.Empty;
 public string Name { get; set; } = string.Empty;
 public string Company { get; set; } = string.Empty;
 public string Location { get; set; } = string.Empty;
 public string Description { get; set; } = string.Empty;
 public string Value { get; set; } = string.Empty;
 public string ImagePath { get; set; } = string.Empty;
}
}
