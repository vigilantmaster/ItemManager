using Microsoft.Win32;
using System;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Net.Http;
using System.Windows.Media.Animation;

namespace ItemManager
{
 public partial class MainWindow
 {
 // Holds the path to an image selected from disk. This will be copied into
 // the app's images folder when the user submits the item. When a webcam
 // capture is used instead, this field is cleared.
 private string? _selectedImagePath;

 // Cropping state
 private Point _cropStartPoint;
 private bool _isCropping = false;
 private BitmapSource? _originalImage; // Store original before cropping
 private Rect _cropRect;

 // Edit mode tracking
 private bool _isEditMode = false;
 private string? _editingItemId = null;
 private int _editingRowNumber = -1;

 // Remember last used settings
 private string? _lastUsedCategory = null;
 private int _lastUsedCameraIndex = -1;
 private bool _wasWebcamRunning = false;

 // OCR helper
 private OcrHelper? _ocrHelper;

 /// <summary>
 /// Triggers OCR scanning on the current image to extract product name.
 /// This method can be called automatically after taking a picture or manually via the Scan button.
 /// </summary>
 private async Task TriggerOcrScanAsync()
 {
 Window? progressWindow = null;
 try
 {
 // Check if there's an image to scan
 if (ImgPreview.Source == null)
 {
 return; // Silently return if no image
 }

 // Initialize OCR helper if not already done
 if (_ocrHelper == null)
 {
 if (!OcrHelper.IsOcrAvailable())
 {
 // Don't show error on automatic scan, just skip
 return;
 }

 _ocrHelper = new OcrHelper();
 }

 // Show simple progress window on UI thread
 progressWindow = new Window
 {
 Title = "Scanning...",
 Width =360,
 Height =120,
 WindowStartupLocation = WindowStartupLocation.CenterOwner,
 Owner = this,
 ResizeMode = ResizeMode.NoResize,
 Content = new StackPanel
 {
 Margin = new Thickness(12),
 Children =
 {
 new TextBlock { Text = "Scanning image for product name...", Margin = new Thickness(0,0,0,8) },
 new ProgressBar { IsIndeterminate = true, Height =18 }
 }
 }
 };
 progressWindow.Show();

 // Perform OCR on a background thread
 var resultText = await Task.Run(() =>
 {
 try
 {
 // Determine image to scan. If a crop rectangle exists, try to use it.
 BitmapSource bitmapSource = ImgPreview.Source as BitmapSource ?? _originalImage as BitmapSource;
 if (bitmapSource == null) return string.Empty;

 BitmapSource scanSource = bitmapSource;

 // If a crop rectangle exists and original image is present, attempt to crop
 try
 {
 if (_cropRect.Width >0 && _originalImage != null)
 {
 // Attempt to crop using integer pixel coordinates. Clamp values.
 int sx = Math.Max(0, (int)_cropRect.X);
 int sy = Math.Max(0, (int)_cropRect.Y);
 int sw = Math.Max(1, (int)_cropRect.Width);
 int sh = Math.Max(1, (int)_cropRect.Height);

 // Ensure we don't exceed pixel bounds
 sx = Math.Min(sx, bitmapSource.PixelWidth -1);
 sy = Math.Min(sy, bitmapSource.PixelHeight -1);
 if (sx + sw > bitmapSource.PixelWidth) sw = bitmapSource.PixelWidth - sx;
 if (sy + sh > bitmapSource.PixelHeight) sh = bitmapSource.PixelHeight - sy;

 var cb = new CroppedBitmap(bitmapSource, new Int32Rect(sx, sy, sw, sh));
 scanSource = cb;
 }
 }
 catch
 {
 // If cropping fails, fallback to full image
 scanSource = bitmapSource;
 }

 // Use the OCR helper to extract text
 var text = _ocrHelper.ExtractTextFromImage(scanSource).GetAwaiter().GetResult();
 return text ?? string.Empty;
 }
 catch (Exception ex)
 {
 // Return an error marker
 return $"[ERROR: {ex.Message}]";
 }
 });

 // Close progress window before interacting with user
 progressWindow.Close();
 progressWindow = null;

 if (string.IsNullOrWhiteSpace(resultText))
 {
 return;
 }

 if (resultText.StartsWith("[ERROR:"))
 {
 // silently ignore automation errors
 return;
 }

 // Extract the most likely product name
 string productName = _ocrHelper.ExtractProductName(resultText);
 if (string.IsNullOrWhiteSpace(productName)) return;

 // Ask user if they want to use the detected name
 var scanResult = MessageBox.Show(
 $"Product name detected:\n\n\"{productName}\"\n\n" +
 "Would you like to use this as the item name?",
 "Product Name Found",
 MessageBoxButton.YesNo,
 MessageBoxImage.Question);

 if (scanResult == MessageBoxResult.Yes)
 {
 TxtName.Text = productName;
 TxtName.Focus();
 TxtName.SelectAll();
 }
 }
 catch (Exception ex)
 {
 LogError("OCR scan failed", ex);
 }
 finally
 {
 if (progressWindow != null)
 {
 try { progressWindow.Close(); } catch { }
 }
 }
 }

