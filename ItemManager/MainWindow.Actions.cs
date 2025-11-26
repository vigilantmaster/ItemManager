using System;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Net.Http;

namespace ItemManager
{
 public partial class MainWindow
 {
 // Lightweight fields referenced across partials
 private string? _selectedImagePath;
 private Point _cropStartPoint;
 private bool _isCropping = false;
 private BitmapSource? _originalImage;
 private Rect _cropRect;

 private bool _isEditMode = false;
 private string? _editingItemId = null;
 private int _editingRowNumber = -1;

 private string? _lastUsedCategory = null;
 private int _lastUsedCameraIndex = -1;
 private bool _wasWebcamRunning = false;

 private OcrHelper? _ocrHelper;

 private async Task TriggerOcrScanAsync()
 {
 Window? progressWindow = null;
 try
 {
 if (ImgPreview.Source == null) return;
 if (_ocrHelper == null)
 {
 if (!OcrHelper.IsOcrAvailable()) return;
 _ocrHelper = new OcrHelper();
 }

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

 // ? FIX: Prepare bitmap on UI thread BEFORE Task.Run
 BitmapSource bitmapSource = ImgPreview.Source as BitmapSource ?? _originalImage as BitmapSource;
 if (bitmapSource == null)
 {
     progressWindow?.Close();
     return;
 }

 // Freeze to make thread-safe
 if (!bitmapSource.IsFrozen && bitmapSource.CanFreeze)
 {
     bitmapSource.Freeze();
 }

 BitmapSource scanSource = bitmapSource;

 // Handle cropping on UI thread if needed
 try
 {
     if (_cropRect.Width > 0 && _originalImage != null)
     {
         int sx = Math.Max(0, (int)_cropRect.X);
         int sy = Math.Max(0, (int)_cropRect.Y);
         int sw = Math.Max(1, (int)_cropRect.Width);
         int sh = Math.Max(1, (int)_cropRect.Height);

         sx = Math.Min(sx, bitmapSource.PixelWidth - 1);
         sy = Math.Min(sy, bitmapSource.PixelHeight - 1);
         if (sx + sw > bitmapSource.PixelWidth) sw = bitmapSource.PixelWidth - sx;
         if (sy + sh > bitmapSource.PixelHeight) sh = bitmapSource.PixelHeight - sy;

         var cb = new CroppedBitmap(bitmapSource, new Int32Rect(sx, sy, sw, sh));
         
         // Freeze cropped bitmap too
         if (cb.CanFreeze)
         {
             cb.Freeze();
         }
         
         scanSource = cb;
     }
 }
 catch (Exception cropEx)
 {
     System.Diagnostics.Debug.WriteLine($"Crop failed, using full image: {cropEx.Message}");
     scanSource = bitmapSource;
 }

 // Now run OCR in background with frozen, thread-safe bitmap
 var resultText = await Task.Run(async () =>
 {
     try
     {
         // scanSource is already frozen and thread-safe
         var text = await _ocrHelper!.ExtractTextFromImage(scanSource);
         return text ?? string.Empty;
     }
     catch (Exception ex)
     {
         return $"[ERROR: {ex.Message}]";
     }
 });

 progressWindow.Close();
 progressWindow = null;

 if (string.IsNullOrWhiteSpace(resultText)) return;
 if (resultText.StartsWith("[ERROR:")) return;

 string productName = _ocrHelper!.ExtractProductName(resultText);
 if (string.IsNullOrWhiteSpace(productName)) return;

 var scanResult = MessageBox.Show($"Product name detected:\n\n\"{productName}\"\n\nWould you like to use this as the item name?", "Product Name Found", MessageBoxButton.YesNo, MessageBoxImage.Question);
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
 try { progressWindow?.Close(); } catch { }
 }
 }

 private string GetNextItemId()
 {
 if (!File.Exists(_excelFilePath)) return "0001";
 using (var workbook = new ClosedXML.Excel.XLWorkbook(_excelFilePath))
 {
 var worksheet = workbook.Worksheet("Inventory");
 if (worksheet.IsEmpty()) return "0001";

 int maxId =0;
 foreach (var row in worksheet.RowsUsed().Skip(1))
 {
 var idValue = row.Cell(1).GetString();
 if (int.TryParse(idValue, out int numericId) && numericId > maxId) maxId = numericId;
 }

 int nextId = maxId +1;
 int digits = Math.Max(4, nextId.ToString().Length);
 return nextId.ToString($"D{digits}");
 }
 }

 private void BtnChooseFile_Click(object sender, RoutedEventArgs e)
 {
 StopWebcam();
 _frozenImage = null;
 _isImageFrozen = false;

 var dlg = new Microsoft.Win32.OpenFileDialog { Filter = "Image files (*.png;*.jpeg;*.jpg)|*.png;*.jpeg;*.jpg|All files (*.*)|*.*" };
 if (dlg.ShowDialog() == true)
 {
 _selectedImagePath = dlg.FileName;
 var bitmap = new BitmapImage(new Uri(_selectedImagePath));
 ImgPreview.Source = bitmap;
 _originalImage = bitmap;
 
 // Size Canvas and Image to fit the Border while maintaining aspect ratio
 Dispatcher.BeginInvoke(new Action(() =>
 {
      if (bitmap.PixelWidth > 0 && bitmap.PixelHeight > 0)
      {
          double maxWidth = 800;
          double maxHeight = 550;
          double scale = Math.Min(maxWidth / bitmap.PixelWidth, maxHeight / bitmap.PixelHeight);
          
          double displayWidth = bitmap.PixelWidth * scale;
          double displayHeight = bitmap.PixelHeight * scale;
          
          ImageCanvas.Width = displayWidth;
          ImageCanvas.Height = displayHeight;
          ImgPreview.Width = displayWidth;
          ImgPreview.Height = displayHeight;
          
          System.Diagnostics.Debug.WriteLine($"[Image] Loaded: {bitmap.PixelWidth}x{bitmap.PixelHeight}, Display: {displayWidth:F0}x{displayHeight:F0}");
      }
  }), System.Windows.Threading.DispatcherPriority.Loaded);
  
  BtnCropImage.Visibility = Visibility.Visible;
  BtnCropImage.IsEnabled = false;  // Disabled until selection is made
  BtnResetCrop.Visibility = Visibility.Collapsed;
  
  if (BtnClearSelection != null)
  {
      BtnClearSelection.Visibility = Visibility.Collapsed;
  }
  
  // Enter crop mode automatically so user can start drawing
  EnterCropMode();
  
  System.Diagnostics.Debug.WriteLine("[Image] Loaded, Crop mode active, ready to draw");
 }
 }

 private void BtnSubmit_Click(object sender, RoutedEventArgs e)
 {
 if (ImgPreview.Source == null || string.IsNullOrWhiteSpace(CmbCategory.Text) || string.IsNullOrWhiteSpace(TxtValue.Text) || string.IsNullOrWhiteSpace(TxtName.Text))
 {
 MessageBox.Show("Please provide an image, category, name, and value.", "Input Missing", MessageBoxButton.OK, MessageBoxImage.Warning);
 return;
 }

 if (!decimal.TryParse(TxtValue.Text, out decimal value))
 {
 MessageBox.Show("Please enter a valid number for the value.", "Invalid Value", MessageBoxButton.OK, MessageBoxImage.Warning);
 return;
 }

 string category = SanitizeFileName(CmbCategory.Text.Trim());
 string categoryPath = Path.Combine(_imagesPath, category);
 Directory.CreateDirectory(categoryPath);

 string itemId = _isEditMode && !string.IsNullOrEmpty(_editingItemId) ? _editingItemId! : GetNextItemId();
 string fileExtension = _frozenImage != null ? ".jpg" : (!string.IsNullOrEmpty(_selectedImagePath) ? Path.GetExtension(_selectedImagePath!) : ".jpg");
 string newFileName = $"{itemId}{fileExtension}";
 string destinationPath = Path.Combine(categoryPath, newFileName);

 if (ImgPreview.Source != null && (_selectedImagePath != null || _frozenImage != null || !_isEditMode))
 {
 BitmapSource imageToSave = ImgPreview.Source as BitmapSource ?? _frozenImage!;
 if (imageToSave != null)
 {
 BitmapEncoder encoder = fileExtension.ToLower() == ".png" ? (BitmapEncoder)new PngBitmapEncoder() : new JpegBitmapEncoder();
 encoder.Frames.Add(BitmapFrame.Create(imageToSave));
 using (FileStream fs = new FileStream(destinationPath, FileMode.Create)) encoder.Save(fs);
 }
 }

 if (!EnsureExcelFileIsAvailable()) return;

 try
 {
 using (var workbook = new ClosedXML.Excel.XLWorkbook(_excelFilePath))
 {
 var worksheet = workbook.Worksheet("Inventory");
 if (_isEditMode && _editingRowNumber >0)
 {
 worksheet.Cell(_editingRowNumber,1).Value = itemId;
 worksheet.Cell(_editingRowNumber,2).Value = CmbCategory.Text.Trim();
 worksheet.Cell(_editingRowNumber,3).Value = TxtName.Text.Trim();
 worksheet.Cell(_editingRowNumber,4).Value = TxtCompany.Text.Trim();
 worksheet.Cell(_editingRowNumber,5).Value = TxtLocation.Text.Trim();
 worksheet.Cell(_editingRowNumber,6).Value = TxtDescription.Text.Trim();
 worksheet.Cell(_editingRowNumber,7).Value = value;
 worksheet.Cell(_editingRowNumber,8).Value = destinationPath;
 }
 else
 {
 int lastRow = worksheet.LastRowUsed()?.RowNumber() ??1;
 worksheet.Cell(lastRow +1,1).Value = itemId;
 worksheet.Cell(lastRow +1,2).Value = CmbCategory.Text.Trim();
 worksheet.Cell(lastRow +1,3).Value = TxtName.Text.Trim();
 worksheet.Cell(lastRow +1,4).Value = TxtCompany.Text.Trim();
 worksheet.Cell(lastRow +1,5).Value = TxtLocation.Text.Trim();
 worksheet.Cell(lastRow +1,6).Value = TxtDescription.Text.Trim();
 worksheet.Cell(lastRow +1,7).Value = value;
 worksheet.Cell(lastRow +1,8).Value = destinationPath;
 }

 ApplyCurrencyFormatToValueColumn(worksheet);
 workbook.Save();
 }
 }
 catch (Exception ex)
 {
 LogError("Failed to save item to Excel", ex);
 MessageBox.Show("Saving was not possible due to an unexpected error.\n\nPlease restart the application and try again.\n\nError details have been logged.", "Save Error", MessageBoxButton.OK, MessageBoxImage.Error);
 return;
 }

 if (!_isEditMode)
 {
 _lastUsedCategory = CmbCategory.Text.Trim();
 _lastUsedCameraIndex = CboCameras.SelectedIndex;
 _wasWebcamRunning = _isWebcamRunning;
 }

 string message = _isEditMode ? "Item successfully updated!" : $"Item successfully saved with ID: {itemId}";
 MessageBox.Show(message, "Success", MessageBoxButton.OK, MessageBoxImage.Information);

 ResetForm();
 LoadCategories();
 LoadItemsToGrid();
 }

