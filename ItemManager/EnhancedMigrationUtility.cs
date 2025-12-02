using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Windows;
using ClosedXML.Excel;

namespace ItemManager
{
    /// <summary>
    /// Enhanced migration utility that handles cases where:
    /// - Image file names don't match Excel paths
    /// - Excel ImagePath column is empty or incorrect
    /// - Files exist but need to be matched to Excel entries
    /// </summary>
  public class EnhancedMigrationUtility
    {
        private readonly string _excelFilePath;
      private readonly string _imagesPath;
 private readonly string _backupPath;

        public EnhancedMigrationUtility(string excelFilePath, string imagesPath)
        {
          _excelFilePath = excelFilePath;
     _imagesPath = imagesPath;
            _backupPath = Path.Combine(Path.GetDirectoryName(excelFilePath) ?? "", "Backups");
      }

        /// <summary>
     /// Performs a comprehensive migration that:
        /// 1. Converts IDs to 4-digit format
        /// 2. Scans actual image files on disk
        /// 3. Matches files to Excel entries (by category and position)
        /// 4. Renames files to match new IDs
        /// 5. Updates Excel with correct paths
        /// </summary>
        public EnhancedMigrationResult PerformEnhancedMigration()
        {
         var result = new EnhancedMigrationResult();

            try
            {
  // Step 1: Create backup
     result.BackupPath = CreateBackup();
                if (result.BackupPath == null)
    {
        result.Success = false;
         result.Message = "Failed to create backup. Migration aborted.";
       return result;
             }

        // Step 2: Analyze current state
                var analysis = AnalyzeCurrentState();
    result.TotalItems = analysis.ExcelEntries.Count;
      result.FilesFound = analysis.ImageFiles.Count;

     // Step 3: Create migration plan
         var plan = CreateMigrationPlan(analysis);

    // Step 4: Execute migration
ExecuteMigration(plan, result);

        // Step 5: Verify all paths are correct
        int pathsVerified = 0;
        int pathsFixed = 0;
        int pathsMissing = 0;
        
        using (var workbook = new XLWorkbook(_excelFilePath))
        {
            var worksheet = workbook.Worksheet("Inventory");
            bool needsSave = false;
            
            foreach (var row in worksheet.RowsUsed().Skip(1))
            {
                string id = row.Cell(1).GetString();
                string category = row.Cell(2).GetString();
                string currentPath = row.Cell(8).GetString();
                
                pathsVerified++;
                
                // Check if path exists
                if (!string.IsNullOrWhiteSpace(currentPath) && File.Exists(currentPath))
                {
                    continue; // Path is correct
                }
                
                // Try to find the image file
                string categoryPath = Path.Combine(_imagesPath, category);
                if (Directory.Exists(categoryPath))
                {
                    var files = Directory.GetFiles(categoryPath, $"{id}.*")
                        .Where(f => f.EndsWith(".jpg", StringComparison.OrdinalIgnoreCase) ||
                                   f.EndsWith(".jpeg", StringComparison.OrdinalIgnoreCase) ||
                                   f.EndsWith(".png", StringComparison.OrdinalIgnoreCase))
                        .ToList();
                    
                    if (files.Count > 0)
                    {
                        row.Cell(8).Value = files[0];
                        pathsFixed++;
                        needsSave = true;
                    }
                    else
                    {
                        pathsMissing++;
                        result.Errors.Add($"Image not found for ID {id} in category {category}");
                    }
                }
            }
            
            if (needsSave)
            {
                workbook.Save();
            }
        }

           result.Success = true;
          result.Message = $"? Migration complete!\n\n" +
        $"Items processed: {result.ItemsProcessed}\n" +
          $"IDs converted: {result.IDsConverted}\n" +
        $"Files renamed: {result.FilesRenamed}\n" +
        $"Paths updated: {result.PathsUpdated}\n\n" +
        $"?? Path Verification:\n" +
        $"Paths checked: {pathsVerified}\n" +
        $"Paths fixed: {pathsFixed}\n" +
        $"Missing images: {pathsMissing}";
         }
  catch (Exception ex)
     {
             result.Success = false;
      result.Message = $"Migration failed: {ex.Message}";
   result.ErrorDetails = ex.ToString();
        }

         return result;
        }

