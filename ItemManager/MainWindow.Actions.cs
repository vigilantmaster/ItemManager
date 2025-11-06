using Microsoft.Win32;
using System;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media.Imaging;

namespace ItemManager
{
 public partial class MainWindow
 {
 // Holds the path to an image selected from disk. This will be copied into
 // the app's images folder when the user submits the item. When a webcam
 // capture is used instead, this field is cleared.
 private string? _selectedImagePath;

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
 ImgPreview.Source = new BitmapImage(new Uri(_selectedImagePath));
 }
 }

 /// <summary>
 /// Validates the form, saves the selected/captured image into the proper
 /// category folder, and appends a new row to the Inventory.xlsx file. The
 /// method uses a GUID for the item's ID and an extension based on whether
 /// the source was a webcam capture (.jpg) or a copied file (preserve ext).
 /// </summary>
 private void BtnSubmit_Click(object sender, RoutedEventArgs e)
 {
 //1. Validate Input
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

 //2. Prepare Data
 string category = SanitizeFileName(CmbCategory.Text.Trim());
 string categoryPath = Path.Combine(_imagesPath, category);
 Directory.CreateDirectory(categoryPath); // Create folder if it doesn't exist

 string newItemId = Guid.NewGuid().ToString();
 string itemName = TxtName.Text.Trim();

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
 else
 {
 // Should be caught by validation, but good to have
 MessageBox.Show("No valid image source found.", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
 return;
 }

 string newFileName = $"{newItemId}{fileExtension}";
 string destinationPath = Path.Combine(categoryPath, newFileName);

 //3. Save Image
 if (_frozenImage != null)
 {
 // Save the frozen webcam image by encoding it as JPEG
 BitmapSource bmpSource = _frozenImage;
 JpegBitmapEncoder encoder = new JpegBitmapEncoder();
 encoder.Frames.Add(BitmapFrame.Create(bmpSource));
 using (FileStream fs = new FileStream(destinationPath, FileMode.Create))
 {
 encoder.Save(fs);
 }
 }
 else if (_selectedImagePath != null)
 {
 // Copy selected file
 File.Copy(_selectedImagePath, destinationPath, true);
 }

 //4. Save to Excel
 using (var workbook = new ClosedXML.Excel.XLWorkbook(_excelFilePath))
 {
 var worksheet = workbook.Worksheet("Inventory");
 int lastRow = worksheet.LastRowUsed()?.RowNumber() ??1;

 // Column order in workbook: ID, Category, Name, Description, Value, ImagePath
 worksheet.Cell(lastRow +1,1).Value = newItemId;
 worksheet.Cell(lastRow +1,2).Value = CmbCategory.Text.Trim();
 worksheet.Cell(lastRow +1,3).Value = itemName;
 worksheet.Cell(lastRow +1,4).Value = TxtDescription.Text.Trim();
 worksheet.Cell(lastRow +1,5).Value = value;
 worksheet.Cell(lastRow +1,6).Value = destinationPath;

 workbook.Save();
 }

 //5. Reset UI and provide feedback
 MessageBox.Show("Item successfully saved!", "Success", MessageBoxButton.OK, MessageBoxImage.Information);
 ResetForm();
 LoadCategories(); // Refresh category list
 }

 /// <summary>
 /// Resets the input form to its default state so the user may enter another item.
 /// Stops the webcam if it was running and clears all preview and text fields.
 /// </summary>
 private void ResetForm()
 {
 ImgPreview.Source = null;
 CmbCategory.Text = "";
 TxtName.Text = "";
 TxtDescription.Text = "";
 TxtValue.Text = "";
 _selectedImagePath = null;

 // Clear frozen image fields
 _frozenImage = null;
 _isImageFrozen = false;

 StopWebcam();
 }

 /// <summary>
 /// Filters the ItemsDataGrid using a DataView.RowFilter expression based on
 /// the search text. Matches against ID, Category, Name, and Description columns.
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
 // Creates a filter query like: "Category LIKE '%search%' OR Description LIKE '%search%'"
 dataView.RowFilter = $"ID LIKE '%{filter}%' OR Category LIKE '%{filter}%' OR Name LIKE '%{filter}%' OR Description LIKE '%{filter}%';";
 }
 }
 }

 /// <summary>
 /// When the View tab receives focus, reload the grid data to ensure the
 /// most recent inventory rows are displayed (for example after submitting
 /// a new item).
 /// </summary>
 private void ViewTab_GotFocus(object sender, RoutedEventArgs e)
 {
 LoadItemsToGrid();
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
 }
}