 // Reset form, restore camera if needed
 private void ResetForm()
 {
 ImgPreview.Source = null;
 CmbCategory.Text = !_isEditMode && !string.IsNullOrEmpty(_lastUsedCategory) ? _lastUsedCategory : string.Empty;
 TxtName.Text = TxtCompany.Text = TxtLocation.Text = TxtDescription.Text = TxtValue.Text = string.Empty;
 _selectedImagePath = null;
 _originalImage = null;
 _frozenImage = null;
 _isImageFrozen = false;
 BtnCropImage.Visibility = Visibility.Collapsed;
 BtnResetCrop.Visibility = Visibility.Collapsed;
 CropRectangle.Visibility = Visibility.Collapsed;

 bool wasInEditMode = _isEditMode;
 _isEditMode = false;
 _editingItemId = null;
 _editingRowNumber = -1;
 BtnSubmit.Content = "Submit Item";
 BtnCancelEdit.Visibility = Visibility.Collapsed;

 StopWebcam();
 if (!wasInEditMode && _wasWebcamRunning && _lastUsedCameraIndex >=0 && _lastUsedCameraIndex < CboCameras.Items.Count)
 {
 CboCameras.SelectedIndex = _lastUsedCameraIndex;
 Dispatcher.BeginInvoke(new Action(() => StartWebcam()), System.Windows.Threading.DispatcherPriority.Background);
 }
 else if (!wasInEditMode && _lastUsedCameraIndex >=0 && _lastUsedCameraIndex < CboCameras.Items.Count)
 {
 CboCameras.SelectedIndex = _lastUsedCameraIndex;
 }
 }