 /// <summary>
 /// Gets the next sequential ID from the Excel file.
 /// Uses 4-digit format (0001-9999) by default, but will dynamically
 /// expand to accommodate larger numbers if needed.
 /// </summary>
 private string GetNextItemId()
 {
 if (!File.Exists(_excelFilePath))
 {
 return "0001";
 }

 using (var workbook = new ClosedXML.Excel.XLWorkbook(_excelFilePath))
 {
 var worksheet = workbook.Worksheet("Inventory");
 if (worksheet.IsEmpty())
 {
 return "0001";
 }

 var lastRow = worksheet.LastRowUsed();
 if (lastRow == null || lastRow.RowNumber() <= 1) // Only header or empty
 {
 return "0001";
 }

 // Get all IDs and find the highest number
 int maxId = 0;
 int maxDigits = 4; // Default to 4 digits
 
 foreach (var row in worksheet.RowsUsed().Skip(1)) // Skip header
 {
 var idValue = row.Cell(1).Value.ToString();
 if (int.TryParse(idValue, out int numericId))
 {
 if (numericId > maxId)
 {
 maxId = numericId;
 }
 // Track the maximum number of digits we've seen
 if (idValue.Length > maxDigits)
 {
 maxDigits = idValue.Length;
 }
 }
 }

 // Calculate next ID
 int nextId = maxId + 1;
 
 // Determine how many digits we need
 int requiredDigits = Math.Max(4, nextId.ToString().Length);
 
 // Return next ID with appropriate zero padding
 return nextId.ToString($"D{requiredDigits}");
 }
 }

 /// <summary>
 /// Opens a file picker allowing the user to select an image file from disk.
 /// If a webcam stream is active it will be stopped (we don't want both
 /// sources active simultaneously). The selected image is rendered into the
 /// preview image control so the user can confirm before submitting.
 /// </summary>
 private void BtnChooseFile_Click(object sender, RoutedEventArgs e)
 {
 StopWebcam(); // Stop webcam if it's running

 // Clear the frozen image
 _frozenImage = null;
 _isImageFrozen = false;

 OpenFileDialog openFileDialog = new OpenFileDialog
 {
 // Accept common image formats
 Filter = "Image files (*.png;*.jpeg;*.jpg)|*.png;*.jpeg;*.jpg|All files (*.*)|*.*"
 };

 if (openFileDialog.ShowDialog() == true)
 {
 _selectedImagePath = openFileDialog.FileName;
 var bitmap = new BitmapImage(new Uri(_selectedImagePath));
 ImgPreview.Source = bitmap;
 _originalImage = bitmap;
 BtnCropImage.Visibility = Visibility.Visible;
 BtnResetCrop.Visibility = Visibility.Collapsed;
 }
 }

