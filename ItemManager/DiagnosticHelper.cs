using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Windows;
using ClosedXML.Excel;

namespace ItemManager
{
    /// <summary>
    /// Helper class to diagnose image path and file name issues
    /// </summary>
    public class DiagnosticHelper
    {
 private readonly string _excelFilePath;
   private readonly string _imagesPath;

        public DiagnosticHelper(string excelFilePath, string imagesPath)
    {
            _excelFilePath = excelFilePath;
     _imagesPath = imagesPath;
 }

        /// <summary>
 /// Generates a diagnostic report showing:
     /// - Items in Excel with their image paths
   /// - Whether those image files exist
        /// - Orphaned image files (files without Excel entries)
      /// - Recommendations for fixing issues
        /// </summary>
        public string GenerateDiagnosticReport()
{
            var report = new StringBuilder();
            report.AppendLine("???????????????????????????????????????");
  report.AppendLine("   IMAGE DIAGNOSTIC REPORT");
            report.AppendLine("???????????????????????????????????????\n");

          if (!File.Exists(_excelFilePath))
            {
          report.AppendLine("? Excel file not found!");
           return report.ToString();
            }

            var excelItems = new List<ExcelImageItem>();
            var allImageFiles = new Dictionary<string, string>(); // filename -> full path

        // 1. Read Excel entries
            using (var workbook = new XLWorkbook(_excelFilePath))
       {
         var worksheet = workbook.Worksheet("Inventory");
       
         report.AppendLine($"?? EXCEL FILE ANALYSIS");
           report.AppendLine($"   Location: {_excelFilePath}");
    report.AppendLine($"   Total rows: {worksheet.RowsUsed().Count() - 1}\n");

    foreach (var row in worksheet.RowsUsed().Skip(1))
    {
        var item = new ExcelImageItem
 {
       RowNumber = row.RowNumber(),
         ID = row.Cell(1).GetString(),
              Category = row.Cell(2).GetString(),
   Name = row.Cell(3).GetString(),
    ImagePath = row.Cell(8).GetString()
      };
         excelItems.Add(item);
   }
        }

     // 2. Scan actual image files
       if (Directory.Exists(_imagesPath))
            {
          report.AppendLine($"?? IMAGE FILES ON DISK");
     report.AppendLine($"   Location: {_imagesPath}\n");

          foreach (var categoryDir in Directory.GetDirectories(_imagesPath))
         {
     string categoryName = Path.GetFileName(categoryDir);
     var files = Directory.GetFiles(categoryDir, "*.*")
             .Where(f => f.EndsWith(".jpg", StringComparison.OrdinalIgnoreCase) ||
     f.EndsWith(".jpeg", StringComparison.OrdinalIgnoreCase) ||
          f.EndsWith(".png", StringComparison.OrdinalIgnoreCase))
  .ToList();

 report.AppendLine($"   ?? Category: {categoryName} ({files.Count} images)");
     
        foreach (var file in files)
        {
   string fileName = Path.GetFileName(file);
     allImageFiles[file] = fileName;
        report.AppendLine($"    • {fileName}");
      }
      report.AppendLine();
            }
  }
      else
            {
    report.AppendLine("? Images directory not found!\n");
}

       // 3. Match Excel entries with files
        report.AppendLine("???????????????????????????????????????");
 report.AppendLine("?? MATCHING ANALYSIS\n");

            int missingFiles = 0;
         int foundFiles = 0;
   int emptyPaths = 0;

        foreach (var item in excelItems)
            {
                if (string.IsNullOrWhiteSpace(item.ImagePath))
                {
 emptyPaths++;
          report.AppendLine($"??  Row {item.RowNumber} (ID: {item.ID}, Name: {item.Name})");
        report.AppendLine($"    Problem: Image path is EMPTY in Excel");
     report.AppendLine();
        }
        else if (!File.Exists(item.ImagePath))
      {
        missingFiles++;
        report.AppendLine($"? Row {item.RowNumber} (ID: {item.ID}, Name: {item.Name})");
   report.AppendLine($"    Excel Path: {item.ImagePath}");
             report.AppendLine($"    Problem: File DOES NOT EXIST");
     
 // Try to find a similar file
      string expectedFileName = $"{item.ID}.jpg";
         string categoryPath = Path.Combine(_imagesPath, item.Category);
       string possiblePath = Path.Combine(categoryPath, expectedFileName);
         
          if (File.Exists(possiblePath))
       {
       report.AppendLine($"    ? Found: {possiblePath}");
                report.AppendLine($"    ?? Suggestion: Update Excel to point to this file");
  }
       report.AppendLine();
      }
      else
     {
foundFiles++;
   allImageFiles.Remove(item.ImagePath); // Remove matched files
        }
     }

    // 4. Find orphaned files
            report.AppendLine("???????????????????????????????????????");
        report.AppendLine("???  ORPHANED FILES (not referenced in Excel)\n");
 
   if (allImageFiles.Count > 0)
            {
      foreach (var orphan in allImageFiles)
            {
   report.AppendLine($"   • {orphan.Value} ({orphan.Key})");
     }
       }
          else
            {
          report.AppendLine("   ? No orphaned files found");
 }
   report.AppendLine();

       // 5. Summary
            report.AppendLine("???????????????????????????????????????");
    report.AppendLine("?? SUMMARY\n");
            report.AppendLine($"   Total Excel entries:  {excelItems.Count}");
        report.AppendLine($"   ? Files found:        {foundFiles}");
            report.AppendLine($"   ? Files missing:      {missingFiles}");
    report.AppendLine($"   ??  Empty paths:       {emptyPaths}");
            report.AppendLine($"   ???  Orphaned files:    {allImageFiles.Count}");
      report.AppendLine();

      // 6. Recommendations
      if (missingFiles > 0 || emptyPaths > 0 || allImageFiles.Count > 0)
            {
                report.AppendLine("???????????????????????????????????????");
              report.AppendLine("?? RECOMMENDATIONS\n");

    if (emptyPaths > 0)
         {
      report.AppendLine("1. Some Excel entries have EMPTY image paths.");
         report.AppendLine("   ? This means images were never saved or paths weren't recorded.");
    report.AppendLine("   ? You may need to re-add these items with images.\n");
      }

      if (missingFiles > 0)
       {
           report.AppendLine("2. Some Excel entries point to files that don't exist.");
      report.AppendLine("   ? This usually happens after migration if paths weren't updated.");
           report.AppendLine("   ? Run 'Fix Image Paths' to automatically repair paths.\n");
    }

      if (allImageFiles.Count > 0)
           {
    report.AppendLine("3. Some image files aren't referenced in Excel.");
      report.AppendLine("   ? These are orphaned files from deleted items or failed migrations.");
         report.AppendLine("   ? You can safely delete these or keep them as backups.\n");
            }
   }
            else
          {
    report.AppendLine("? Everything looks good! All images are properly linked.");
     }

    return report.ToString();
        }