 // Edit / Delete / Preview handlers
 private void BtnEditItem_Click(object sender, RoutedEventArgs e)
 {
 try
 {
 // Prevent editing during load
 if (_isLoadingItems)
 {
 MessageBox.Show("Please wait for items to finish loading before editing.", "Loading", MessageBoxButton.OK, MessageBoxImage.Information);
 return;
 }
 
 if (ItemsDataGrid == null)
 {
 LogError("Button edit: DataGrid is null", new NullReferenceException("ItemsDataGrid is null"));
 return;
 }
 
 if (ItemsDataGrid.SelectedItem is ItemRow item)
 {
 EditSelectedItem(item);
 }
 else
 {
 MessageBox.Show("Please select an item to edit.", "No Selection", MessageBoxButton.OK, MessageBoxImage.Information);
 }
 }
 catch (Exception ex)
 {
 LogError("Button edit click failed", ex);
 MessageBox.Show($"Error accessing edit function: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }

 // Context menu handler for Edit
 private void ContextMenu_EditItem_Click(object sender, RoutedEventArgs e)
 {
 try
 {
 if (ItemsDataGrid == null)
 {
 LogError("Context menu edit: DataGrid is null", new NullReferenceException("ItemsDataGrid is null"));
 return;
 }
 
 if (ItemsDataGrid.SelectedItem is ItemRow item)
 {
 System.Diagnostics.Debug.WriteLine($"[ContextMenu Edit] Editing item: {item.ID}");
 EditSelectedItem(item);
 }
 else
 {
 MessageBox.Show("Please select an item to edit.", "No Selection", MessageBoxButton.OK, MessageBoxImage.Information);
 }
 }
 catch (Exception ex)
 {
 LogError("Context menu edit click failed", ex);
 MessageBox.Show($"Error accessing edit function: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }

 // Context menu handler for Delete
 private void ContextMenu_DeleteItem_Click(object sender, RoutedEventArgs e)
 {
 try
 {
 if (ItemsDataGrid == null)
 {
 LogError("Context menu delete: DataGrid is null", new NullReferenceException("ItemsDataGrid is null"));
 return;
 }
 
 if (ItemsDataGrid.SelectedItem is ItemRow item)
 {
 System.Diagnostics.Debug.WriteLine($"[ContextMenu Delete] Deleting item: {item.ID}");
 DeleteSelectedItem(item);
 }
 else
 {
 MessageBox.Show("Please select an item to delete.", "No Selection", MessageBoxButton.OK, MessageBoxImage.Information);
 }
 }
 catch (Exception ex)
 {
 LogError("Context menu delete click failed", ex);
 MessageBox.Show($"Error accessing delete function: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }

 // Context menu handler for Refresh
 private void ContextMenu_RefreshList_Click(object sender, RoutedEventArgs e)
 {
 try
 {
 LoadItemsToGrid();
 MessageBox.Show("Item list refreshed successfully.", "Refreshed", MessageBoxButton.OK, MessageBoxImage.Information);
 }
 catch (Exception ex)
 {
 LogError("Context menu refresh failed", ex);
 MessageBox.Show($"Error refreshing list: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }

 // Double-click handler to edit item
 private void ItemsDataGrid_MouseDoubleClick(object sender, MouseButtonEventArgs e)
 {
 try
 {
 // Check if we actually clicked on a row (not header or empty space)
 var row = ItemHelpers.FindAncestor<DataGridRow>((DependencyObject)e.OriginalSource);
 if (row == null)
 {
 System.Diagnostics.Debug.WriteLine("[DoubleClick] Not clicked on a row, ignoring");
 return;
 }
 
 if (ItemsDataGrid == null)
 {
 LogError("Double-click edit: DataGrid is null", new NullReferenceException("ItemsDataGrid is null"));
 return;
 }
 
 if (ItemsDataGrid.SelectedItem is ItemRow item)
 {
 System.Diagnostics.Debug.WriteLine($"[DoubleClick] Editing item: {item.ID}");
 EditSelectedItem(item);
 }
 else
 {
 System.Diagnostics.Debug.WriteLine("[DoubleClick] No item selected");
 }
 }
 catch (Exception ex)
 {
 LogError("Double-click edit failed", ex);
 MessageBox.Show($"Error accessing edit function: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }

 // Helper class for finding visual tree ancestors
 internal static class ItemHelpers
{
 public static T? FindAncestor<T>(DependencyObject current) where T : DependencyObject
 {
 do
 {
 if (current is T ancestor)
 {
 return ancestor;
 }
 current = VisualTreeHelper.GetParent(current);
 }
 while (current != null);
 return null;
 }
}

// Extracted edit logic to reuse
 private void EditSelectedItem(ItemRow item)
 {
 try
 {
 if (item == null)
 {
 MessageBox.Show("Item is null. Cannot edit.", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 return;
 }
 
 string id = item.ID ?? string.Empty;
 string imagePath = item.ImagePath ?? string.Empty;
 
 if (string.IsNullOrEmpty(id))
 {
 MessageBox.Show("Item ID is missing. Cannot edit this item.", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 return;
 }
 
 // Find the row number in Excel
 _editingRowNumber = -1;
 using (var workbook = new ClosedXML.Excel.XLWorkbook(_excelFilePath))
 {
 var worksheet = workbook.Worksheet("Inventory");
 var rows = worksheet.RowsUsed().Skip(1);
 int rowNumber = 2;
 foreach (var row in rows)
 {
 if (row.Cell(1).GetString() == id)
 {
 _editingRowNumber = rowNumber;
 break;
 }
 rowNumber++;
 }
 }
 
 if (_editingRowNumber == -1)
 {
 MessageBox.Show($"Could not find item with ID {id} in Excel file.", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 return;
 }

 // Switch to Submit New Item tab
 var tabControl = this.FindName("ViewTab") as TabItem;
 if (tabControl?.Parent is TabControl tc)
 {
 tc.SelectedIndex = 0;
 }

 // Set edit mode
 _isEditMode = true;
 _editingItemId = id;

 // Load item data into form controls
 CmbCategory.Text = item.Category ?? string.Empty;
 TxtName.Text = item.Name ?? string.Empty;
 TxtCompany.Text = item.Company ?? string.Empty;
 TxtLocation.Text = item.Location ?? string.Empty;
 TxtDescription.Text = item.Description ?? string.Empty;
 TxtValue.Text = item.Value ?? string.Empty;

 // Load image if it exists
 if (!string.IsNullOrEmpty(imagePath) && File.Exists(imagePath))
 {
 try
 {
 BitmapImage bitmap = new BitmapImage();
 bitmap.BeginInit();
 bitmap.CacheOption = BitmapCacheOption.OnLoad;
 bitmap.UriSource = new Uri(imagePath, UriKind.Absolute);
 bitmap.EndInit();
 ImgPreview.Source = bitmap;
 _originalImage = bitmap;
 _selectedImagePath = imagePath;
 
 // Size Canvas and Image to fit properly (like in BtnChooseFile_Click)
 Dispatcher.BeginInvoke(new Action(() =>
 {
     if (bitmap.PixelWidth > 0 && bitmap.PixelHeight > 0)
     {
         double maxWidth = 800;
         double maxHeight = 550;
         double scale = Math.Min(maxWidth / bitmap.PixelWidth, maxHeight / bitmap.PixelHeight);
         
         double displayWidth = bitmap.PixelWidth * scale;
         double displayHeight = bitmap.PixelHeight * scale;
         
         ImageCanvas.Width = displayWidth;
         ImageCanvas.Height = displayHeight;
         ImgPreview.Width = displayWidth;
         ImgPreview.Height = displayHeight;
         
         System.Diagnostics.Debug.WriteLine($"[Edit] Image loaded: {bitmap.PixelWidth}x{bitmap.PixelHeight}, Display: {displayWidth:F0}x{displayHeight:F0}");
     }
 }), System.Windows.Threading.DispatcherPriority.Loaded);
 }
 catch (Exception imgEx)
 {
 LogError($"Failed to load image for editing: {imagePath}", imgEx);
 // Continue without image - not critical
 }
 }

 // Update UI for edit mode
 BtnSubmit.Content = "Update Item";
 BtnCancelEdit.Visibility = Visibility.Visible;
 BtnCropImage.Visibility = Visibility.Visible;
 BtnCropImage.IsEnabled = false;  // Disabled until selection is made
 BtnResetCrop.Visibility = Visibility.Collapsed;
 
 if (BtnClearSelection != null)
 {
     BtnClearSelection.Visibility = Visibility.Collapsed;
 }
 
 // Note: Don't auto-enter crop mode - image might already be cropped
 // User can enable crop mode manually if they want to crop

 MessageBox.Show("Item loaded for editing. Make your changes and click 'Update Item'.", "Edit Mode", MessageBoxButton.OK, MessageBoxImage.Information);
 }
 catch (Exception ex)
 {
 LogError("Failed to load item for editing", ex);
 MessageBox.Show($"Error loading item for edit: {ex.Message}\n\nDetails have been logged.", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }

 // Delete button click handler
 private void BtnDeleteItem_Click(object sender, RoutedEventArgs e)
 {
 try
 {
 // Prevent deletion during load
 if (_isLoadingItems)
 {
 MessageBox.Show("Please wait for items to finish loading before deleting.", "Loading", MessageBoxButton.OK, MessageBoxImage.Information);
 return;
 }
 
 if (ItemsDataGrid == null)
 {
 LogError("Button delete: DataGrid is null", new NullReferenceException("ItemsDataGrid is null"));
 return;
 }
 
 if (ItemsDataGrid.SelectedItem is ItemRow item)
 {
 DeleteSelectedItem(item);
 }
 else
 {
 MessageBox.Show("Please select an item to delete.", "No Selection", MessageBoxButton.OK, MessageBoxImage.Information);
 }
 }
 catch (Exception ex)
 {
 LogError("Button delete click failed", ex);
 MessageBox.Show($"Error accessing delete function: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }

 // Extracted delete logic to reuse
 private void DeleteSelectedItem(ItemRow item)
 {
 string name = string.IsNullOrEmpty(item.Name) ? "this item" : item.Name;
 string id = item.ID ?? string.Empty;
 string imagePath = item.ImagePath ?? string.Empty;

 var result = MessageBox.Show($"Are you sure you want to delete '{name}' (ID: {id})?\n\nThis will permanently delete the item and its image file.", "Confirm Delete", MessageBoxButton.YesNo, MessageBoxImage.Warning);
 if (result == MessageBoxResult.Yes)
 {
 try
 {
 using (var workbook = new ClosedXML.Excel.XLWorkbook(_excelFilePath))
 {
 var worksheet = workbook.Worksheet("Inventory");
 var rows = worksheet.RowsUsed().Skip(1);
 foreach (var row in rows)
 {
 if (row.Cell(1).GetString() == id) { row.Delete(); break; }
 }
 workbook.Save();
 }

 if (!string.IsNullOrEmpty(imagePath) && File.Exists(imagePath)) { try { File.Delete(imagePath); } catch { } }
 LoadItemsToGrid();
 MessageBox.Show("Item deleted successfully.", "Deleted", MessageBoxButton.OK, MessageBoxImage.Information);
 }
 catch (Exception ex)
 {
 MessageBox.Show($"Error deleting item: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }
 }

 private void BtnCancelEdit_Click(object sender, RoutedEventArgs e)
 {
 var result = MessageBox.Show("Are you sure you want to cancel editing? Any unsaved changes will be lost.", "Cancel Edit", MessageBoxButton.YesNo, MessageBoxImage.Question);
 if (result == MessageBoxResult.Yes) ResetForm();
 }

 private void TxtSearch_TextChanged(object sender, TextChangedEventArgs e)
 {
 var filter = TxtSearch.Text?.Trim();
 if (string.IsNullOrWhiteSpace(filter)) { ItemsDataGrid.ItemsSource = ItemsCollection; return; }
 var filtered = ItemsCollection.Where(it => (it.ID + it.Category + it.Name + it.Company + it.Location + it.Description).IndexOf(filter, StringComparison.CurrentCultureIgnoreCase) >=0).ToList();
 ItemsDataGrid.ItemsSource = filtered;
 }

 private void ViewTab_GotFocus(object sender, RoutedEventArgs e)
 {
 // Only load if collection is empty or if we're not currently loading
 if (ItemsCollection.Count == 0 && !_isLoadingItems)
 {
 System.Diagnostics.Debug.WriteLine("[ViewTab] Loading items because collection is empty");
 LoadItemsToGrid();
 }
 else
 {
 System.Diagnostics.Debug.WriteLine($"[ViewTab] Skipping load - Collection has {ItemsCollection.Count} items, IsLoading: {_isLoadingItems}");
 }
 }

 private void ItemsDataGrid_SelectionChanged(object sender, SelectionChangedEventArgs e)
 {
 if (ItemsDataGrid.SelectedItem is ItemRow item)
 {
 try
 {
 string imagePath = item.ImagePath ?? string.Empty;
 if (!string.IsNullOrEmpty(imagePath) && File.Exists(imagePath))
 {
 BitmapImage bitmap = new BitmapImage();
 bitmap.BeginInit();
 bitmap.CacheOption = BitmapCacheOption.OnLoad;
 bitmap.UriSource = new Uri(imagePath);
 bitmap.EndInit();
 PreviewImage.Source = bitmap;
 PreviewDetails.Text = $"ID: {item.ID}\nCategory: {item.Category}\nName: {item.Name}\nCompany: {item.Company}\nLocation: {item.Location}\nDescription: {item.Description}\nValue: ${item.Value}\nPath: {imagePath}";
 PreviewPanel.Visibility = Visibility.Visible;
 }
 else { PreviewImage.Source = null; PreviewDetails.Text = "Image file not found."; PreviewPanel.Visibility = Visibility.Visible; }
 }
 catch (Exception ex) { PreviewImage.Source = null; PreviewDetails.Text = $"Error loading image: {ex.Message}"; PreviewPanel.Visibility = Visibility.Visible; }
 }
 else PreviewPanel.Visibility = Visibility.Collapsed;
 }

 private void ImgPreview_MouseLeftButtonDown(object sender, MouseButtonEventArgs e)
 {
 // Check if crop mode is active (not just if crop button is visible)
 if (ImgPreview.Source == null || !_isCropModeActive) return;
 
 // If there's already a selection, clear it automatically to allow redrawing
 if (_cropRect.Width > 0 || _cropRect.Height > 0 || CropRectangle.Visibility == Visibility.Visible)
 {
     _cropRect = Rect.Empty;
     
     // Hide Clear Selection button if it was showing
     if (BtnClearSelection != null)
     {
         BtnClearSelection.Visibility = Visibility.Collapsed;
     }
     
     System.Diagnostics.Debug.WriteLine("[Crop] Previous selection cleared, starting new selection");
 }
 
 _isCropping = true; 
 _cropStartPoint = e.GetPosition(ImageCanvas);
 Canvas.SetLeft(CropRectangle, _cropStartPoint.X); 
 Canvas.SetTop(CropRectangle, _cropStartPoint.Y); 
 CropRectangle.Width = 0; 
 CropRectangle.Height = 0;
 CropRectangle.Visibility = Visibility.Visible;
 ImgPreview.CaptureMouse();
 StatusHint.Text = LocalizedStrings.CropHintStart;
 
 // Disable Crop button while drawing
 BtnCropImage.IsEnabled = false;
 
 EnterCropMode();
 }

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
 StatusHint.Text = LocalizedStrings.CropHintDragging;
 }

 private void ImgPreview_MouseLeftButtonUp(object sender, MouseButtonEventArgs e)
 {
 if (!_isCropping) return; 
 
 _isCropping = false; 
 ImgPreview.ReleaseMouseCapture(); 
 
 _cropRect = new Rect(Canvas.GetLeft(CropRectangle), Canvas.GetTop(CropRectangle), CropRectangle.Width, CropRectangle.Height);
 
 // Show Clear Selection button and enable Crop button if crop area is valid
 if (_cropRect.Width > 5 && _cropRect.Height > 5)
 {
     BtnCropImage.IsEnabled = true;
     
     if (BtnClearSelection != null)
     {
         BtnClearSelection.Visibility = Visibility.Visible;
     }
     
     StatusHint.Text = "Selection ready. Click 'Crop' to apply, or 'Clear Selection' to redraw.";
     
     System.Diagnostics.Debug.WriteLine($"[Crop] Selection made: {_cropRect.Width:F0}x{_cropRect.Height:F0}, Clear button visibility: {BtnClearSelection?.Visibility}");
 }
 else
 {
     // Selection too small, disable crop and clear the rectangle
     BtnCropImage.IsEnabled = false;
     CropRectangle.Visibility = Visibility.Collapsed;
     _cropRect = Rect.Empty;
     StatusHint.Text = "Selection too small. Draw a larger crop area.";
 }
 }

 private void BtnCropImage_Click(object sender, RoutedEventArgs e)
 {
     if (ImgPreview.Source == null || _cropRect.Width == 0 || _cropRect.Height == 0)
     {
         MessageBox.Show(
             "Please draw a crop area first by clicking and dragging on the image.",
             "No Crop Area",
             MessageBoxButton.OK,
             MessageBoxImage.Information);
         return;
     }

     BitmapSource source = ImgPreview.Source as BitmapSource ?? _originalImage;
     if (source == null) return;

     // Calculate scale factors between display and actual image
     double scaleX = source.PixelWidth / ImgPreview.ActualWidth;
     double scaleY = source.PixelHeight / ImgPreview.ActualHeight;

     // Convert crop rectangle from canvas coordinates to image coordinates
     Int32Rect cropArea = new Int32Rect(
         (int)(_cropRect.X * scaleX),
         (int)(_cropRect.Y * scaleY),
         (int)(_cropRect.Width * scaleX),
         (int)(_cropRect.Height * scaleY));

     // Ensure crop area is within image bounds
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
     var cropped = new CroppedBitmap(source, cropArea);
     ImgPreview.Source = cropped;
     
     // Update frozen image if from file
     if (_selectedImagePath != null)
     {
         _frozenImage = cropped;
     }

     // Update UI state
     CropRectangle.Visibility = Visibility.Collapsed;
     BtnCropImage.Visibility = Visibility.Collapsed;
     BtnClearSelection.Visibility = Visibility.Collapsed;
     BtnResetCrop.Visibility = Visibility.Visible;
     StatusHint.Text = "Image cropped. Click 'Reset Crop' to restore original.";
     
     ExitCropMode();
     
     System.Diagnostics.Debug.WriteLine($"[Crop] Image cropped to {cropArea.Width}x{cropArea.Height}");
 }

 private void BtnResetCrop_Click(object sender, RoutedEventArgs e)
 {
     if (_originalImage != null)
     {
         ImgPreview.Source = _originalImage;
         _frozenImage = _originalImage;
     }
     
     // Reset crop state
     CropRectangle.Visibility = Visibility.Collapsed;
     BtnCropImage.Visibility = Visibility.Visible;
     BtnCropImage.IsEnabled = false;  // Disabled until new selection
     BtnResetCrop.Visibility = Visibility.Collapsed;
     
     if (BtnClearSelection != null)
     {
         BtnClearSelection.Visibility = Visibility.Collapsed;
     }
     
     _cropRect = Rect.Empty;
     
     // Re-enter crop mode so user can draw new selection
     EnterCropMode();
     
     StatusHint.Text = "Original image restored. Click and drag to draw a crop area.";
     
     System.Diagnostics.Debug.WriteLine("[Crop] Reset to original image, Crop mode active");
 }

 private void BtnClearSelection_Click(object sender, RoutedEventArgs e)
 {
     // Clear the crop selection rectangle
     CropRectangle.Visibility = Visibility.Collapsed;
     _cropRect = Rect.Empty;
     
     if (BtnClearSelection != null)
     {
         BtnClearSelection.Visibility = Visibility.Collapsed;
     }
     
     // Disable Crop button until new selection is made
     BtnCropImage.IsEnabled = false;
     
     // Keep crop mode active so user can draw again immediately
     if (!_isCropModeActive)
     {
         EnterCropMode();
     }
     
     StatusHint.Text = "Selection cleared. Click and drag on the image to draw a new crop area.";
     
     System.Diagnostics.Debug.WriteLine("[Crop] Selection cleared, ready to draw new selection");
 }

 private async void BtnScanName_Click(object sender, RoutedEventArgs e)
 {
 try
 {
 // Check if we have an image to scan
 if (ImgPreview.Source == null && _originalImage == null)
 {
 MessageBox.Show(
 "Please load an image first before scanning.\n\n" +
 "You can:\n" +
 "• Start the webcam and take a picture\n" +
 "• Choose an image file from your computer",
 "No Image Available",
 MessageBoxButton.OK,
 MessageBoxImage.Information);
 return;
 }

 // Check if a provider is selected
 if (CmbOcrProvider.SelectedItem is not OcrProviderStatus selectedProvider)
 {
     MessageBox.Show(
         "Please select an OCR provider first.\n\n" +
         "Use the dropdown to choose which OCR engine to use.",
         "No Provider Selected",
         MessageBoxButton.OK,
         MessageBoxImage.Warning);
     return;
 }

 // Check if selected provider is available
 if (!selectedProvider.IsAvailable)
 {
     var providerTestResult = MessageBox.Show(
         $"The selected OCR provider ({selectedProvider.DisplayName}) is not available.\n\n" +
         $"Status: {selectedProvider.StatusMessage}\n\n" +
         "Would you like to test this provider now?",
         "Provider Unavailable",
         MessageBoxButton.YesNo,
         MessageBoxImage.Warning);

     if (providerTestResult == MessageBoxResult.Yes)
     {
         BtnTestOcr_Click(sender, e);
     }
     return;
 }
 
 // Check if we're already in selection mode with a selection made
 if (_isCropModeActive && _cropRect.Width > 0)
 {
     // Perform the actual OCR scan on selected area
     await PerformOcrScanAsync();
     return;
 }
 
 // No selection yet - offer options to user
 string message = "?? SCAN FOR TEXT\n\n";
 message += "How would you like to select the text area?\n\n";
 
 if (selectedProvider.IsAvailable)
 {
     message += "• Click YES for automatic text detection (recommended)\n";
     message += "  ? App will find text and show a selection box\n";
     message += "  ? You can adjust the box if needed\n";
     message += "  ? Then click 'Scan' again to extract text\n\n";
 }
 
 message += "• Click NO to manually select the text area\n";
 message += "  ? Draw a box around the text you want to scan\n";
 message += "  ? Then click 'Scan Selected Area' to extract text\n\n";
 
 message += "• Click CANCEL to scan the entire image\n";
 
 if (!selectedProvider.IsAvailable)
 {
     message += "\n?? Note: OCR is not available (missing language data).\n";
     message += "You can select areas visually but text won't be extracted.";
 }

 var result = MessageBox.Show(message, "Scan Options", MessageBoxButton.YesNoCancel, MessageBoxImage.Question);

 if (result == MessageBoxResult.Yes && selectedProvider.IsAvailable)
 {
     // Automatic text detection
     await AutoDetectTextArea();
     
     // After detection, update button to show it's ready to scan
     if (_cropRect.Width > 0)
     {
         BtnScanName.Content = "?? Scan Selected Area";
         BtnScanName.Background = (System.Windows.Media.Brush)FindResource("AccentBrush");
         StatusHint.Text = "? Text area detected! Click 'Scan Selected Area' to extract text.";
     }
 }
 else if (result == MessageBoxResult.No)
 {
     // Manual selection mode
     EnterCropMode();
     
     BtnScanName.Content = "?? Scan Selected Area";
     BtnScanName.Background = (System.Windows.Media.Brush)FindResource("AccentBrush");
     StatusHint.Text = "?? Draw a box around the text, then click 'Scan Selected Area' to extract.";
     
     MessageBox.Show(
         "Manual Selection Mode\n\n" +
         "?? How to select text area:\n" +
         "1. Click and drag on the image to draw a selection box\n" +
         "2. Position the box around the text you want to scan\n" +
         "3. Release the mouse button to confirm selection\n" +
         "4. Click '?? Scan Selected Area' button to extract text\n\n" +
         "You can redraw the selection by clicking and dragging again.",
         "Manual Selection",
         MessageBoxButton.OK,
         MessageBoxImage.Information);
 }
 else if (result == MessageBoxResult.Cancel)
 {
     // Scan entire image
     if (!selectedProvider.IsAvailable)
     {
         MessageBox.Show(
             "OCR is not available.\n\n" +
             "Please manually enter the text in the Name field.",
             "OCR Not Available",
             MessageBoxButton.OK,
             MessageBoxImage.Information);
         TxtName.Focus();
         return;
     }
     
     // Clear any existing selection and scan full image
     _cropRect = Rect.Empty;
     CropRectangle.Visibility = Visibility.Collapsed;
     ExitCropMode();
     
     await PerformOcrScanAsync();
 }
 }
 catch (Exception ex)
 {
 LogError("OCR scan failed", ex);
 MessageBox.Show(
 $"An error occurred while scanning:\n\n{ex.Message}",
 "Scan Error",
 MessageBoxButton.OK,
 MessageBoxImage.Error);
 }
 }

 // Automatically detects text areas in the image and shows a selection box
 private async Task AutoDetectTextArea()
 {
 Window? progressWindow = null;
 try
 {
 progressWindow = new Window
 {
 Title = "Detecting Text...",
 Width = 360,
 Height = 120,
 WindowStartupLocation = WindowStartupLocation.CenterOwner,
 Owner = this,
 ResizeMode = ResizeMode.NoResize,
 Content = new StackPanel
 {
 Margin = new Thickness(12),
 Children =
 {
 new TextBlock 
 { 
 Text = "?? Analyzing image for text regions...", 
 Margin = new Thickness(0,0,0,8),
 TextWrapping = TextWrapping.Wrap
 },
 new ProgressBar { IsIndeterminate = true, Height = 18 }
 }
 }
 };

 progressWindow.Show();

 // Perform text detection in background
 var detectedRect = await Task.Run(() =>
 {
 try
 {
 BitmapSource? bitmapSource = ImgPreview.Source as BitmapSource ?? _originalImage as BitmapSource;
 if (bitmapSource == null) return Rect.Empty;

 // Use simple contrast-based text detection
 return DetectTextBoundingBox(bitmapSource);
 }
 catch (Exception ex)
 {
 System.Diagnostics.Debug.WriteLine($"[AutoDetect] Error: {ex.Message}");
 return Rect.Empty;
 }
 });

 progressWindow?.Close();
 progressWindow = null;

 if (detectedRect.IsEmpty || detectedRect.Width < 10 || detectedRect.Height < 10)
 {
 var fallbackResult = MessageBox.Show(
 "? Could not automatically detect text area.\n\n" +
 "The image might be:\n" +
 "• Too uniform in color\n" +
 "• Low contrast\n" +
 "• Text is too small\n\n" +
 "Would you like to manually select the text area instead?",
 "Auto-Detection Failed",
 MessageBoxButton.YesNo,
 MessageBoxImage.Warning);

 if (fallbackResult == MessageBoxResult.Yes)
 {
 EnterCropMode();
 BtnScanName.Content = "?? Scan Selected Area";
 BtnScanName.Background = (System.Windows.Media.Brush)FindResource("AccentBrush");
 StatusHint.Text = "?? Draw a box around the text, then click 'Scan Selected Area'.";
 }
 
 return;
 }

 // Success! Show the detected area
 EnterCropMode();
 
 // Set the detected rectangle
 _cropRect = detectedRect;
 Canvas.SetLeft(CropRectangle, detectedRect.X);
 Canvas.SetTop(CropRectangle, detectedRect.Y);
 CropRectangle.Width = detectedRect.Width;
 CropRectangle.Height = detectedRect.Height;
 CropRectangle.Visibility = Visibility.Visible;

 // Update status
 StatusHint.Text = "? Text area detected! Click 'Scan Selected Area' to extract text.";

 MessageBox.Show(
 "? Text Area Detected!\n\n" +
 "A selection box has been placed around the detected text.\n\n" +
 "?? What to do next:\n" +
 "• If the box looks good ? Click '?? Scan Selected Area' button\n" +
 "• If you want to adjust ? Click and drag to redraw the selection\n\n" +
 "The red dashed box shows the area that will be scanned.",
 "Text Detected",
 MessageBoxButton.OK,
 MessageBoxImage.Information);
 }
 catch (Exception ex)
 {
 LogError("Auto-detect text area failed", ex);
 MessageBox.Show(
 $"Error during text detection:\n{ex.Message}\n\n" +
 "You can try manual selection instead.",
 "Detection Error",
 MessageBoxButton.OK,
 MessageBoxImage.Error);
 }
 finally
 {
 try { progressWindow?.Close(); } catch { }
 }
 }

 // Detects text bounding box using simple contrast analysis
 private Rect DetectTextBoundingBox(BitmapSource bitmap)
 {
 try
 {
 int width = bitmap.PixelWidth;
 int height = bitmap.PixelHeight;
 int stride = width * 4; // Assuming 32-bit BGRA format
 byte[] pixels = new byte[height * stride];

 // Copy pixels
 bitmap.CopyPixels(pixels, stride, 0);

 // Find bounds of high-contrast regions (likely text)
 int minX = width, minY = height, maxX = 0, maxY = 0;
 bool foundText = false;

 // Sample every few pixels for performance
 int step = Math.Max(1, Math.Min(width, height) / 100); // Adaptive sampling

 for (int y = 0; y < height; y += step)
 {
 for (int x = 0; x < width; x += step)
 {
 int index = y * stride + x * 4;
 if (index + 2 >= pixels.Length) continue;

 byte b = pixels[index];
 byte g = pixels[index + 1];
 byte r = pixels[index + 2];

 // Calculate luminance
 int luminance = (int)(0.299 * r + 0.587 * g + 0.114 * b);

 // Check surrounding pixels for contrast
 bool hasContrast = false;
 for (int dy = -step; dy <= step; dy += step)
 {
 for (int dx = -step; dx <= step; dx += step)
 {
 int ny = y + dy;
 int nx = x + dx;
 if (ny >= 0 && ny < height && nx >= 0 && nx < width)
 {
 int nIndex = ny * stride + nx * 4;
 if (nIndex + 2 < pixels.Length)
 {
 byte nb = pixels[nIndex];
 byte ng = pixels[nIndex + 1];
 byte nr = pixels[nIndex + 2];
 int nLuminance = (int)(0.299 * nr + 0.587 * ng + 0.114 * nb);

 // High contrast suggests text edge
 if (Math.Abs(luminance - nLuminance) > 60)
 {
 hasContrast = true;
 break;
 }
 }
 }
 }
 if (hasContrast) break;
 }

 if (hasContrast)
 {
 foundText = true;
 minX = Math.Min(minX, x);
 minY = Math.Min(minY, y);
 maxX = Math.Max(maxX, x);
 maxY = Math.Max(maxY, y);
 }
 }
 }

 if (!foundText || minX >= maxX || minY >= maxY)
 {
 return Rect.Empty;
 }

 // Add padding around detected region
 int padding = Math.Max(10, Math.Min(width, height) / 20);
 minX = Math.Max(0, minX - padding);
 minY = Math.Max(0, minY - padding);
 maxX = Math.Min(width, maxX + padding);
 maxY = Math.Min(height, maxY + padding);

 // Scale to canvas coordinates
 double scaleX = ImageCanvas.ActualWidth / width;
 double scaleY = ImageCanvas.ActualHeight / height;

 double canvasX = minX * scaleX;
 double canvasY = minY * scaleY;
 double canvasWidth = (maxX - minX) * scaleX;
 double canvasHeight = (maxY - minY) * scaleY;

 System.Diagnostics.Debug.WriteLine($"[AutoDetect] Found text at: ({canvasX}, {canvasY}) {canvasWidth}x{canvasHeight}");

 return new Rect(canvasX, canvasY, canvasWidth, canvasHeight);
 }
 catch (Exception ex)
 {
 System.Diagnostics.Debug.WriteLine($"[DetectTextBoundingBox] Error: {ex.Message}");
 return Rect.Empty;
 }
 }

 // Performs the actual OCR scan operation
 private async Task PerformOcrScanAsync()
 {
 Window? progressWindow = null;
 try
 {
 // Initialize OCR helper if needed
 if (_ocrHelper == null)
 {
 _ocrHelper = new OcrHelper();
 }

 progressWindow = new Window
 {
 Title = "Scanning...",
 Width = 360,
 Height = 120,
 WindowStartupLocation = WindowStartupLocation.CenterOwner,
 Owner = this,
 ResizeMode = ResizeMode.NoResize,
 Content = new StackPanel
 {
 Margin = new Thickness(12),
 Children =
 {
 new TextBlock
 {
 Text = _cropRect.Width > 0 ?
 "?? Scanning selected area for text..." :
 "?? Scanning entire image for text...",
 Margin = new Thickness(0,0,0,8)
 },
 new ProgressBar { IsIndeterminate = true, Height = 18 }
 }
 }
 };

 progressWindow.Show();

 // ? FIX: Prepare bitmap on UI thread BEFORE Task.Run
 BitmapSource? bitmapSource = ImgPreview.Source as BitmapSource ?? _originalImage as BitmapSource;
 if (bitmapSource == null)
 {
     progressWindow?.Close();
     return;
 }

 // Freeze to make thread-safe
 if (!bitmapSource.IsFrozen && bitmapSource.CanFreeze)
 {
     bitmapSource.Freeze();
 }

 BitmapSource scanSource = bitmapSource;

 // If user selected a specific area, crop to that area on UI thread
 if (_cropRect.Width > 0)
 {
     try
     {
         // Scale from canvas coordinates to image coordinates
         double scaleX = bitmapSource.PixelWidth / ImgPreview.ActualWidth;
         double scaleY = bitmapSource.PixelHeight / ImgPreview.ActualHeight;

         int sx = Math.Max(0, (int)(_cropRect.X * scaleX));
         int sy = Math.Max(0, (int)(_cropRect.Y * scaleY));
         int sw = Math.Max(1, (int)(_cropRect.Width * scaleX));
         int sh = Math.Max(1, (int)(_cropRect.Height * scaleY));

         // Ensure bounds are within image
         sx = Math.Min(sx, bitmapSource.PixelWidth - 1);
         sy = Math.Min(sy, bitmapSource.PixelHeight - 1);
         if (sx + sw > bitmapSource.PixelWidth) sw = bitmapSource.PixelWidth - sx;
         if (sy + sh > bitmapSource.PixelHeight) sh = bitmapSource.PixelHeight - sy;

         var croppedBitmap = new CroppedBitmap(bitmapSource, new Int32Rect(sx, sy, sw, sh));
         
         // Freeze the cropped bitmap too
         if (croppedBitmap.CanFreeze)
         {
             croppedBitmap.Freeze();
         }
         
         scanSource = croppedBitmap;

         System.Diagnostics.Debug.WriteLine($"[OCR] Scanning cropped area: {sx},{sy} {sw}x{sh}");
     }
     catch (Exception cropEx)
     {
         System.Diagnostics.Debug.WriteLine($"[OCR] Crop failed, using full image: {cropEx.Message}");
         scanSource = bitmapSource;
     }
 }
 else
 {
     System.Diagnostics.Debug.WriteLine("[OCR] Scanning full image");
 }

 // Get selected OCR provider
 OcrProvider selectedProvider = OcrProvider.Tesseract; // Default
 if (CmbOcrProvider.SelectedItem is OcrProviderStatus providerStatus)
 {
     selectedProvider = providerStatus.Provider;
     System.Diagnostics.Debug.WriteLine($"[OCR] Using provider: {providerStatus.DisplayName}");
 }

 // Now perform OCR in background thread with frozen, thread-safe bitmap
 var resultText = await Task.Run(async () =>
 {
     try
     {
         // scanSource is already frozen and thread-safe
         // Use the explicitly selected provider (not Auto)
         var rawText = await _ocrHelper!.ExtractTextFromImage(scanSource, selectedProvider);

         if (string.IsNullOrWhiteSpace(rawText) || rawText.StartsWith("[ERROR"))
         {
             return rawText ?? string.Empty;
         }

         // Extract product name from OCR text
         var productName = _ocrHelper!.ExtractProductName(rawText);
         return productName ?? string.Empty;
     }
     catch (Exception ex)
     {
         System.Diagnostics.Debug.WriteLine($"[OCR] Error: {ex.Message}");
         return $"[ERROR: {ex.Message}]";
     }
 });

 progressWindow?.Close();
 progressWindow = null;

 // Display results
 if (string.IsNullOrWhiteSpace(resultText))
 {
 MessageBox.Show(
 "No text was detected in the " +
 (_cropRect.Width > 0 ? "selected area" : "image") + ".\n\n" +
 "?? Tips:\n" +
 "• Ensure the image is clear and well-lit\n" +
 "• Try selecting a smaller area with just the text\n" +
 "• Make sure text is horizontal and readable",
 "No Text Found",
 MessageBoxButton.OK,
 MessageBoxImage.Information);
 }
 else if (resultText.StartsWith("[ERROR"))
 {
 MessageBox.Show(
 $"OCR scanning failed:\n{resultText}\n\n" +
 "Please ensure Tesseract OCR is properly installed with eng.traineddata file.",
 "OCR Error",
 MessageBoxButton.OK,
 MessageBoxImage.Error);
 }
 else
 {
 // Success! Insert the detected name
 var scanResult = MessageBox.Show(
 $"? Text detected successfully!\n\n" +
 $"Found: \"{resultText.Trim()}\"\n\n" +
 "Would you like to use this as the item name?",
 "Product Name Found",
 MessageBoxButton.YesNo,
 MessageBoxImage.Question);

 if (scanResult == MessageBoxResult.Yes)
 {
 TxtName.Text = resultText.Trim();

 // Reset crop mode if active
 if (_isCropModeActive)
 {
 ExitCropMode();
 BtnScanName.Content = "?? Scan";
 BtnScanName.ClearValue(BackgroundProperty);
 _cropRect = Rect.Empty;
 CropRectangle.Visibility = Visibility.Collapsed;
 }

 // Focus on the Name textbox so user can review/edit
 TxtName.Focus();
 TxtName.SelectAll();
 }
 }
 }
 catch (Exception ex)
 {
 LogError("OCR scan execution failed", ex);
 throw;
 }
 finally
 {
 try { progressWindow?.Close(); } catch { }
 }
 }

 // Helper method to sanitize filename
 private string SanitizeFileName(string name)
 {
 return Path.GetInvalidFileNameChars().Aggregate(name, (current, c) => current.Replace(c.ToString(), string.Empty));
 }

 private void BtnEnterCropMode_Click(object sender, RoutedEventArgs e)
 {
     // Check if webcam is running without frozen image
     if (_isWebcamRunning && !_isImageFrozen)
     {
         MessageBox.Show(
             "Cannot enable crop mode on live webcam feed.\n\n" +
             "Please take a picture first by clicking 'Take Picture',\n" +
             "then you can crop the captured image.",
             "Take Picture First",
             MessageBoxButton.OK,
             MessageBoxImage.Information);
         return;
     }
     
     // Check if we have an image to crop
     if (ImgPreview.Source == null && _originalImage == null)
     {
         MessageBox.Show(
             "Please load an image first before enabling crop mode.\n\n" +
             "You can:\n" +
             "• Start the webcam and take a picture\n" +
             "• Choose an image file from your computer",
             "No Image Available",
             MessageBoxButton.OK,
             MessageBoxImage.Information);
         return;
     }
     
     if (_isCropModeActive)
         ExitCropMode();
     else
         EnterCropMode();
}

// Diagnostic helper handlers
 private void BtnDiagnostic_Click(object sender, RoutedEventArgs e)
 {
 try
 {
 var diagnostic = new DiagnosticHelper(_excelFilePath, _imagesPath);
 string report = diagnostic.GenerateDiagnosticReport();
 
 // Show report in a window
 var reportWindow = new Window
 {
 Title = "Image Diagnostic Report",
 Width = 700,
 Height = 600,
 WindowStartupLocation = WindowStartupLocation.CenterOwner,
 Owner = this,
 Content = new ScrollViewer
 {
 Content = new TextBlock
 {
 Text = report,
 FontFamily = new System.Windows.Media.FontFamily("Consolas, Courier New"),
 Padding = new Thickness(10),
 TextWrapping = TextWrapping.NoWrap
 }
 }
 };
 reportWindow.ShowDialog();
 }
 catch (Exception ex)
 {
 MessageBox.Show($"Error generating diagnostic report: {ex.Message}", "Diagnostic Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }

 private void BtnFixPaths_Click(object sender, RoutedEventArgs e)
 {
 try
 {
 var confirmResult = MessageBox.Show(
 "This will automatically update image paths in the Excel file to point to existing image files.\n\n" +
 "A diagnostic report will run first to show you what will be fixed.\n\n" +
 "Do you want to continue?",
 "Fix Image Paths",
 MessageBoxButton.YesNo,
 MessageBoxImage.Question);

 if (confirmResult == MessageBoxResult.Yes)
 {
 var diagnostic = new DiagnosticHelper(_excelFilePath, _imagesPath);
 var result = diagnostic.FixImagePaths();
 
 if (result.Success)
 {
 MessageBox.Show(result.Message, "Success", MessageBoxButton.OK, MessageBoxImage.Information);
 LoadItemsToGrid();
 }
 else
 {
 MessageBox.Show(result.Message, "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }
 }
 catch (Exception ex)
 {
 MessageBox.Show($"Error fixing image paths: {ex.Message}", "Fix Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }

 private void BtnEnhancedMigration_Click(object sender, RoutedEventArgs e)
 {
 try
 {
 var confirmResult = MessageBox.Show(
 "?? SMART MIGRATION\n\n" +
 "This will:\n" +
 "  • Convert all IDs to 4-digit format (0001, 0002, etc.)\n" +
 "  • Scan actual image files on disk\n" +
 "  • Intelligently match files to Excel entries\n" +
 "  • Rename all image files to match new IDs\n" +
 "• Update Excel with correct paths\n\n" +
 "A complete backup will be created before migration.\n\n" +
 "This is the BEST option if:\n" +
 "  • Images exist but paths in Excel are wrong/empty\n" +
 "  • You restored from backup and nothing matches\n" +
 "  • Previous migration renamed Excel IDs but not files\n\n" +
 "Continue with Smart Migration?",
 "Smart Migration",
 MessageBoxButton.YesNo,
 MessageBoxImage.Question);

 if (confirmResult == MessageBoxResult.Yes)
 {
 var progressWindow = new Window
 {
 Title = "Running Smart Migration...",
 Width = 400,
 Height = 150,
 WindowStartupLocation = WindowStartupLocation.CenterOwner,
 Owner = this,
 ResizeMode = ResizeMode.NoResize,
 Content = new StackPanel
 {
 Margin = new Thickness(12),
 Children =
 {
 new TextBlock { Text = "Analyzing and migrating...", Margin = new Thickness(0,0,0,8), FontWeight = FontWeights.Bold },
 new ProgressBar { IsIndeterminate = true, Height = 20, Margin = new Thickness(0,0,0,8) },
 new TextBlock { Text = "Please wait. This may take a few moments.", FontSize = 11 }
 }
 }
 };

 progressWindow.Show();
 System.Windows.Threading.Dispatcher.CurrentDispatcher.Invoke(
 System.Windows.Threading.DispatcherPriority.Background,
 new Action(delegate { }));

 var migrationUtility = new EnhancedMigrationUtility(_excelFilePath, _imagesPath);
 var result = migrationUtility.PerformEnhancedMigration();
 progressWindow.Close();

 string resultMessage = result.Message;
 
 if (result.Errors.Count > 0)
 {
 resultMessage += "\n\n?? Some issues occurred:\n";
 foreach (var error in result.Errors.Take(5))
 {
 resultMessage += $"  • {error}\n";
 }
 
 if (result.Errors.Count > 5)
 {
 resultMessage += $"  ... and {result.Errors.Count - 5} more errors.";
 }
 }

 if (!string.IsNullOrEmpty(result.BackupPath))
 {
 resultMessage += $"\n\n?? Backup saved to:\n{result.BackupPath}";
 }

 resultMessage += "\n\n?? Refreshing inventory...";

 MessageBox.Show(
 resultMessage,
 result.Success ? "Migration Complete" : "Migration Issues",
 MessageBoxButton.OK,
 result.Success ? MessageBoxImage.Information : MessageBoxImage.Warning);

 LoadItemsToGrid();
 LoadCategories();
 }
 }
 catch (Exception ex)
 {
 LogError("Enhanced migration failed", ex);
 MessageBox.Show(
 $"Migration error: {ex.Message}\n\n" +
 $"Error details have been logged to:\n{_errorLogPath}",
 "Migration Error",
 MessageBoxButton.OK,
 MessageBoxImage.Error);
 }
 }

 private void BtnViewRawData_Click(object sender, RoutedEventArgs e)
 {
 try
 {
 var rawData = new System.Text.StringBuilder();
 rawData.AppendLine("=== RAW EXCEL DATA ===");
 rawData.AppendLine($"File: {_excelFilePath}");
 rawData.AppendLine($"File Exists: {File.Exists(_excelFilePath)}");
 rawData.AppendLine();

 using (var workbook = new ClosedXML.Excel.XLWorkbook(_excelFilePath))
 {
 var worksheet = workbook.Worksheet("Inventory");
 rawData.AppendLine("=== COLUMN HEADERS ===");
 var headerRow = worksheet.Row(1);
 for (int col = 1; col <= 8; col++)
 {
 rawData.AppendLine($"Column {col}: {headerRow.Cell(col).GetString()}");
 }

 rawData.AppendLine();
 rawData.AppendLine("=== SAMPLE DATA (First 5 rows) ===");
 
 int rowCount = 0;
 foreach (var row in worksheet.RowsUsed().Skip(1).Take(5))
 {
 rowCount++;
 rawData.AppendLine($"\n--- Row {row.RowNumber()} ---");
 rawData.AppendLine($"ID: {row.Cell(1).GetString()}");
 rawData.AppendLine($"Category: {row.Cell(2).GetString()}");
 rawData.AppendLine($"Name: {row.Cell(3).GetString()}");
 rawData.AppendLine($"Company: {row.Cell(4).GetString()}");
 rawData.AppendLine($"Location: {row.Cell(5).GetString()}");
 rawData.AppendLine($"Description: {row.Cell(6).GetString()}");
 rawData.AppendLine($"Value: {row.Cell(7).GetString()}");
 
 string imagePath = row.Cell(8).GetString();
 rawData.AppendLine($"ImagePath: {imagePath}");
 rawData.AppendLine($"  File Exists: {!string.IsNullOrEmpty(imagePath) && File.Exists(imagePath)}");
 }

 rawData.AppendLine();
 rawData.AppendLine($"=== SUMMARY ===");
 rawData.AppendLine($"Total rows (excluding header): {worksheet.RowsUsed().Count() - 1}");
 }

 var viewer = new Window
 {
 Title = "Raw Excel Data",
 Width = 700,
 Height = 600,
 WindowStartupLocation = WindowStartupLocation.CenterOwner,
 Owner = this,
 Content = new ScrollViewer
 {
 Content = new TextBox
 {
 Text = rawData.ToString(),
 FontFamily = new System.Windows.Media.FontFamily("Consolas, Courier New"),
 Padding = new Thickness(10),
 IsReadOnly = true,
 TextWrapping = TextWrapping.NoWrap,
 VerticalScrollBarVisibility = ScrollBarVisibility.Auto,
 HorizontalScrollBarVisibility = ScrollBarVisibility.Auto
 }
 }
 };
 viewer.ShowDialog();
 }
 catch (Exception ex)
 {
 MessageBox.Show($"Error reading Excel file: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 }
 }

 private void BtnBackupData_Click(object sender, RoutedEventArgs e)
 {
     try
     {
         // Ask user where to save the backup
         var saveDialog = new Microsoft.Win32.SaveFileDialog
         {
             Title = "Save Backup As",
             Filter = "ZIP Archive (*.zip)|*.zip",
             FileName = $"ItemManager_Backup_{DateTime.Now:yyyyMMdd_HHmmss}.zip",
             DefaultExt = ".zip"
         };

         if (saveDialog.ShowDialog() != true)
         {
             return; // User cancelled
         }

         string backupPath = saveDialog.FileName;

         // Show progress window
         var progressWindow = new Window
         {
             Title = "Creating Backup...",
             Width = 400,
             Height = 170,
             WindowStartupLocation = WindowStartupLocation.CenterOwner,
             Owner = this,
             ResizeMode = ResizeMode.NoResize,
             Content = new StackPanel
             {
                 Margin = new Thickness(20),
                 Children =
                 {
                     new TextBlock
                     {
                         Text = "Creating backup archive...",
                         FontSize = 14,
                         FontWeight = FontWeights.Bold,
                         TextAlignment = TextAlignment.Center,
                         Margin = new Thickness(0, 0, 0, 10)
                     },
                     new ProgressBar
                     {
                         IsIndeterminate = true,
                         Height = 20,
                         Margin = new Thickness(0, 0, 0, 10)
                     },
                     new TextBlock
                     {
                         Text = "• Compressing Inventory.xlsx\n• Compressing Images folder\n• Creating ZIP archive",
                         FontSize = 11,
                         TextAlignment = TextAlignment.Left
                     }
                 }
             }
         };

         progressWindow.Show();

         // Perform backup on background thread
         System.Threading.Tasks.Task.Run(() =>
         {
             try
             {
                 // Delete existing backup file if it exists
                 if (File.Exists(backupPath))
                 {
                     File.Delete(backupPath);
                 }

                 // Create ZIP archive
                 using (var archive = ZipFile.Open(backupPath, ZipArchiveMode.Create))
                 {
                     // Add Inventory.xlsx
                     if (File.Exists(_excelFilePath))
                     {
                         using (var fileStream = File.OpenRead(_excelFilePath))
                         {
                             var entry = archive.CreateEntry("Inventory.xlsx", CompressionLevel.Optimal);
                             using (var entryStream = entry.Open())
                             {
                                 fileStream.CopyTo(entryStream);
                             }
                         }
                     }

                     // Add all images
                     if (Directory.Exists(_imagesPath))
                     {
                         AddDirectoryToZip(archive, _imagesPath, "Images");
                     }

                     // Add a readme file
                     var readmeEntry = archive.CreateEntry("README.txt", CompressionLevel.Optimal);
                     using (var writer = new StreamWriter(readmeEntry.Open()))
                     {
                         writer.WriteLine("ItemManager Backup");
                         writer.WriteLine($"Created: {DateTime.Now}");
                         writer.WriteLine();
                         writer.WriteLine("This backup contains:");
                         writer.WriteLine("- Inventory.xlsx: Your complete inventory database");
                         writer.WriteLine("- Images folder: All item images organized by category");
                         writer.WriteLine();
                         writer.WriteLine("To restore:");
                         writer.WriteLine("1. Extract this ZIP file");
                         writer.WriteLine("2. Copy Inventory.xlsx to your data folder");
                         writer.WriteLine("3. Copy the Images folder to your data folder");
                         writer.WriteLine("4. Restart ItemManager");
                     }
                 }

                 // Calculate backup size
                 var fileInfo = new FileInfo(backupPath);
                 string sizeStr = fileInfo.Length < 1024 * 1024 
                     ? $"{fileInfo.Length / 1024.0:F2} KB"
                     : $"{fileInfo.Length / (1024.0 * 1024.0):F2} MB";

                 // Close progress window and show success on UI thread
                 Dispatcher.Invoke(() =>
                 {
                     progressWindow.Close();

                     var result = MessageBox.Show(
                         $"? Backup created successfully!\n\n" +
                         $"File: {Path.GetFileName(backupPath)}\n" +
                         $"Size: {sizeStr}\n" +
                         $"Location: {Path.GetDirectoryName(backupPath)}\n\n" +
                         $"This backup includes:\n" +
                         $"• Inventory.xlsx (your database)\n" +
                         $"• All images organized by category\n" +
                         $"• Instructions for restoration\n\n" +
                         $"Would you like to open the backup folder?",
                         "Backup Complete",
                         MessageBoxButton.YesNo,
                         MessageBoxImage.Information);

                     if (result == MessageBoxResult.Yes)
                     {
                         // Open folder in Explorer
                         System.Diagnostics.Process.Start("explorer.exe", $"/select,\"{backupPath}\"");
                     }
                 });
             }
             catch (Exception ex)
             {
                 Dispatcher.Invoke(() =>
                 {
                     progressWindow.Close();
                     MessageBox.Show(
                         $"Backup failed: {ex.Message}\n\nPlease ensure you have write permissions to the selected location.",
                         "Backup Error",
                         MessageBoxButton.OK,
                         MessageBoxImage.Error);
                 });
             }
         });
     }
     catch (Exception ex)
     {
         MessageBox.Show($"Error starting backup: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
     }
 }

 private void AddDirectoryToZip(ZipArchive archive, string sourceDir, string entryPrefix)
 {
     // Add all files in this directory
     foreach (string file in Directory.GetFiles(sourceDir))
     {
         string entryName = Path.Combine(entryPrefix, Path.GetFileName(file)).Replace("\\", "/");
         
         using (var fileStream = File.OpenRead(file))
         {
             var entry = archive.CreateEntry(entryName, CompressionLevel.Optimal);
             using (var entryStream = entry.Open())
             {
                 fileStream.CopyTo(entryStream);
             }
         }
     }

     // Recursively add subdirectories
     foreach (string subDir in Directory.GetDirectories(sourceDir))
     {
         string subDirName = Path.GetFileName(subDir);
         string newPrefix = Path.Combine(entryPrefix, subDirName);
         AddDirectoryToZip(archive, subDir, newPrefix);
     }
 }

 private void MainWindow_Closing(object? sender, System.ComponentModel.CancelEventArgs e)
 {
 try
 {
 StopWebcam();
 }
 catch
 {
 }
 }

 // Hyperlink click handler to open URLs in default browser
 private void Hyperlink_RequestNavigate(object sender, System.Windows.Navigation.RequestNavigateEventArgs e)
 {
     try
     {
         // Open the URL in the default browser
         System.Diagnostics.Process.Start(new System.Diagnostics.ProcessStartInfo
         {
             FileName = e.Uri.AbsoluteUri,
             UseShellExecute = true
         });
         e.Handled = true;
     }
     catch (Exception ex)
     {
         MessageBox.Show($"Could not open link: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
     }
 }

 // Gemini API Key Management
 private void BtnSaveGeminiKey_Click(object sender, RoutedEventArgs e)
 {
     try
     {
         string apiKey = TxtGeminiApiKey.Password;
         
         if (string.IsNullOrWhiteSpace(apiKey))
         {
             MessageBox.Show(
                 "Please enter an API key.",
                 "API Key Required",
                 MessageBoxButton.OK,
                 MessageBoxImage.Warning);
             return;
         }
         
         // Basic validation
         if (!GeminiOcrClient.ValidateApiKeyFormat(apiKey))
         {
             var result = MessageBox.Show(
                 "The API key format doesn't look correct.\n\n" +
                 "Google API keys typically start with 'AIza' and are about 39 characters long.\n\n" +
                 "Do you want to save it anyway?",
                 "Invalid Format",
                 MessageBoxButton.YesNo,
                 MessageBoxImage.Question);
             
             if (result != MessageBoxResult.Yes)
             {
                 return;
             }
         }
         
         // Save the API key
         bool success = GeminiConfig.SaveApiKey(apiKey);
         
         if (success)
         {
             UpdateGeminiStatus();
             
             MessageBox.Show(
                 "? API key saved successfully!\n\n" +
                 "The key has been encrypted and stored securely.\n\n" +
                 "Gemini OCR will now be used when you scan product names.\n" +
                 "Tesseract will be used as a fallback if Gemini is unavailable.",
                 "Success",
                 MessageBoxButton.OK,
                 MessageBoxImage.Information);
             
             // Clear the password box for security
             TxtGeminiApiKey.Clear();
         }
         else
         {
             MessageBox.Show(
                 "Failed to save API key.\n\n" +
                 "Please check the error log for details.",
                 "Error",
                 MessageBoxButton.OK,
                 MessageBoxImage.Error);
         }
     }
     catch (Exception ex)
     {
         LogError("Failed to save Gemini API key", ex);
         MessageBox.Show(
             $"Error saving API key: {ex.Message}",
             "Error",
             MessageBoxButton.OK,
             MessageBoxImage.Error);
     }
 }
 
 private async void BtnTestGemini_Click(object sender, RoutedEventArgs e)
 {
     Window? progressWindow = null;
     try
     {
         // Check if we have a key in the password box or in config
         string? apiKey = null;
         
         if (!string.IsNullOrWhiteSpace(TxtGeminiApiKey.Password))
         {
             apiKey = TxtGeminiApiKey.Password;
         }
         else
         {
             apiKey = GeminiConfig.LoadApiKey();
         }
         
         if (string.IsNullOrWhiteSpace(apiKey))
         {
             MessageBox.Show(
                 "No API key found.\n\n" +
                 "Please enter an API key in the text box above.",
                 "API Key Required",
                 MessageBoxButton.OK,
                 MessageBoxImage.Warning);
             return;
         }
         
         // Show progress window
         progressWindow = new Window
         {
             Title = "Testing Connection...",
             Width = 360,
             Height = 120,
             WindowStartupLocation = WindowStartupLocation.CenterOwner,
             Owner = this,
             ResizeMode = ResizeMode.NoResize,
             Content = new StackPanel
             {
                 Margin = new Thickness(12),
                 Children =
                 {
                     new TextBlock 
                     { 
                         Text = "Testing connection to Google Gemini API...", 
                         Margin = new Thickness(0,0,0,8) 
                     },
                     new ProgressBar { IsIndeterminate = true, Height = 18 }
                 }
             }
         };
         
         progressWindow.Show();
         
         // Test the connection
         var client = new GeminiOcrClient(apiKey);
         var testResult = await client.TestConnectionAsync();
         
         progressWindow.Close();
         progressWindow = null;
         
         if (testResult.Success)
         {
             MessageBox.Show(
                 $"? {testResult.Message}\n\n" +
                 "Your API key is working correctly.\n" +
                 "Gemini OCR is ready to use!",
                 "Test Successful",
                 MessageBoxButton.OK,
                 MessageBoxImage.Information);
         }
         else
         {
             MessageBox.Show(
                 $"? Connection failed:\n\n" +
                 $"{testResult.Message}\n\n" +
                 "Please check:\n" +
                 "• Your API key is correct\n" +
                 "• You have an internet connection\n" +
                 "• Your Google Cloud project has the Gemini API enabled",
                 "Test Failed",
                 MessageBoxButton.OK,
                 MessageBoxImage.Error);
         }
     }
     catch (Exception ex)
     {
         LogError("Gemini API test failed", ex);
         MessageBox.Show(
             $"Error testing connection: {ex.Message}",
             "Error",
             MessageBoxButton.OK,
             MessageBoxImage.Error);
     }
     finally
     {
         try { progressWindow?.Close(); } catch { }
     }
 }
 
 private void BtnRemoveGeminiKey_Click(object sender, RoutedEventArgs e)
 {
     try
     {
         var result = MessageBox.Show(
             "Are you sure you want to remove the saved API key?\n\n" +
             "This will disable Gemini OCR and switch back to Tesseract.",
             "Remove API Key",
             MessageBoxButton.YesNo,
             MessageBoxImage.Question);
         
         if (result == MessageBoxResult.Yes)
         {
             bool success = GeminiConfig.RemoveApiKey();
             
             if (success)
             {
                 UpdateGeminiStatus();
                 TxtGeminiApiKey.Clear();
                 
                 MessageBox.Show(
                     "API key removed successfully.\n\n" +
                     "Gemini OCR has been disabled.\n" +
                     "The app will use Tesseract for OCR.",
                     "Removed",
                     MessageBoxButton.OK,
                     MessageBoxImage.Information);
             }
             else
             {
                 MessageBox.Show(
                     "Failed to remove API key.",
                     "Error",
                     MessageBoxButton.OK,
                     MessageBoxImage.Error);
             }
         }
     }
     catch (Exception ex)
     {
         LogError("Failed to remove Gemini API key", ex);
         MessageBox.Show(
             $"Error removing API key: {ex.Message}",
             "Error",
             MessageBoxButton.OK,
             MessageBoxImage.Error);
     }
 }
 
 private void UpdateGeminiStatus()
 {
     try
     {
         if (GeminiConfig.HasApiKey())
         {
             TxtGeminiStatus.Text = "? Gemini OCR Active";
             TxtGeminiStatus.Foreground = new SolidColorBrush((System.Windows.Media.Color)System.Windows.Media.ColorConverter.ConvertFromString("#4CAF50"));
         }
         else
         {
             TxtGeminiStatus.Text = "?? Not Configured (Using Tesseract)";
             TxtGeminiStatus.Foreground = new SolidColorBrush((System.Windows.Media.Color)System.Windows.Media.ColorConverter.ConvertFromString("#FF5722"));
         }
     }
     catch (Exception ex)
     {
         System.Diagnostics.Debug.WriteLine($"[Gemini] Error updating status: {ex.Message}");
     }
 }

 // OCR Provider Management
 private async Task InitializeOcrProvidersAsync()
 {
     try
     {
         System.Diagnostics.Debug.WriteLine("[OCR] Initializing OCR providers...");
         
         // Get status of all OCR providers
         var statuses = await OcrHelper.GetProviderStatusesAsync();
         
         // Populate the ComboBox
         CmbOcrProvider.ItemsSource = statuses;
         
         // Select the first available provider, or first one if none available
         var firstAvailable = statuses.FirstOrDefault(s => s.IsAvailable);
         if (firstAvailable != null)
         {
             CmbOcrProvider.SelectedItem = firstAvailable;
             System.Diagnostics.Debug.WriteLine($"[OCR] Selected provider: {firstAvailable.DisplayName}");
         }
         else if (statuses.Count > 0)
         {
             CmbOcrProvider.SelectedIndex = 0;
             System.Diagnostics.Debug.WriteLine("[OCR] No available providers, selected first");
         }
     }
     catch (Exception ex)
     {
         LogError("Failed to initialize OCR providers", ex);
         MessageBox.Show(
             $"Error initializing OCR providers: {ex.Message}\n\n" +
             "You may still be able to use OCR, but provider selection might not work correctly.",
             "Initialization Warning",
             MessageBoxButton.OK,
             MessageBoxImage.Warning);
     }
 }

 private async void CmbOcrProvider_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e)
 {
     try
     {
         if (CmbOcrProvider.SelectedItem is OcrProviderStatus selectedProvider)
         {
             System.Diagnostics.Debug.WriteLine($"[OCR] Provider changed to: {selectedProvider.DisplayName}");
             
             // Update UI to show if provider is available
             if (!selectedProvider.IsAvailable)
             {
                 MessageBox.Show(
                     $"{selectedProvider.DisplayName} is not currently available.\n\n" +
                     $"Status: {selectedProvider.StatusMessage}\n\n" +
                     "The scan button will not work until you configure this provider or select a different one.",
                     "Provider Unavailable",
                     MessageBoxButton.OK,
                     MessageBoxImage.Warning);
             }
         }
     }
     catch (Exception ex)
     {
         System.Diagnostics.Debug.WriteLine($"[OCR] Error in provider selection: {ex.Message}");
     }
 }

 private async void BtnTestOcr_Click(object sender, RoutedEventArgs e)
 {
     Window? progressWindow = null;
     try
     {
         if (CmbOcrProvider.SelectedItem is not OcrProviderStatus selectedProvider)
         {
             MessageBox.Show(
                 "Please select an OCR provider first.",
                 "No Provider Selected",
                 MessageBoxButton.OK,
                 MessageBoxImage.Information);
             return;
         }

         // Show progress window
         progressWindow = new Window
         {
             Title = "Testing OCR Provider...",
             Width = 360,
             Height = 120,
             WindowStartupLocation = WindowStartupLocation.CenterOwner,
             Owner = this,
             ResizeMode = ResizeMode.NoResize,
             Content = new StackPanel
             {
                 Margin = new Thickness(12),
                 Children =
                 {
                     new TextBlock
                     {
                         Text = $"Testing {selectedProvider.DisplayName}...",
                         Margin = new Thickness(0,0,0,8)
                     },
                     new ProgressBar { IsIndeterminate = true, Height = 18 }
                 }
             }
         };

         progressWindow.Show();

         // Test the provider based on type
         string testResult;
         bool success;

         switch (selectedProvider.Provider)
         {
             case OcrProvider.Tesseract:
                 (success, testResult) = await TestTesseractAsync();
                 break;

             case OcrProvider.Gemini:
                 (success, testResult) = await TestGeminiAsync();
                 break;

             case OcrProvider.Llama:
                 (success, testResult) = await TestLlamaAsync();
                 break;

             default:
                 success = false;
                 testResult = "Unknown provider type";
                 break;
         }

         progressWindow.Close();
         progressWindow = null;

         // Show result
         MessageBox.Show(
             testResult,
             success ? "Test Successful" : "Test Failed",
             MessageBoxButton.OK,
             success ? MessageBoxImage.Information : MessageBoxImage.Error);

         // Refresh provider list
         await InitializeOcrProvidersAsync();
     }
     catch (Exception ex)
     {
         LogError("OCR provider test failed", ex);
         MessageBox.Show(
             $"Error testing OCR provider: {ex.Message}",
             "Test Error",
             MessageBoxButton.OK,
             MessageBoxImage.Error);
     }
     finally
     {
         try { progressWindow?.Close(); } catch { }
     }
 }

 private async Task<(bool Success, string Message)> TestTesseractAsync()
 {
     try
     {
         if (!OcrHelper.IsOcrAvailable())
         {
             return (false, "Tesseract is not available.\n\n" +
                          "The eng.traineddata file is missing.\n\n" +
                          $"Expected location:\n{OcrHelper.GetTessDataPath()}");
         }

         // Try to create an OCR helper instance
         var helper = new OcrHelper();

         return (true, "? Tesseract is working correctly!\n\n" +
                      "The eng.traineddata file is present and accessible.\n\n" +
                      "You can use Tesseract for offline OCR.");
     }
     catch (Exception ex)
     {
         return (false, $"Tesseract test failed:\n\n{ex.Message}");
     }
 }

 private async Task<(bool Success, string Message)> TestGeminiAsync()
 {
     try
     {
         string? apiKey = GeminiConfig.LoadApiKey();
         if (string.IsNullOrWhiteSpace(apiKey))
         {
             return (false, "Gemini API key is not configured.\n\n" +
                          "Please go to Tools tab and save your API key first.");
         }

         // Check internet connectivity
         if (!await CheckInternetAsync())
         {
             return (false, "No internet connection.\n\n" +
                          "Gemini requires internet to work.\n\n" +
                          "Please check your connection and try again.");
         }

         // Test the API
         var client = new GeminiOcrClient(apiKey);
         var testResult = await client.TestConnectionAsync();

         if (testResult.Success)
         {
             return (true, "? Gemini API is working correctly!\n\n" +
                          testResult.Message + "\n\n" +
                          "You can use Gemini for high-accuracy online OCR.");
         }
         else
         {
             return (false, $"Gemini API test failed:\n\n{testResult.Message}");
         }
     }
     catch (Exception ex)
     {
         return (false, $"Gemini test failed:\n\n{ex.Message}");
     }
 }

 private async Task<(bool Success, string Message)> TestLlamaAsync()
 {
     try
     {
         if (!LlamaOcrClient.IsModelAvailable())
         {
             return (false, "Llama model is not available.\n\n" +
                          "Please ensure:\n" +
                          "• Ollama is installed and running\n" +
                          "• Vision model is downloaded (e.g., 'ollama pull llava')\n" +
                          "• Ollama is listening on localhost:11434\n\n" +
                          "Current endpoint: " + (LlamaConfig.GetEndpoint() ?? "http://localhost:11434"));
         }

         // Test the connection
         var client = new LlamaOcrClient();
         var testResult = await client.TestConnectionAsync();

         if (testResult.Success)
         {
             return (true, "? Llama model is working correctly!\n\n" +
                          testResult.Message + "\n\n" +
                          "You can use local Llama for private, offline AI-powered OCR.");
         }
         else
         {
             return (false, $"Llama test failed:\n\n{testResult.Message}");
         }
     }
     catch (Exception ex)
     {
         return (false, $"Llama test failed:\n\n{ex.Message}");
     }
 }

 private async Task<bool> CheckInternetAsync()
 {
     try
     {
         using var httpClient = new System.Net.Http.HttpClient();
         httpClient.Timeout = TimeSpan.FromSeconds(5);
         var response = await httpClient.GetAsync("http://clients3.google.com/generate_204");
         return response.IsSuccessStatusCode;
     }
     catch
     {
         return false;
     }
 }
 }
}
