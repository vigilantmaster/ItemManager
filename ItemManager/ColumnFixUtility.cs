using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Windows;
using ClosedXML.Excel;

namespace ItemManager
{
    /// <summary>
    /// Utility to fix column order issues in the Excel file.
    /// If data got shifted (Company has Description, Location has Value, etc.),
    /// this will detect and fix it.
    /// </summary>
    public class ColumnFixUtility
    {
        private readonly string _excelFilePath;
        private readonly string _backupPath;

        public ColumnFixUtility(string excelFilePath)
        {
  _excelFilePath = excelFilePath;
            _backupPath = Path.Combine(Path.GetDirectoryName(excelFilePath) ?? "", "Backups");
 }

        /// <summary>
        /// Analyzes the Excel file and reports any column issues
        /// </summary>
  public ColumnAnalysisResult AnalyzeColumns()
        {
var result = new ColumnAnalysisResult();

            try
            {
     using (var workbook = new XLWorkbook(_excelFilePath))
 {
     var worksheet = workbook.Worksheet("Inventory");
             
    // Check headers
             var headers = new Dictionary<int, string>();
       for (int col = 1; col <= 8; col++)
       {
   headers[col] = worksheet.Cell(1, col).GetString();
            }

                    // Expected headers
        var expected = new Dictionary<int, string>
      {
             {1, "ID"},
         {2, "Category"},
                {3, "Name"},
  {4, "Company"},
        {5, "Location"},
          {6, "Description"},
    {7, "Value"},
        {8, "ImagePath"}
          };

       // Compare
                result.HeadersCorrect = headers.SequenceEqual(expected);
     result.ActualHeaders = headers;
   result.ExpectedHeaders = expected;

 // Analyze data patterns to detect shifts
    var dataRows = worksheet.RowsUsed().Skip(1).Take(5).ToList();
      
         foreach (var row in dataRows)
           {
            var sample = new ColumnDataSample
  {
        RowNumber = row.RowNumber(),
            Col1_ID = row.Cell(1).GetString(),
     Col2_Category = row.Cell(2).GetString(),
    Col3_Name = row.Cell(3).GetString(),
           Col4_Company = row.Cell(4).GetString(),
       Col5_Location = row.Cell(5).GetString(),
    Col6_Description = row.Cell(6).GetString(),
   Col7_Value = row.Cell(7).GetString(),
  Col8_ImagePath = row.Cell(8).GetString()
      };

          // Detect patterns that indicate shifts
    // Pattern 1: Company column contains long text (likely Description)
             if (sample.Col4_Company.Length > 50 && sample.Col4_Company.Contains(" "))
           {
    result.SuspectedIssues.Add($"Row {sample.RowNumber}: Company column appears to contain Description");
         }

      // Pattern 2: Location column contains numeric value (likely Value)
       if (decimal.TryParse(sample.Col5_Location, out _) && sample.Col7_Value == string.Empty)
          {
           result.SuspectedIssues.Add($"Row {sample.RowNumber}: Location column appears to contain Value");
      }

   // Pattern 3: Description column contains file path (likely ImagePath)
      if (sample.Col6_Description.Contains("\\") && sample.Col6_Description.Contains("."))
    {
         result.SuspectedIssues.Add($"Row {sample.RowNumber}: Description column appears to contain ImagePath");
          }

   // Pattern 4: Value column is empty but Location has number
    if (string.IsNullOrWhiteSpace(sample.Col7_Value) && decimal.TryParse(sample.Col5_Location, out _))
                 {
       result.SuspectedIssues.Add($"Row {sample.RowNumber}: Value is empty but Location has numeric data");
       }

        result.DataSamples.Add(sample);
               }

    result.Success = true;
     result.TotalRows = worksheet.RowsUsed().Count() - 1; // Exclude header
     }
    }
 catch (Exception ex)
            {
                result.Success = false;
result.ErrorMessage = ex.Message;
  }

            return result;
 }