        /// <summary>
   /// Attempts to automatically fix broken image paths in Excel
        /// </summary>
        public FixImagePathsResult FixImagePaths()
        {
        var result = new FixImagePathsResult();

          try
            {
    using (var workbook = new XLWorkbook(_excelFilePath))
      {
      var worksheet = workbook.Worksheet("Inventory");
          bool madeChanges = false;

   foreach (var row in worksheet.RowsUsed().Skip(1))
 {
           string id = row.Cell(1).GetString();
            string category = row.Cell(2).GetString();
        string currentPath = row.Cell(8).GetString();

         // If path is empty or file doesn't exist, try to find the correct file
             if (string.IsNullOrWhiteSpace(currentPath) || !File.Exists(currentPath))
       {
          // Try to find file with ID as filename
  string categoryPath = Path.Combine(_imagesPath, category);
            
                if (Directory.Exists(categoryPath))
          {
          // Try different extensions
 string[] extensions = { ".jpg", ".jpeg", ".png", ".JPG", ".JPEG", ".PNG" };
     
          foreach (string ext in extensions)
      {
      string possiblePath = Path.Combine(categoryPath, $"{id}{ext}");
         
    if (File.Exists(possiblePath))
   {
           row.Cell(8).Value = possiblePath;
           result.PathsFixed++;
            madeChanges = true;
      break;
    }
            }
 }
       }
       }

      if (madeChanges)
            {
         workbook.Save();
   result.Success = true;
            result.Message = $"Successfully fixed {result.PathsFixed} image path(s)!";
   }
     else
    {
        result.Success = true;
    result.Message = "No paths needed fixing.";
   }
       }
  }
 catch (Exception ex)
    {
      result.Success = false;
       result.Message = $"Failed to fix paths: {ex.Message}";
            }

 return result;
        }

        private class ExcelImageItem
    {
   public int RowNumber { get; set; }
            public string ID { get; set; } = string.Empty;
       public string Category { get; set; } = string.Empty;
            public string Name { get; set; } = string.Empty;
       public string ImagePath { get; set; } = string.Empty;
        }
    }

    public class FixImagePathsResult
    {
        public bool Success { get; set; }
        public string Message { get; set; } = string.Empty;
        public int PathsFixed { get; set; }
    }
}