    /// <summary>
        /// Analyzes the current state of Excel and image files
        /// </summary>
 private MigrationAnalysis AnalyzeCurrentState()
    {
            var analysis = new MigrationAnalysis();

     // Read Excel entries
            using (var workbook = new XLWorkbook(_excelFilePath))
        {
        var worksheet = workbook.Worksheet("Inventory");
    
           foreach (var row in worksheet.RowsUsed().Skip(1))
        {
     var entry = new ExcelEntry
 {
       RowNumber = row.RowNumber(),
            OldID = row.Cell(1).GetString(),
       Category = row.Cell(2).GetString(),
        Name = row.Cell(3).GetString(),
         Company = row.Cell(4).GetString(),
Location = row.Cell(5).GetString(),
         Description = row.Cell(6).GetString(),
   Value = row.Cell(7).GetString(),
       CurrentImagePath = row.Cell(8).GetString()
       };

         analysis.ExcelEntries.Add(entry);
    }
            }

 // Scan actual image files
    if (Directory.Exists(_imagesPath))
       {
            foreach (var categoryDir in Directory.GetDirectories(_imagesPath))
    {
          string category = Path.GetFileName(categoryDir);
  
        var imageFiles = Directory.GetFiles(categoryDir, "*.*")
         .Where(f => f.EndsWith(".jpg", StringComparison.OrdinalIgnoreCase) ||
       f.EndsWith(".jpeg", StringComparison.OrdinalIgnoreCase) ||
       f.EndsWith(".png", StringComparison.OrdinalIgnoreCase))
             .OrderBy(f => f) // Sort for consistent matching
    .ToList();

   foreach (var file in imageFiles)
          {
         analysis.ImageFiles.Add(new ImageFileInfo
           {
   FullPath = file,
      FileName = Path.GetFileName(file),
     Category = category,
        Extension = Path.GetExtension(file)
            });
      }
      }
            }

            return analysis;
        }

        /// <summary>
        /// Creates a migration plan that matches Excel entries with image files
        /// </summary>
        private List<MigrationAction> CreateMigrationPlan(MigrationAnalysis analysis)
    {
      var plan = new List<MigrationAction>();
            int nextID = 1;

        foreach (var entry in analysis.ExcelEntries)
      {
          var action = new MigrationAction
                {
        ExcelEntry = entry,
NewID = nextID.ToString("D4")
   };

    // Determine if ID needs conversion
      action.NeedsIDConversion = !IsAlready4DigitID(entry.OldID);

                // Try to find matching image file
              ImageFileInfo? matchedFile = null;

              // Strategy 1: Match by exact path (if Excel has valid path)
             if (!string.IsNullOrWhiteSpace(entry.CurrentImagePath) && 
        File.Exists(entry.CurrentImagePath))
    {
        matchedFile = analysis.ImageFiles.FirstOrDefault(f => 
      f.FullPath.Equals(entry.CurrentImagePath, StringComparison.OrdinalIgnoreCase));
 }

           // Strategy 2: Match by category and old ID in filename
                if (matchedFile == null && !string.IsNullOrWhiteSpace(entry.OldID))
     {
      matchedFile = analysis.ImageFiles.FirstOrDefault(f =>
  f.Category.Equals(entry.Category, StringComparison.OrdinalIgnoreCase) &&
   f.FileName.Contains(entry.OldID, StringComparison.OrdinalIgnoreCase));
           }

          // Strategy 3: Match by category (take first available in category)
       if (matchedFile == null)
          {
            matchedFile = analysis.ImageFiles
            .Where(f => f.Category.Equals(entry.Category, StringComparison.OrdinalIgnoreCase))
           .Where(f => !plan.Any(p => p.MatchedImageFile?.FullPath == f.FullPath)) // Not already matched
              .FirstOrDefault();
              }

    if (matchedFile != null)
     {
    action.MatchedImageFile = matchedFile;
           
         // Determine new file name and path
      string categoryPath = Path.Combine(_imagesPath, entry.Category);
          Directory.CreateDirectory(categoryPath); // Ensure category folder exists
      
     action.NewImagePath = Path.Combine(categoryPath, $"{action.NewID}{matchedFile.Extension}");
         action.NeedsFileRename = !action.NewImagePath.Equals(matchedFile.FullPath, StringComparison.OrdinalIgnoreCase);
        }
             else
    {
   action.NeedsFileRename = false;
      action.NewImagePath = string.Empty; // No image found
        }

     plan.Add(action);
        nextID++;
            }

      return plan;
        }