  /// <summary>
     /// Fixes column shift issues by moving data to correct columns
     /// </summary>
        public ColumnFixResult FixColumnShift()
        {
         var result = new ColumnFixResult();

    try
{
         // Create backup first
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
       
         // Read all data rows first
               var rowsToFix = new List<RowData>();
            
       foreach (var row in worksheet.RowsUsed().Skip(1))
   {
               var data = new RowData
         {
     RowNumber = row.RowNumber(),
        ID = row.Cell(1).GetString(),
             Category = row.Cell(2).GetString(),
          Name = row.Cell(3).GetString(),
          Company = row.Cell(4).GetString(),
        Location = row.Cell(5).GetString(),
                  Description = row.Cell(6).GetString(),
       Value = row.Cell(7).GetString(),
       ImagePath = row.Cell(8).GetString()
           };

                // Detect if this row has shifted data
             bool needsFix = false;

// Check if Company contains description-like content
  if (data.Company.Length > 50 || data.Company.Contains("\n"))
            {
     needsFix = true;
        }

                 // Check if Location contains numeric value
       if (decimal.TryParse(data.Location, out _) && string.IsNullOrWhiteSpace(data.Value))
      {
        needsFix = true;
    }

            // Check if Description contains file path
         if (data.Description.Contains("\\") && data.Description.Contains("."))
      {
         needsFix = true;
       }

        if (needsFix)
             {
      rowsToFix.Add(data);
    }
     }

  // Fix each problematic row
     foreach (var data in rowsToFix)
        {
     try
     {
   var row = worksheet.Row(data.RowNumber);

        // Based on the pattern you described:
                 // Company has Description ? shift right
     // Location has Value ? shift right
 // Description has ImagePath ? shift right

          // Correct assignment:
           // Keep ID, Category, Name as-is
              // Company (col 4) = currently in Company (if not shifted) or empty
   // Location (col 5) = currently in Company (if shifted)
      // Description (col 6) = currently in Location (if shifted)
               // Value (col 7) = currently in Description (if shifted)
    // ImagePath (col 8) = currently in Value (if shifted)

  // Detect shift pattern
        string company = "";
 string location = data.Name; // If data heavily shifted, Location might be Name
        string description = data.Company; // Company ? Description
        string value = data.Location; // Location ? Value
             string imagePath = data.Description; // Description ? ImagePath

          // Try to extract actual location from name or category context
      // This is a guess - adjust based on your actual data pattern
       if (data.Company.Length > 30)
        {
     // Likely: Company slot has Description
        description = data.Company;
       value = data.Location;
              imagePath = data.Description;
            company = ""; // Unknown
  location = ""; // Unknown
        }

          // Write corrected data
        // Keep ID, Category, Name unchanged
           row.Cell(4).Value = company;
              row.Cell(5).Value = location;
       row.Cell(6).Value = description;
        row.Cell(7).Value = value;
            row.Cell(8).Value = imagePath;

        result.RowsFixed++;
   }
        catch (Exception ex)
   {
        result.Errors.Add($"Row {data.RowNumber}: {ex.Message}");
        }
                    }

  // Apply currency format
     worksheet.Column(7).Style.NumberFormat.Format = "$#,##0.00";

         workbook.Save();
     }

    result.Success = true;
    result.Message = $"Fixed {result.RowsFixed} rows.\n\nBackup saved to:\n{result.BackupPath}";
            }
            catch (Exception ex)
{
      result.Success = false;
   result.Message = $"Fix failed: {ex.Message}";
            }

          return result;
        }

        private string? CreateBackup()
        {
  try
   {
    Directory.CreateDirectory(_backupPath);
           string timestamp = DateTime.Now.ToString("yyyyMMdd_HHmmss");
         string backupFile = Path.Combine(_backupPath, $"Inventory_BeforeColumnFix_{timestamp}.xlsx");
    File.Copy(_excelFilePath, backupFile, true);
     return backupFile;
     }
            catch
            {
                return null;
     }
  }
    }

    #region Result Classes

    public class ColumnAnalysisResult
 {
      public bool Success { get; set; }
     public string ErrorMessage { get; set; } = string.Empty;
public bool HeadersCorrect { get; set; }
        public Dictionary<int, string> ExpectedHeaders { get; set; } = new();
    public Dictionary<int, string> ActualHeaders { get; set; } = new();
   public List<string> SuspectedIssues { get; set; } = new();
     public List<ColumnDataSample> DataSamples { get; set; } = new();
        public int TotalRows { get; set; }
    }

    public class ColumnDataSample
    {
  public int RowNumber { get; set; }
        public string Col1_ID { get; set; } = string.Empty;
        public string Col2_Category { get; set; } = string.Empty;
    public string Col3_Name { get; set; } = string.Empty;
      public string Col4_Company { get; set; } = string.Empty;
   public string Col5_Location { get; set; } = string.Empty;
    public string Col6_Description { get; set; } = string.Empty;
        public string Col7_Value { get; set; } = string.Empty;
        public string Col8_ImagePath { get; set; } = string.Empty;
    }

    public class RowData
    {
        public int RowNumber { get; set; }
        public string ID { get; set; } = string.Empty;
        public string Category { get; set; } = string.Empty;
        public string Name { get; set; } = string.Empty;
public string Company { get; set; } = string.Empty;
      public string Location { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
   public string Value { get; set; } = string.Empty;
    public string ImagePath { get; set; } = string.Empty;
    }

    public class ColumnFixResult
    {
        public bool Success { get; set; }
        public string Message { get; set; } = string.Empty;
        public string? BackupPath { get; set; }
        public int RowsFixed { get; set; }
        public List<string> Errors { get; set; } = new();
    }

    #endregion
}
