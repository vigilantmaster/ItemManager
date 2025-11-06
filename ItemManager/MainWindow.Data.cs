using ClosedXML.Excel;
using System.Data;
using System.IO;
using System.Linq;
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

 /// <summary>
 /// Ensures the Inventory.xlsx workbook exists and initializes a header row
 /// when the file is missing. Uses ClosedXML to create a simple tabular
 /// worksheet with columns: ID, Category, Name, Description, Value, ImagePath.
 /// </summary>
 private void InitializeExcelFile()
 {
 // Ensure base directories exist (creates parents as needed)
 Directory.CreateDirectory(_baseDataPath);
 Directory.CreateDirectory(_imagesPath);

 if (!File.Exists(_excelFilePath))
 {
 using (var workbook = new XLWorkbook())
 {
 var worksheet = workbook.Worksheets.Add("Inventory");
 // Column order aligned with the DataGrid and UI: ID, Category, Name, Description, Value, ImagePath
 worksheet.Cell(1,1).Value = "ID";
 worksheet.Cell(1,2).Value = "Category";
 worksheet.Cell(1,3).Value = "Name";
 worksheet.Cell(1,4).Value = "Description";
 worksheet.Cell(1,5).Value = "Value";
 worksheet.Cell(1,6).Value = "ImagePath";

 var headerRange = worksheet.Range("A1:F1");
 headerRange.Style.Font.Bold = true;
 headerRange.Style.Fill.BackgroundColor = XLColor.LightGray;

 workbook.SaveAs(_excelFilePath);
 }
 }
 }

 /// <summary>
 /// Loads inventory rows from the Excel file into a DataTable and binds it
 /// to the ItemsDataGrid. The method skips the header row and converts the
 /// remaining rows into DataTable rows for easy DataGrid consumption.
 /// </summary>
 private void LoadItemsToGrid()
 {
 if (!File.Exists(_excelFilePath)) return;

 DataTable dt = new DataTable();
 using (var workbook = new XLWorkbook(_excelFilePath))
 {
 var worksheet = workbook.Worksheet("Inventory");
 if (worksheet.IsEmpty()) return;

 var firstRow = worksheet.FirstRowUsed();
 foreach (var cell in firstRow.Cells())
 {
 dt.Columns.Add(cell.Value.ToString());
 }

 foreach (var row in worksheet.RowsUsed().Skip(1)) // Skip header row
 {
 var dataRow = dt.NewRow();
 for (int i =0; i < dt.Columns.Count; i++)
 {
 dataRow[i] = row.Cell(i +1).Value;
 }
 dt.Rows.Add(dataRow);
 }
 }
 ItemsDataGrid.ItemsSource = dt.DefaultView;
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
}
