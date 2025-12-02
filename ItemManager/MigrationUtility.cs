using ClosedXML.Excel;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Windows;

namespace ItemManager
{
    /// <summary>
    /// Utility class for migrating old inventory data to the new 4-digit ID format.
    /// Converts GUID or 3-digit IDs to 4-digit sequential IDs (0001, 0002, etc.)
    /// and renames all associated image files.
    /// </summary>
    public class MigrationUtility
    {
        private readonly string _excelFilePath;
        private readonly string _imagesPath;
        private readonly string _backupPath;

  public MigrationUtility(string excelFilePath, string imagesPath)
  {
     _excelFilePath = excelFilePath;
     _imagesPath = imagesPath;
        _backupPath = Path.Combine(Path.GetDirectoryName(excelFilePath) ?? "", "Backups");
      }

        /// <summary>
/// Main migration method that orchestrates the entire conversion process.
     /// Creates backups, converts IDs, renames files, and updates the Excel file.
    /// </summary>
        public MigrationResult MigrateToNewFormat()
    {
    var result = new MigrationResult();

            try
     {
 // 1. Check if migration is needed
     if (!IsMigrationNeeded(out string reason))
                {
          result.Success = true;
           result.Message = $"No migration needed: {reason}";
  result.ItemsConverted = 0;
  return result;
           }

      // 2. Create backup
                result.BackupPath = CreateBackup();
        if (result.BackupPath == null)
    {
result.Success = false;
    result.Message = "Failed to create backup. Migration aborted.";
    return result;
        }

     // 3. Load existing data and create migration map
       var migrationMap = CreateMigrationMap();
if (migrationMap.Count == 0)
       {
     result.Success = true;
               result.Message = "No items to migrate.";
            result.ItemsConverted = 0;
       return result;
          }

          // 4. Rename image files
        int filesRenamed = RenameImageFiles(migrationMap);
         result.FilesRenamed = filesRenamed;

          // 5. Update Excel file with new IDs
                UpdateExcelFile(migrationMap);
      result.ItemsConverted = migrationMap.Count;

      result.Success = true;
           result.Message = $"Migration completed successfully! Converted {result.ItemsConverted} items and renamed {result.FilesRenamed} files.";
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
    /// Checks if migration is needed by examining existing IDs in the database.
 /// Returns true if old ID formats (GUID or 3-digit) are detected.
    /// </summary>
      public bool IsMigrationNeeded(out string reason)
      {
      if (!File.Exists(_excelFilePath))
            {
 reason = "Excel file does not exist.";
       return false;
         }

            using (var workbook = new XLWorkbook(_excelFilePath))
       {
             var worksheet = workbook.Worksheet("Inventory");
     if (worksheet.IsEmpty())
 {
      reason = "Inventory is empty.";
      return false;
         }

                var rows = worksheet.RowsUsed().Skip(1).ToList(); // Skip header
         if (rows.Count == 0)
                {
      reason = "No items in inventory.";
             return false;
}

      // Check if any IDs need conversion
          bool hasGuidIds = false;
    bool has3DigitIds = false;
           bool has4DigitIds = false;

     foreach (var row in rows)
                {
              string id = row.Cell(1).Value.ToString();
      
        // Check for GUID format (contains dashes)
         if (id.Contains("-"))
      {
      hasGuidIds = true;
      }
       // Check for 3-digit format
     else if (id.Length == 3 && int.TryParse(id, out _))
   {
         has3DigitIds = true;
             }
         // Check for 4-digit format
     else if (id.Length == 4 && int.TryParse(id, out _))
{
           has4DigitIds = true;
        }
        }

          if (hasGuidIds || has3DigitIds)
   {
   reason = hasGuidIds 
    ? "Found GUID-based IDs that need conversion." 
   : "Found 3-digit IDs that need conversion to 4-digit format.";
            return true;
         }
     else if (has4DigitIds)
     {
         reason = "All items already use the new 4-digit format.";
             return false;
              }
         else
      {
         reason = "Unable to determine ID format.";
      return false;
    }
       }
  }

        /// <summary>
        /// Creates a backup of the Excel file and images directory.
        /// </summary>
      private string? CreateBackup()
        {
         try
        {
       // Create backup directory with timestamp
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

        /// <summary>
      /// Recursively copies a directory and all its contents.
        /// </summary>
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

        /// <summary>
        /// Creates a mapping of old IDs to new 4-digit sequential IDs.
 /// </summary>
        private Dictionary<string, MigrationItem> CreateMigrationMap()
        {
            var map = new Dictionary<string, MigrationItem>();
     int nextId = 1;

  using (var workbook = new XLWorkbook(_excelFilePath))
         {
     var worksheet = workbook.Worksheet("Inventory");
                int rowNumber = 2; // Start after header

        foreach (var row in worksheet.RowsUsed().Skip(1)) // Skip header
      {
      string oldId = row.Cell(1).Value.ToString();
string imagePath = row.Cell(8).Value.ToString();

        // Only convert if not already 4-digit format
      bool needsConversion = false;
  
        // Check if it's a GUID (contains dashes)
    if (oldId.Contains("-"))
               {
       needsConversion = true;
           }
      // Check if it's 3-digit
 else if (oldId.Length == 3 && int.TryParse(oldId, out _))
           {
   needsConversion = true;
            }
   // Check if it's NOT 4-digit
             else if (!(oldId.Length == 4 && int.TryParse(oldId, out _)))
        {
        needsConversion = true;
       }

if (needsConversion)
     {
 string newId = nextId.ToString("D4"); // Format as 4-digit
    
 map[oldId] = new MigrationItem
       {
      OldId = oldId,
              NewId = newId,
               OldImagePath = imagePath,
    RowNumber = rowNumber
     };
        
  nextId++;
       }

          rowNumber++;
 }
            }

            return map;
        }

        /// <summary>
        /// Renames image files from old IDs to new IDs.
        /// </summary>
        private int RenameImageFiles(Dictionary<string, MigrationItem> migrationMap)
      {
  int filesRenamed = 0;

      foreach (var item in migrationMap.Values)
            {
      if (string.IsNullOrWhiteSpace(item.OldImagePath) || !File.Exists(item.OldImagePath))
    continue;

      try
      {
 // Get file extension and directory
   string extension = Path.GetExtension(item.OldImagePath);
         string directory = Path.GetDirectoryName(item.OldImagePath) ?? "";
            
  // Create new filename with new ID
        string newFileName = $"{item.NewId}{extension}";
     string newImagePath = Path.Combine(directory, newFileName);

         // Only rename if source exists and destination is different
        if (File.Exists(item.OldImagePath) && item.OldImagePath != newImagePath)
   {
    // If destination already exists, delete it first
           if (File.Exists(newImagePath))
        {
   File.Delete(newImagePath);
         }

   File.Move(item.OldImagePath, newImagePath);
         item.NewImagePath = newImagePath;
   filesRenamed++;
  }
      else if (File.Exists(item.OldImagePath))
               {
      // File already has correct name
       item.NewImagePath = item.OldImagePath;
         }
   }
  catch (Exception ex)
     {
         // Log error but continue with other files
        Console.WriteLine($"Failed to rename {item.OldImagePath}: {ex.Message}");
   item.NewImagePath = item.OldImagePath; // Keep old path
         }
            }

            return filesRenamed;
        }

        /// <summary>
  /// Updates the Excel file with new IDs and image paths.
  /// Also ensures Value column has currency formatting.
 /// </summary>
        private void UpdateExcelFile(Dictionary<string, MigrationItem> migrationMap)
        {
          using (var workbook = new XLWorkbook(_excelFilePath))
          {
 var worksheet = workbook.Worksheet("Inventory");

  foreach (var item in migrationMap.Values)
      {
        // Update ID (column 1)
      worksheet.Cell(item.RowNumber, 1).Value = item.NewId;
    
     // Update ImagePath (column 8) if file was renamed
      if (!string.IsNullOrWhiteSpace(item.NewImagePath))
  {
            worksheet.Cell(item.RowNumber, 8).Value = item.NewImagePath;
          }
}

      // Apply currency formatting to Value column (column 7)
  worksheet.Column(7).Style.NumberFormat.Format = "$#,##0.00";

workbook.Save();
    }
        }

        /// <summary>
        /// Restores data from a backup.
        /// </summary>
        public bool RestoreFromBackup(string backupFolder)
 {
            try
        {
  // Restore Excel file
       string excelBackup = Path.Combine(backupFolder, "Inventory.xlsx");
         if (File.Exists(excelBackup))
            {
       File.Copy(excelBackup, _excelFilePath, true);
        }

      // Restore images directory
                string imagesBackup = Path.Combine(backupFolder, "Images");
              if (Directory.Exists(imagesBackup))
         {
          // Delete current images
      if (Directory.Exists(_imagesPath))
      {
  Directory.Delete(_imagesPath, true);
       }
         
          // Copy backup
      CopyDirectory(imagesBackup, _imagesPath);
           }

      return true;
       }
       catch (Exception ex)
            {
        MessageBox.Show($"Restore failed: {ex.Message}", "Restore Error", MessageBoxButton.OK, MessageBoxImage.Error);
        return false;
            }
        }
    }

  /// <summary>
    /// Represents a single item being migrated.
    /// </summary>
    public class MigrationItem
    {
public string OldId { get; set; } = "";
        public string NewId { get; set; } = "";
        public string OldImagePath { get; set; } = "";
public string NewImagePath { get; set; } = "";
        public int RowNumber { get; set; }
    }

    /// <summary>
    /// Result of a migration operation.
    /// </summary>
    public class MigrationResult
    {
 public bool Success { get; set; }
        public string Message { get; set; } = "";
        public int ItemsConverted { get; set; }
   public int FilesRenamed { get; set; }
        public string? BackupPath { get; set; }
     public string? ErrorDetails { get; set; }
    }
}
