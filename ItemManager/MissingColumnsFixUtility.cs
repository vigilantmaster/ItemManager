using System;
using System.IO;
using System.Linq;
using System.Windows;
using ClosedXML.Excel;

namespace ItemManager
{
    /// <summary>
    /// Utility to fix Excel files that are missing Company and Location columns.
    /// Inserts the missing columns and shifts data to correct positions.
    /// </summary>
    public class MissingColumnsFixUtility
    {
        private readonly string _excelFilePath;
        private readonly string _backupPath;

     public MissingColumnsFixUtility(string excelFilePath)
    {
  _excelFilePath = excelFilePath;
     _backupPath = Path.Combine(Path.GetDirectoryName(excelFilePath) ?? "", "Backups");
    }

        /// <summary>
      /// Fixes Excel file by inserting missing Company (col 4) and Location (col 5) columns.
        /// Current structure: ID, Category, Name, Description, Value, ImagePath
/// Target structure:   ID, Category, Name, Company, Location, Description, Value, ImagePath
        /// </summary>
        public FixResult FixMissingColumns()
        {
var result = new FixResult();

      try
            {
            // Create backup
     result.BackupPath = CreateBackup();
       if (result.BackupPath == null)
        {
        result.Success = false;
    result.Message = "Failed to create backup. Fix aborted.";
    return result;
       }

     using (var workbook = new XLWorkbook(_excelFilePath))
              {
      var worksheet = workbook.Worksheet("Inventory");

                // Check current structure
var col1 = worksheet.Cell(1, 1).GetString();
     var col2 = worksheet.Cell(1, 2).GetString();
      var col3 = worksheet.Cell(1, 3).GetString();
 var col4 = worksheet.Cell(1, 4).GetString();
         var col5 = worksheet.Cell(1, 5).GetString();
    var col6 = worksheet.Cell(1, 6).GetString();

                  // Verify this is the problem we think it is
        if (col4 == "Description" && col5 == "Value" && col6 == "ImagePath")
  {
      // Insert two columns after Name (after column 3)
    worksheet.Column(4).InsertColumnsBefore(2);

    // Update headers
               worksheet.Cell(1, 1).Value = "ID";
      worksheet.Cell(1, 2).Value = "Category";
         worksheet.Cell(1, 3).Value = "Name";
   worksheet.Cell(1, 4).Value = "Company";      // New column
        worksheet.Cell(1, 5).Value = "Location";     // New column
          worksheet.Cell(1, 6).Value = "Description";  // Shifted from col 4
         worksheet.Cell(1, 7).Value = "Value";        // Shifted from col 5
     worksheet.Cell(1, 8).Value = "ImagePath";    // Shifted from col 6

         // Format header row
          var headerRange = worksheet.Range("A1:H1");
         headerRange.Style.Font.Bold = true;
     headerRange.Style.Fill.BackgroundColor = XLColor.LightGray;

       // Apply currency formatting to Value column (now column 7)
     worksheet.Column(7).Style.NumberFormat.Format = "$#,##0.00";

        // Count rows fixed
    result.RowsFixed = worksheet.RowsUsed().Count() - 1; // Exclude header

           workbook.Save();

                  result.Success = true;
         result.Message = $"? Successfully fixed Excel structure!\n\n" +
 $"Added missing columns:\n" +
   $"  • Company (column 4)\n" +
            $"  • Location (column 5)\n\n" +
         $"Shifted existing data:\n" +
     $"  • Description: col 4 ? col 6\n" +
       $"  • Value: col 5 ? col 7\n" +
            $"  • ImagePath: col 6 ? col 8\n\n" +
           $"Rows processed: {result.RowsFixed}\n\n" +
       $"?? Backup saved to:\n{result.BackupPath}\n\n" +
       $"Note: Company and Location will be empty for existing items.\n" +
              $"You can edit items to fill in these values.";
       }
    else if (col4 == "Company" && col5 == "Location")
        {
         result.Success = true;
     result.Message = "? Excel structure is already correct!\n\n" +
   "All 8 columns are present:\n" +
    "ID, Category, Name, Company, Location, Description, Value, ImagePath";
  }
         else
        {
             result.Success = false;
            result.Message = $"?? Unexpected Excel structure!\n\n" +
       $"Current columns:\n" +
    $"  Col 1: {col1}\n" +
  $"  Col 2: {col2}\n" +
 $"  Col 3: {col3}\n" +
                $"  Col 4: {col4}\n" +
       $"  Col 5: {col5}\n" +
 $"  Col 6: {col6}\n\n" +
        $"Please check the Raw Excel viewer for more details.";
        }
}
        }
          catch (Exception ex)
            {
  result.Success = false;
        result.Message = $"? Fix failed: {ex.Message}";
        }

            return result;
        }

        private string? CreateBackup()
        {
         try
       {
 Directory.CreateDirectory(_backupPath);
      string timestamp = DateTime.Now.ToString("yyyyMMdd_HHmmss");
       string backupFile = Path.Combine(_backupPath, $"Inventory_BeforeMissingColumnsFix_{timestamp}.xlsx");
      File.Copy(_excelFilePath, backupFile, true);
          return backupFile;
    }
 catch
{
          return null;
            }
        }
    }

    public class FixResult
    {
        public bool Success { get; set; }
        public string Message { get; set; } = string.Empty;
      public string? BackupPath { get; set; }
        public int RowsFixed { get; set; }
    }
}