 /// <summary>
 /// Validates the form, saves the selected/captured image into the proper
 /// category folder, and appends a new row to the Inventory.xlsx file. 
 /// If in edit mode, updates the existing row instead.
 /// </summary>
 private void BtnSubmit_Click(object sender, RoutedEventArgs e)
 {
 //1. Validate Input
 if (ImgPreview.Source == null || string.IsNullOrWhiteSpace(CmbCategory.Text) || 
 string.IsNullOrWhiteSpace(TxtValue.Text) || string.IsNullOrWhiteSpace(TxtName.Text))
 {
 MessageBox.Show("Please provide an image, category, name, and value.", "Input Missing", MessageBoxButton.OK, MessageBoxImage.Warning);
 return;
 }

 if (!decimal.TryParse(TxtValue.Text, out decimal value))
 {
 MessageBox.Show("Please enter a valid number for the value.", "Invalid Value", MessageBoxButton.OK, MessageBoxImage.Warning);
 return;
 }

 //2. Prepare Data
 string category = SanitizeFileName(CmbCategory.Text.Trim());
 string categoryPath = Path.Combine(_imagesPath, category);
 Directory.CreateDirectory(categoryPath); // Create folder if it doesn't exist

 string itemId;
 string destinationPath;
 
 if (_isEditMode && !string.IsNullOrEmpty(_editingItemId))
 {
 // Edit mode: use existing ID
 itemId = _editingItemId;
 }
 else
 {
 // New item: get next sequential ID
 itemId = GetNextItemId();
 }

 string itemName = TxtName.Text.Trim();
 string company = TxtCompany.Text.Trim();
 string location = TxtLocation.Text.Trim();

 // Determine file extension based on frozen image or selected path
 string fileExtension;
 if (_frozenImage != null)
 {
 fileExtension = ".jpg";
 }
 else if (_selectedImagePath != null)
 {
 fileExtension = Path.GetExtension(_selectedImagePath);
 }
 else if (_isEditMode)
 {
 // In edit mode, keep existing image if no new one provided
 fileExtension = ".jpg"; // Default, will be determined from existing path
 }
 else
 {
 MessageBox.Show("No valid image source found.", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 return;
 }

 string newFileName = $"{itemId}{fileExtension}";
 destinationPath = Path.Combine(categoryPath, newFileName);

 //3. Save Image (only if image changed or new item)
 if (ImgPreview.Source != null && (_selectedImagePath != null || _frozenImage != null || !_isEditMode))
 {
 BitmapSource imageToSave = ImgPreview.Source as BitmapSource;
 if (imageToSave != null)
 {
 // Save as JPEG or PNG depending on extension
 BitmapEncoder encoder;
 if (fileExtension.ToLower() == ".png")
 {
 encoder = new PngBitmapEncoder();
 }
 else
 {
 encoder = new JpegBitmapEncoder();
 }
 
 encoder.Frames.Add(BitmapFrame.Create(imageToSave));
 using (FileStream fs = new FileStream(destinationPath, FileMode.Create))
 {
 encoder.Save(fs);
 }
 }
 }

 //4. Save to Excel
 // Check if Excel file is available (not open in another application)
 if (!EnsureExcelFileIsAvailable())
 {
 return; // User cancelled or file is still locked
 }

 try
 {
 using (var workbook = new ClosedXML.Excel.XLWorkbook(_excelFilePath))
 {
 var worksheet = workbook.Worksheet("Inventory");
 
 if (_isEditMode && _editingRowNumber > 0)
 {
 // Update existing row
 worksheet.Cell(_editingRowNumber, 1).Value = itemId;
 worksheet.Cell(_editingRowNumber, 2).Value = CmbCategory.Text.Trim();
 worksheet.Cell(_editingRowNumber, 3).Value = itemName;
 worksheet.Cell(_editingRowNumber, 4).Value = company;
 worksheet.Cell(_editingRowNumber, 5).Value = location;
 worksheet.Cell(_editingRowNumber, 6).Value = TxtDescription.Text.Trim();
 worksheet.Cell(_editingRowNumber, 7).Value = value;
 worksheet.Cell(_editingRowNumber, 8).Value = destinationPath;
 }
 else
 {
 // Add new row
 int lastRow = worksheet.LastRowUsed()?.RowNumber() ?? 1;
 worksheet.Cell(lastRow + 1, 1).Value = itemId;
 worksheet.Cell(lastRow + 1, 2).Value = CmbCategory.Text.Trim();
 worksheet.Cell(lastRow + 1, 3).Value = itemName;
 worksheet.Cell(lastRow + 1, 4).Value = company;
 worksheet.Cell(lastRow + 1, 5).Value = location;
 worksheet.Cell(lastRow + 1, 6).Value = TxtDescription.Text.Trim();
 worksheet.Cell(lastRow + 1, 7).Value = value;
 worksheet.Cell(lastRow + 1, 8).Value = destinationPath;
 }

 // Apply currency formatting to Value column
 ApplyCurrencyFormatToValueColumn(worksheet);

 workbook.Save();
 }
 }
 catch (Exception ex)
 {
 LogError("Failed to save item to Excel", ex);
 MessageBox.Show(
 "Saving was not possible due to an unexpected error.\n\n" +
 "Please restart the application and try again.\n\n" +
 $"Error details have been logged to:\n{_errorLogPath}",
 "Save Error",
 MessageBoxButton.OK,
 MessageBoxImage.Error);
 return; // Exit without resetting form or showing success message
 }

 // Remember settings before reset (only if not in edit mode)
 if (!_isEditMode)
 {
 _lastUsedCategory = CmbCategory.Text.Trim();
 _lastUsedCameraIndex = CboCameras.SelectedIndex;
 _wasWebcamRunning = _isWebcamRunning;
 }

 //5. Reset UI and provide feedback
 string message = _isEditMode ? "Item successfully updated!" : $"Item successfully saved with ID: {itemId}";
 MessageBox.Show(message, "Success", MessageBoxButton.OK, MessageBoxImage.Information);
 
 ResetForm();
 LoadCategories(); // Refresh category list
 
 // Refresh the view tab if it's visible
 LoadItemsToGrid();
 }

 /// <summary>
 /// Resets the input form to its default state so the user may enter another item.
 /// Stops the webcam if it was running and clears all preview and text fields.
 /// Preserves category and restarts webcam if they were in use.
 /// </summary>
 private void ResetForm()
 {
 ImgPreview.Source = null;
 
 // Preserve category if not in edit mode
 if (!_isEditMode && !string.IsNullOrEmpty(_lastUsedCategory))
 {
 CmbCategory.Text = _lastUsedCategory;
 }
 else
 {
 CmbCategory.Text = "";
 }
 
 TxtName.Text = "";
 TxtCompany.Text = "";
 TxtLocation.Text = "";
 TxtDescription.Text = "";
 TxtValue.Text = "";
 _selectedImagePath = null;
 _originalImage = null;

 // Clear frozen image fields
 _frozenImage = null;
 _isImageFrozen = false;

 // Hide crop buttons
 BtnCropImage.Visibility = Visibility.Collapsed;
 BtnResetCrop.Visibility = Visibility.Collapsed;
 CropRectangle.Visibility = Visibility.Collapsed;

 // Reset edit mode
 bool wasInEditMode = _isEditMode;
 _isEditMode = false;
 _editingItemId = null;
 _editingRowNumber = -1;
 BtnSubmit.Content = "Submit Item";
 BtnCancelEdit.Visibility = Visibility.Collapsed;

 StopWebcam();
 
 // Restore camera selection and restart webcam if it was running (only if not coming from edit mode)
 if (!wasInEditMode && _wasWebcamRunning && _lastUsedCameraIndex >= 0 && _lastUsedCameraIndex < CboCameras.Items.Count)
 {
 CboCameras.SelectedIndex = _lastUsedCameraIndex;
 // Small delay to ensure UI is ready
 Dispatcher.BeginInvoke(new Action(() =>
 {
 StartWebcam();
 }), System.Windows.Threading.DispatcherPriority.Background);
 }
 else if (!wasInEditMode && _lastUsedCameraIndex >= 0 && _lastUsedCameraIndex < CboCameras.Items.Count)
 {
 // Just restore camera selection without starting
 CboCameras.SelectedIndex = _lastUsedCameraIndex;
 }
 }

 /// <summary>
 /// Handles the Edit Item button click
 /// </summary>
 private void BtnEditItem_Click(object sender, RoutedEventArgs e)
 {
 if (ItemsDataGrid.SelectedItem is System.Data.DataRowView rowView)
 {
 try
 {
 // Extract data from selected row
 string id = rowView["ID"]?.ToString() ?? "";
 string category = rowView["Category"]?.ToString() ?? "";
 string name = rowView["Name"]?.ToString() ?? "";
 string company = rowView["Company"]?.ToString() ?? "";
 string location = rowView["Location"]?.ToString() ?? "";
 string description = rowView["Description"]?.ToString() ?? "";
 string value = rowView["Value"]?.ToString() ?? "";
 string imagePath = rowView["ImagePath"]?.ToString() ?? "";

 // Find the row number in Excel
 using (var workbook = new ClosedXML.Excel.XLWorkbook(_excelFilePath))
 {
 var worksheet = workbook.Worksheet("Inventory");
 var rows = worksheet.RowsUsed().Skip(1); // Skip header
 int rowNumber = 2; // Start from row 2 (after header)
 
 foreach (var row in rows)
 {
 if (row.Cell(1).Value.ToString() == id)
 {
 _editingRowNumber = rowNumber;
 break;
 }
 rowNumber++;
 }
 }

 // Switch to Submit tab
 var tabControl = this.FindName("ViewTab") as TabItem;
 if (tabControl?.Parent is TabControl tc)
 {
 tc.SelectedIndex = 0; // Switch to Submit tab
 }

 // Enter edit mode
 _isEditMode = true;
 _editingItemId = id;

 // Populate form fields
 CmbCategory.Text = category;
 TxtName.Text = name;
 TxtCompany.Text = company;
 TxtLocation.Text = location;
 TxtDescription.Text = description;
 TxtValue.Text = value;

 // Load image
 if (File.Exists(imagePath))
 {
 BitmapImage bitmap = new BitmapImage();
 bitmap.BeginInit();
 bitmap.CacheOption = BitmapCacheOption.OnLoad;
 bitmap.UriSource = new Uri(imagePath);
 bitmap.EndInit();
 ImgPreview.Source = bitmap;
 _originalImage = bitmap;
 _selectedImagePath = imagePath;
 }

 // Update UI for edit mode
 BtnSubmit.Content = "Update Item";
 BtnCancelEdit.Visibility = Visibility.Visible;
 BtnCropImage.Visibility = Visibility.Visible;

 MessageBox.Show("Item loaded for editing. Make your changes and click 'Update Item'.", "Edit Mode", MessageBoxButton.OK, MessageBoxImage.Information);
 }
 catch (Exception ex)
 {
 MessageBox.Show($"Error loading item for edit: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }
 }

 /// <summary>
 /// Handles the Delete Item button click
 /// </summary>
 private void BtnDeleteItem_Click(object sender, RoutedEventArgs e)
 {
 if (ItemsDataGrid.SelectedItem is System.Data.DataRowView rowView)
 {
 string name = rowView["Name"]?.ToString() ?? "this item";
 string id = rowView["ID"]?.ToString() ?? "";
 string imagePath = rowView["ImagePath"]?.ToString() ?? "";

 var result = MessageBox.Show(
 $"Are you sure you want to delete '{name}' (ID: {id})?\n\nThis will permanently delete the item and its image file.",
 "Confirm Delete",
 MessageBoxButton.YesNo,
 MessageBoxImage.Warning);

 if (result == MessageBoxResult.Yes)
 {
 try
 {
 // Delete from Excel
 using (var workbook = new ClosedXML.Excel.XLWorkbook(_excelFilePath))
 {
 var worksheet = workbook.Worksheet("Inventory");
 var rows = worksheet.RowsUsed().Skip(1); // Skip header
 int rowNumber = 2;

 foreach (var row in rows)
 {
 if (row.Cell(1).Value.ToString() == id)
 {
 row.Delete();
 break;
 }
 rowNumber++;
 }

 workbook.Save();
 }

 // Delete image file
 if (File.Exists(imagePath))
 {
 File.Delete(imagePath);
 }

 MessageBox.Show("Item deleted successfully.", "Success", MessageBoxButton.OK, MessageBoxImage.Information);
 
 // Refresh the grid
 LoadItemsToGrid();
 
 // Hide preview panel
 PreviewPanel.Visibility = Visibility.Collapsed;
 }
 catch (Exception ex)
 {
 MessageBox.Show($"Error deleting item: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }
 }
 }

 /// <summary>
 /// Handles the Cancel Edit button click
 /// </summary>
 private void BtnCancelEdit_Click(object sender, RoutedEventArgs e)
 {
 var result = MessageBox.Show(
 "Are you sure you want to cancel editing? Any unsaved changes will be lost.",
 "Cancel Edit",
 MessageBoxButton.YesNo,
 MessageBoxImage.Question);

 if (result == MessageBoxResult.Yes)
 {
 ResetForm();
 }
 }

 /// <summary>
 /// Filters the ItemsDataGrid using a DataView.RowFilter expression based on
 /// the search text. Matches against ID, Category, Name, Company, Location, and Description columns.
 /// </summary>
 private void TxtSearch_TextChanged(object sender, TextChangedEventArgs e)
 {
 if (ItemsDataGrid.ItemsSource is System.Data.DataView dataView)
 {
 string filter = TxtSearch.Text;
 if (string.IsNullOrWhiteSpace(filter))
 {
 dataView.RowFilter = string.Empty;
 }
 else
 {
 // Creates a filter query
 dataView.RowFilter = $"ID LIKE '%{filter}%' OR Category LIKE '%{filter}%' OR Name LIKE '%{filter}%' OR Company LIKE '%{filter}%' OR Location LIKE '%{filter}%' OR Description LIKE '%{filter}%'";

 }
 }
 }

 /// <summary>
 /// When the View tab receives focus, reload the
 /// the most recent inventory rows are displayed (for example after submitting
 /// a new item).
 /// </summary>
 private void ViewTab_GotFocus(object sender, RoutedEventArgs e)
 {
 LoadItemsToGrid();
 }

 /// <summary>
 /// Handles selection change in the DataGrid to show large preview of selected item
 /// </summary>
 private void ItemsDataGrid_SelectionChanged(object sender, SelectionChangedEventArgs e)
 {
 if (ItemsDataGrid.SelectedItem is System.Data.DataRowView rowView)
 {
 try
 {
 string imagePath = rowView["ImagePath"]?.ToString() ?? "";
 
 if (File.Exists(imagePath))
 {
 // Load and display the image
 BitmapImage bitmap = new BitmapImage();
 bitmap.BeginInit();
 bitmap.CacheOption = BitmapCacheOption.OnLoad;
 bitmap.UriSource = new Uri(imagePath);
 bitmap.EndInit();
 PreviewImage.Source = bitmap;

 // Build details text
 string id = rowView["ID"]?.ToString() ?? "";
 string category = rowView["Category"]?.ToString() ?? "";
 string name = rowView["Name"]?.ToString() ?? "";
 string company = rowView["Company"]?.ToString() ?? "";
 string location = rowView["Location"]?.ToString() ?? "";
 string description = rowView["Description"]?.ToString() ?? "";
 string value = rowView["Value"]?.ToString() ?? "";

 PreviewDetails.Text = $"ID: {id}\n" +
 $"Category: {category}\n" +
 $"Name: {name}\n" +
 $"Company: {company}\n" +
 $"Location: {location}\n" +
 $"Description: {description}\n" +
 $"Value: ${value}\n" +
 $"Path: {imagePath}";

 PreviewPanel.Visibility = Visibility.Visible;
 }
 else
 {
 PreviewImage.Source = null;
 PreviewDetails.Text = "Image file not found.";
 PreviewPanel.Visibility = Visibility.Visible;
 }
 }
 catch (Exception ex)
 {
 PreviewImage.Source = null;
 PreviewDetails.Text = $"Error loading image: {ex.Message}";
 PreviewPanel.Visibility = Visibility.Visible;
 }
 }
 else
 {
 PreviewPanel.Visibility = Visibility.Collapsed;
 }
 }

 /// <summary>
 /// Window closing handler used to make sure webcam resources are released.
 /// </summary>
 private void MainWindow_Closing(object? sender, System.ComponentModel.CancelEventArgs e)
 {
 StopWebcam();
 }

 /// <summary>
 /// Removes invalid filesystem characters from a potential category name so
 /// it can safely be used as a directory name on disk. Uses Path.GetInvalidFileNameChars().
 /// </summary>
 private string SanitizeFileName(string name)
 {
 return Path.GetInvalidFileNameChars().Aggregate(name, (current, c) => current.Replace(c.ToString(), string.Empty));
 }

 // ===== IMAGE CROPPING FUNCTIONALITY =====

 /// <summary>
 /// Mouse down handler to start drawing crop rectangle
 /// </summary>
 private void ImgPreview_MouseLeftButtonDown(object sender, MouseButtonEventArgs e)
 {
 if (ImgPreview.Source == null || BtnCropImage.Visibility != Visibility.Visible) return;

 _isCropping = true;
 _cropStartPoint = e.GetPosition(ImageCanvas);
 Canvas.SetLeft(CropRectangle, _cropStartPoint.X);
 Canvas.SetTop(CropRectangle, _cropStartPoint.Y);
 CropRectangle.Width =0;
 CropRectangle.Height =0;
 
 ImgPreview.CaptureMouse();

 var status = this.FindName("StatusHint") as System.Windows.Controls.TextBlock;
 if (status != null) status.Text = LocalizedStrings.CropHintStart;

 // Use EnterCropMode instead of ActivateCropMode
 EnterCropMode();
 }

 /// <summary>
 /// Mouse move handler to draw crop rectangle
 /// </summary>
 private void ImgPreview_MouseMove(object sender, MouseEventArgs e)
 {
 if (!_isCropping) return;

 Point currentPoint = e.GetPosition(ImageCanvas);
 
 double x = Math.Min(_cropStartPoint.X, currentPoint.X);
 double y = Math.Min(_cropStartPoint.Y, currentPoint.Y);
 double width = Math.Abs(currentPoint.X - _cropStartPoint.X);
 double height = Math.Abs(currentPoint.Y - _cropStartPoint.Y);

 Canvas.SetLeft(CropRectangle, x);
 Canvas.SetTop(CropRectangle, y);
 CropRectangle.Width = width;
 CropRectangle.Height = height;

 // Update dragging hint
 var status = this.FindName("StatusHint") as System.Windows.Controls.TextBlock;
 if (status != null) status.Text = LocalizedStrings.CropHintDragging;
 }

 /// <summary>
 /// Mouse up handler to finish drawing crop rectangle
 /// </summary>
 private void ImgPreview_MouseLeftButtonUp(object sender, MouseButtonEventArgs e)
 {
 if (!_isCropping) return;

 _isCropping = false;
 ImgPreview.ReleaseMouseCapture();

 _cropRect = new Rect(
 Canvas.GetLeft(CropRectangle),
 Canvas.GetTop(CropRectangle),
 CropRectangle.Width,
 CropRectangle.Height);

 var status = this.FindName("StatusHint") as System.Windows.Controls.TextBlock;
 if (status != null) status.Text = LocalizedStrings.CropHintReady;
 }

 /// <summary>
 /// Crops the image based on the drawn rectangle
 /// </summary>
 private void BtnCropImage_Click(object sender, RoutedEventArgs e)
 {
 if (ImgPreview.Source == null || _cropRect.Width ==0 || _cropRect.Height ==0)
 {
 MessageBox.Show("Please draw a crop area first by clicking and dragging on the image.", "No Crop Area", MessageBoxButton.OK, MessageBoxImage.Information);
 return;
 }

 BitmapSource source = ImgPreview.Source as BitmapSource;
 if (source == null) return;

 // Calculate scaling factor between displayed image and actual image
 double scaleX = source.PixelWidth / ImgPreview.ActualWidth;
 double scaleY = source.PixelHeight / ImgPreview.ActualHeight;

 // Convert canvas coordinates to image coordinates
 Int32Rect cropArea = new Int32Rect(
 (int)(_cropRect.X * scaleX),
 (int)(_cropRect.Y * scaleY),
 (int)(_cropRect.Width * scaleX),
 (int)(_cropRect.Height * scaleY));

 // Validate crop area
 cropArea.X = Math.Max(0, Math.Min(cropArea.X, source.PixelWidth - 1));
 cropArea.Y = Math.Max(0, Math.Min(cropArea.Y, source.PixelHeight - 1));
 cropArea.Width = Math.Min(cropArea.Width, source.PixelWidth - cropArea.X);
 cropArea.Height = Math.Min(cropArea.Height, source.PixelHeight - cropArea.Y);

 if (cropArea.Width <= 0 || cropArea.Height <= 0)
 {
 MessageBox.Show("Invalid crop area.", "Crop Error", MessageBoxButton.OK, MessageBoxImage.Error);
 return;
 }

 // Perform the crop
 CroppedBitmap croppedBitmap = new CroppedBitmap(source, cropArea);
 
 // Update the preview
 ImgPreview.Source = croppedBitmap;
 
 // If this is from a file, update the frozen image
 if (_selectedImagePath != null)
 {
 _frozenImage = croppedBitmap;
 }

 // Hide crop rectangle and show reset button
 CropRectangle.Visibility = Visibility.Collapsed;
 BtnResetCrop.Visibility = Visibility.Visible;
 BtnCropImage.Visibility = Visibility.Collapsed;

 // clear status
 var status = this.FindName("StatusHint") as System.Windows.Controls.TextBlock;
 if (status != null) status.Text = string.Empty;
 // Use ExitCropMode instead of DeactivateCropMode
 ExitCropMode();
 }

 /// <summary>
 /// Resets the image to original (un-cropped) state
 /// </summary>
 private void BtnResetCrop_Click(object sender, RoutedEventArgs e)
 {
 if (_originalImage != null)
 {
 ImgPreview.Source = _originalImage;
 _frozenImage = _originalImage;
 }

 CropRectangle.Visibility = Visibility.Collapsed;
 BtnCropImage.Visibility = Visibility.Visible;
 BtnResetCrop.Visibility = Visibility.Collapsed;
 _cropRect = Rect.Empty;

 var status = this.FindName("StatusHint") as System.Windows.Controls.TextBlock;
 if (status != null) status.Text = string.Empty;
 // Use ExitCropMode instead of DeactivateCropMode
 ExitCropMode();
 }
 
 /// <summary>
 /// Handles the Scan Name button click event.
 /// Performs OCR on the current image to extract potential product name.
 /// Provides option to download tessdata automatically if missing.
 /// </summary>
 private async void BtnScanName_Click(object sender, RoutedEventArgs e)
 {
 try
 {
 // Check if there's an image to scan
 if (ImgPreview.Source == null)
 {
 MessageBox.Show(
 "Please capture or select an image first before scanning for a name.",
 "No Image",
 MessageBoxButton.OK,
 MessageBoxImage.Information);
 return;
 }

 // Ensure tessdata present
 if (!OcrHelper.IsOcrAvailable())
 {
 var dlg = MessageBox.Show(
 "OCR (text recognition) requires the Tesseract 'eng.traineddata' file.\n\n" +
 $"It should be placed in: {OcrHelper.GetTessDataPath()}\n\n" +
 "Would you like the app to download it for you now?",
 "Tesseract Data Required",
 MessageBoxButton.YesNo,
 MessageBoxImage.Question);

 if (dlg == MessageBoxResult.Yes)
 {
 try
 {
 Directory.CreateDirectory(OcrHelper.GetTessDataPath());
 string url = "https://github.com/tesseract-ocr/tessdata/raw/main/eng.traineddata";
 string dest = Path.Combine(OcrHelper.GetTessDataPath(), "eng.traineddata");

 // Show download progress window
 var downloadWindow = new Window
 {
 Title = "Downloading language data...",
 Width =420,
 Height =140,
 WindowStartupLocation = WindowStartupLocation.CenterOwner,
 Owner = this,
 ResizeMode = ResizeMode.NoResize,
 Content = new StackPanel
 {
 Margin = new Thickness(12),
 Children =
 {
 new TextBlock { Text = "Downloading eng.traineddata...", Margin = new Thickness(0,0,0,8) },
 new ProgressBar { IsIndeterminate = true, Height =18 }
 }
 }
 };
 downloadWindow.Show();

 using (var http = new HttpClient())
 {
 using (var resp = await http.GetAsync(url))
 {
 resp.EnsureSuccessStatusCode();
 using (var fs = new FileStream(dest, FileMode.Create, FileAccess.Write, FileShare.None))
 {
 await resp.Content.CopyToAsync(fs);
 }
 }
 }
 downloadWindow.Close();
 MessageBox.Show("Download complete. You can scan now.", "Download Complete", MessageBoxButton.OK, MessageBoxImage.Information);
 }
 catch (Exception ex)
 {
 MessageBox.Show($"Download failed: {ex.Message}", "Download Failed", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }
 else
 {
 // user chose not to download
 return;
 }
 }

 // Perform the scan (this will show a progress window)
 await TriggerOcrScanAsync();
 }
 catch (Exception ex)
 {
 LogError("OCR scan failed", ex);
 MessageBox.Show($"An error occurred while scanning the image:\n\n{ex.Message}", "Scan Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }

 private void BtnEnterCropMode_Click(object sender, RoutedEventArgs e)
 {
 if (_isCropModeActive)
 {
 ExitCropMode();
 }
 else
 {
 EnterCropMode();
 }
 }
}

}