        /// <summary>
  /// Executes the migration plan
        /// </summary>
        private void ExecuteMigration(List<MigrationAction> plan, EnhancedMigrationResult result)
        {
    // Phase 1: Rename image files
         foreach (var action in plan.Where(a => a.NeedsFileRename && a.MatchedImageFile != null))
            {
       try
          {
          string oldPath = action.MatchedImageFile!.FullPath;
      string newPath = action.NewImagePath!;

          // If destination exists, delete it first
  if (File.Exists(newPath) && !oldPath.Equals(newPath, StringComparison.OrdinalIgnoreCase))
       {
 File.Delete(newPath);
    }

     // Rename the file
             if (!oldPath.Equals(newPath, StringComparison.OrdinalIgnoreCase))
         {
            File.Move(oldPath, newPath);
          result.FilesRenamed++;
          }

               action.FileRenameSucceeded = true;
  }
      catch (Exception ex)
                {
           action.FileRenameError = ex.Message;
        result.Errors.Add($"Failed to rename {action.MatchedImageFile?.FileName}: {ex.Message}");
        }
  }

       // Phase 2: Update Excel file
            using (var workbook = new XLWorkbook(_excelFilePath))
            {
       var worksheet = workbook.Worksheet("Inventory");

     foreach (var action in plan)
     {
      try
        {
  var row = worksheet.Row(action.ExcelEntry.RowNumber);

    // Update ID if needed
       if (action.NeedsIDConversion)
    {
   row.Cell(1).Value = action.NewID;
                  result.IDsConverted++;
              }

  // Update ImagePath if we have a new path
           if (!string.IsNullOrWhiteSpace(action.NewImagePath))
       {
      string oldPath = row.Cell(8).GetString();
       row.Cell(8).Value = action.NewImagePath;
          
         if (!action.NewImagePath.Equals(oldPath, StringComparison.OrdinalIgnoreCase))
          {
 result.PathsUpdated++;
             }
                 }

            result.ItemsProcessed++;
      }
           catch (Exception ex)
         {
  result.Errors.Add($"Failed to update Excel row {action.ExcelEntry.RowNumber}: {ex.Message}");
 }
            }

// Apply currency formatting to Value column
    worksheet.Column(7).Style.NumberFormat.Format = "$#,##0.00";

             workbook.Save();
}
        }

      private bool IsAlready4DigitID(string id)
        {
     return id.Length == 4 && int.TryParse(id, out _);
    }

        private string? CreateBackup()
        {
        try
    {
              Directory.CreateDirectory(_backupPath);
           string timestamp = DateTime.Now.ToString("yyyyMMdd_HHmmss");
    string backupFolder = Path.Combine(_backupPath, $"Backup_{timestamp}");
     Directory.CreateDirectory(backupFolder);

         // Backup Excel file
                string excelBackup = Path.Combine(backupFolder, "Inventory.xlsx");
       File.Copy(_excelFilePath, excelBackup, true);

  // Backup images directory
      string imagesBackup = Path.Combine(backupFolder, "Images");
    if (Directory.Exists(_imagesPath))
                {
         CopyDirectory(_imagesPath, imagesBackup);
 }

           return backupFolder;
         }
  catch (Exception ex)
     {
       MessageBox.Show($"Backup failed: {ex.Message}", "Backup Error", MessageBoxButton.OK, MessageBoxImage.Error);
       return null;
            }
        }

        private void CopyDirectory(string sourceDir, string destDir)
        {
            Directory.CreateDirectory(destDir);

            foreach (string file in Directory.GetFiles(sourceDir))
            {
string destFile = Path.Combine(destDir, Path.GetFileName(file));
  File.Copy(file, destFile, true);
            }

         foreach (string subDir in Directory.GetDirectories(sourceDir))
        {
string destSubDir = Path.Combine(destDir, Path.GetFileName(subDir));
     CopyDirectory(subDir, destSubDir);
            }
  }
    }

    #region Supporting Classes

    public class MigrationAnalysis
    {
        public List<ExcelEntry> ExcelEntries { get; set; } = new List<ExcelEntry>();
        public List<ImageFileInfo> ImageFiles { get; set; } = new List<ImageFileInfo>();
    }

    public class ExcelEntry
    {
        public int RowNumber { get; set; }
        public string OldID { get; set; } = string.Empty;
        public string Category { get; set; } = string.Empty;
        public string Name { get; set; } = string.Empty;
        public string Company { get; set; } = string.Empty;
   public string Location { get; set; } = string.Empty;
     public string Description { get; set; } = string.Empty;
        public string Value { get; set; } = string.Empty;
     public string CurrentImagePath { get; set; } = string.Empty;
    }

    public class ImageFileInfo
    {
  public string FullPath { get; set; } = string.Empty;
        public string FileName { get; set; } = string.Empty;
        public string Category { get; set; } = string.Empty;
        public string Extension { get; set; } = string.Empty;
    }

    public class MigrationAction
    {
     public ExcelEntry ExcelEntry { get; set; } = null!;
        public string NewID { get; set; } = string.Empty;
        public bool NeedsIDConversion { get; set; }
        
        public ImageFileInfo? MatchedImageFile { get; set; }
        public string? NewImagePath { get; set; }
        public bool NeedsFileRename { get; set; }
        
    public bool FileRenameSucceeded { get; set; }
        public string? FileRenameError { get; set; }
    }

    public class EnhancedMigrationResult
    {
        public bool Success { get; set; }
        public string Message { get; set; } = string.Empty;
        public string? ErrorDetails { get; set; }
        public string? BackupPath { get; set; }

  public int TotalItems { get; set; }
        public int ItemsProcessed { get; set; }
        public int FilesFound { get; set; }
        public int IDsConverted { get; set; }
        public int FilesRenamed { get; set; }
        public int PathsUpdated { get; set; }

        public List<string> Errors { get; set; } = new List<string>();
    }

    #endregion
}
