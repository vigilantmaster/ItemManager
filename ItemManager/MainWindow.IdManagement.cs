using ClosedXML.Excel;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Windows;

namespace ItemManager
{
    public partial class MainWindow
    {
        /// <summary>
        /// Reorganizes all item IDs to be sequential (1, 2, 3, 4...), 
        /// renaming image files and updating Excel accordingly.
        /// </summary>
        private void BtnReorganizeIds_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                // Check if Excel file is available
                if (!IsExcelFileAvailable(out string errorReason))
                {
                    MessageBox.Show(
                        $"Cannot reorganize IDs because the Excel file is currently in use.\n\n{errorReason}\n\nPlease close Excel and try again.",
                        "File In Use",
                        MessageBoxButton.OK,
                        MessageBoxImage.Warning);
                    return;
                }

                if (!File.Exists(_excelFilePath))
                {
                    MessageBox.Show("No inventory data found. Please add items first.", "No Data", MessageBoxButton.OK, MessageBoxImage.Information);
                    return;
                }

                // Load current items and show preview
                var items = new List<(string currentId, string newId, string category, string name, string imagePath)>();
                
                using (var workbook = new XLWorkbook(_excelFilePath))
                {
                    var worksheet = workbook.Worksheet("Inventory");
                    if (worksheet.IsEmpty())
                    {
                        MessageBox.Show("No items found in inventory.", "No Data", MessageBoxButton.OK, MessageBoxImage.Information);
                        return;
                    }

                    int newId = 1;
                    foreach (var row in worksheet.RowsUsed().Skip(1))
                    {
                        string currentId = row.Cell(1).GetString();
                        string category = row.Cell(2).GetString();
                        string name = row.Cell(3).GetString();
                        string imagePath = row.Cell(8).GetString().Trim();
                        
                        int digits = Math.Max(4, items.Count.ToString().Length + 1);
                        string formattedNewId = newId.ToString($"D{digits}");
                        
                        items.Add((currentId, formattedNewId, category, name, imagePath));
                        newId++;
                    }
                }

                if (items.Count == 0)
                {
                    MessageBox.Show("No items found to reorganize.", "No Data", MessageBoxButton.OK, MessageBoxImage.Information);
                    return;
                }

                // Show preview
                string preview = "This will reorganize IDs as follows:\n\n";
                int previewCount = Math.Min(10, items.Count);
                for (int i = 0; i < previewCount; i++)
                {
                    var item = items[i];
                    preview += $"{item.currentId} ? {item.newId}: {item.name}\n";
                }
                
                if (items.Count > previewCount)
                {
                    preview += $"\n...and {items.Count - previewCount} more items.";
                }
                
                preview += $"\n\nTotal items: {items.Count}";
                preview += "\n\n?? WARNING: This will rename ALL items and their image files!";
                preview += "\nA backup will be created automatically.";
                preview += "\n\nDo you want to proceed?";

                var result = MessageBox.Show(preview, "Confirm ID Reorganization", MessageBoxButton.YesNo, MessageBoxImage.Warning);
                if (result != MessageBoxResult.Yes)
                {
                    return;
                }

                // Create backup
                try
                {
                    string backupDir = Path.Combine(Path.GetDirectoryName(_excelFilePath)!, "Backups");
                    Directory.CreateDirectory(backupDir);
                    
                    string timestamp = DateTime.Now.ToString("yyyyMMdd_HHmmss");
                    string backupPath = Path.Combine(backupDir, $"Inventory_BeforeIdReorg_{timestamp}.xlsx");
                    File.Copy(_excelFilePath, backupPath, true);
                    
                    System.Diagnostics.Debug.WriteLine($"[IdReorganize] Backup created: {backupPath}");
                }
                catch (Exception backupEx)
                {
                    var continueResult = MessageBox.Show(
                        $"Warning: Could not create backup:\n{backupEx.Message}\n\nDo you still want to continue?",
                        "Backup Failed",
                        MessageBoxButton.YesNo,
                        MessageBoxImage.Warning);
                    
                    if (continueResult != MessageBoxResult.Yes)
                    {
                        return;
                    }
                }

                // Perform reorganization
                int successCount = 0;
                int errorCount = 0;
                string errors = "";

                // First pass: Rename image files
                foreach (var item in items)
                {
                    if (item.currentId == item.newId)
                    {
                        successCount++;
                        continue; // Already has correct ID
                    }

                    try
                    {
                        if (!string.IsNullOrEmpty(item.imagePath) && File.Exists(item.imagePath))
                        {
                            string directory = Path.GetDirectoryName(item.imagePath)!;
                            string extension = Path.GetExtension(item.imagePath);
                            string newFileName = $"{item.newId}{extension}";
                            string newPath = Path.Combine(directory, newFileName);

                            // Handle case where target file already exists
                            if (File.Exists(newPath) && newPath != item.imagePath)
                            {
                                // Move existing file to temp name first
                                string tempPath = Path.Combine(directory, $"temp_{Guid.NewGuid()}{extension}");
                                File.Move(newPath, tempPath);
                            }

                            File.Move(item.imagePath, newPath);
                            System.Diagnostics.Debug.WriteLine($"[IdReorganize] Renamed: {item.imagePath} ? {newPath}");
                        }
                    }
                    catch (Exception fileEx)
                    {
                        errorCount++;
                        errors += $"\nFailed to rename image for ID {item.currentId}: {fileEx.Message}";
                        System.Diagnostics.Debug.WriteLine($"[IdReorganize] Error renaming file: {fileEx}");
                    }
                }

                // Second pass: Update Excel
                try
                {
                    using (var workbook = new XLWorkbook(_excelFilePath))
                    {
                        var worksheet = workbook.Worksheet("Inventory");
                        int rowIndex = 2; // Start from row 2 (skip header)

                        foreach (var item in items)
                        {
                            var row = worksheet.Row(rowIndex);
                            
                            // Update ID
                            row.Cell(1).Value = item.newId;
                            
                            // Update image path if exists
                            if (!string.IsNullOrEmpty(item.imagePath))
                            {
                                string directory = Path.GetDirectoryName(item.imagePath)!;
                                string extension = Path.GetExtension(item.imagePath);
                                string newPath = Path.Combine(directory, $"{item.newId}{extension}");
                                row.Cell(8).Value = newPath;
                            }
                            
                            rowIndex++;
                            successCount++;
                        }

                        // Apply currency format to Value column
                        ApplyCurrencyFormatToValueColumn(worksheet);
                        
                        workbook.Save();
                    }
                }
                catch (Exception excelEx)
                {
                    MessageBox.Show(
                        $"Error updating Excel file:\n{excelEx.Message}\n\nSome changes may have been partially applied. Check your backup.",
                        "Error",
                        MessageBoxButton.OK,
                        MessageBoxImage.Error);
                    LogError("ID reorganization Excel update failed", excelEx);
                    return;
                }

                // Reload grid
                LoadItemsToGrid();

                // Show results
                string message = $"ID reorganization complete!\n\n";
                message += $"? Successfully reorganized {successCount} items\n";
                
                if (errorCount > 0)
                {
                    message += $"\n?? {errorCount} errors occurred:\n{errors}";
                }
                
                message += $"\n\nBackup saved in: {Path.Combine(Path.GetDirectoryName(_excelFilePath)!, "Backups")}";

                MessageBox.Show(message, "Reorganization Complete", MessageBoxButton.OK, 
                    errorCount > 0 ? MessageBoxImage.Warning : MessageBoxImage.Information);
            }
            catch (Exception ex)
            {
                LogError("ID reorganization failed", ex);
                MessageBox.Show(
                    $"Error during ID reorganization:\n{ex.Message}\n\nPlease check the error log for details.",
                    "Error",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);
            }
        }

        /// <summary>
        /// Changes a specific item's ID, renaming its image file and updating Excel.
        /// </summary>
        private void BtnChangeId_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                string currentId = TxtCurrentId.Text?.Trim() ?? "";
                string newId = TxtNewId.Text?.Trim() ?? "";

                if (string.IsNullOrEmpty(currentId) || string.IsNullOrEmpty(newId))
                {
                    MessageBox.Show("Please enter both current ID and new ID.", "Missing Information", MessageBoxButton.OK, MessageBoxImage.Warning);
                    return;
                }

                if (currentId == newId)
                {
                    MessageBox.Show("Current ID and new ID are the same. No changes needed.", "Same ID", MessageBoxButton.OK, MessageBoxImage.Information);
                    return;
                }

                // Check if Excel file is available
                if (!IsExcelFileAvailable(out string errorReason))
                {
                    MessageBox.Show(
                        $"Cannot change ID because the Excel file is currently in use.\n\n{errorReason}\n\nPlease close Excel and try again.",
                        "File In Use",
                        MessageBoxButton.OK,
                        MessageBoxImage.Warning);
                    return;
                }

                if (!File.Exists(_excelFilePath))
                {
                    MessageBox.Show("No inventory data found.", "No Data", MessageBoxButton.OK, MessageBoxImage.Information);
                    return;
                }

                // Find the item with current ID
                string itemName = "";
                string category = "";
                string imagePath = "";
                bool found = false;
                bool newIdExists = false;

                using (var workbook = new XLWorkbook(_excelFilePath))
                {
                    var worksheet = workbook.Worksheet("Inventory");
                    
                    foreach (var row in worksheet.RowsUsed().Skip(1))
                    {
                        string id = row.Cell(1).GetString();
                        
                        if (id == currentId)
                        {
                            found = true;
                            category = row.Cell(2).GetString();
                            itemName = row.Cell(3).GetString();
                            imagePath = row.Cell(8).GetString().Trim();
                        }
                        
                        if (id == newId)
                        {
                            newIdExists = true;
                        }
                    }
                }

                if (!found)
                {
                    MessageBox.Show($"No item found with ID '{currentId}'.", "Item Not Found", MessageBoxButton.OK, MessageBoxImage.Warning);
                    return;
                }

                if (newIdExists)
                {
                    MessageBox.Show($"An item with ID '{newId}' already exists. Please choose a different ID.", "ID Already Exists", MessageBoxButton.OK, MessageBoxImage.Warning);
                    return;
                }

                // Confirm change
                var result = MessageBox.Show(
                    $"Change ID for item:\n\n" +
                    $"Name: {itemName}\n" +
                    $"Category: {category}\n\n" +
                    $"From: {currentId}\n" +
                    $"To: {newId}\n\n" +
                    $"This will also rename the image file.\n\n" +
                    $"Do you want to proceed?",
                    "Confirm ID Change",
                    MessageBoxButton.YesNo,
                    MessageBoxImage.Question);

                if (result != MessageBoxResult.Yes)
                {
                    return;
                }

                // Create backup
                try
                {
                    string backupDir = Path.Combine(Path.GetDirectoryName(_excelFilePath)!, "Backups");
                    Directory.CreateDirectory(backupDir);
                    
                    string timestamp = DateTime.Now.ToString("yyyyMMdd_HHmmss");
                    string backupPath = Path.Combine(backupDir, $"Inventory_BeforeIdChange_{timestamp}.xlsx");
                    File.Copy(_excelFilePath, backupPath, true);
                }
                catch (Exception backupEx)
                {
                    LogError("Backup creation failed during ID change", backupEx);
                    // Continue anyway, but log the error
                }

                // Rename image file
                string newImagePath = imagePath;
                if (!string.IsNullOrEmpty(imagePath) && File.Exists(imagePath))
                {
                    try
                    {
                        string directory = Path.GetDirectoryName(imagePath)!;
                        string extension = Path.GetExtension(imagePath);
                        newImagePath = Path.Combine(directory, $"{newId}{extension}");
                        
                        if (File.Exists(newImagePath))
                        {
                            MessageBox.Show(
                                $"Cannot rename image file because '{newImagePath}' already exists.",
                                "File Exists",
                                MessageBoxButton.OK,
                                MessageBoxImage.Error);
                            return;
                        }
                        
                        File.Move(imagePath, newImagePath);
                        System.Diagnostics.Debug.WriteLine($"[ChangeId] Renamed image: {imagePath} ? {newImagePath}");
                    }
                    catch (Exception fileEx)
                    {
                        MessageBox.Show(
                            $"Error renaming image file:\n{fileEx.Message}\n\nID change cancelled.",
                            "Error",
                            MessageBoxButton.OK,
                            MessageBoxImage.Error);
                        LogError("Image file rename failed during ID change", fileEx);
                        return;
                    }
                }

                // Update Excel
                try
                {
                    using (var workbook = new XLWorkbook(_excelFilePath))
                    {
                        var worksheet = workbook.Worksheet("Inventory");
                        
                        foreach (var row in worksheet.RowsUsed().Skip(1))
                        {
                            if (row.Cell(1).GetString() == currentId)
                            {
                                row.Cell(1).Value = newId;
                                
                                if (!string.IsNullOrEmpty(newImagePath))
                                {
                                    row.Cell(8).Value = newImagePath;
                                }
                                
                                break;
                            }
                        }
                        
                        ApplyCurrencyFormatToValueColumn(worksheet);
                        workbook.Save();
                    }
                }
                catch (Exception excelEx)
                {
                    // Try to rollback image rename
                    if (!string.IsNullOrEmpty(newImagePath) && File.Exists(newImagePath))
                    {
                        try
                        {
                            File.Move(newImagePath, imagePath);
                        }
                        catch { }
                    }
                    
                    MessageBox.Show(
                        $"Error updating Excel file:\n{excelEx.Message}\n\nID change cancelled.",
                        "Error",
                        MessageBoxButton.OK,
                        MessageBoxImage.Error);
                    LogError("Excel update failed during ID change", excelEx);
                    return;
                }

                // Reload grid
                LoadItemsToGrid();

                // Clear input fields
                TxtCurrentId.Text = "";
                TxtNewId.Text = "";

                MessageBox.Show(
                    $"ID successfully changed from '{currentId}' to '{newId}'!",
                    "Success",
                    MessageBoxButton.OK,
                    MessageBoxImage.Information);
            }
            catch (Exception ex)
            {
                LogError("ID change failed", ex);
                MessageBox.Show(
                    $"Error changing ID:\n{ex.Message}",
                    "Error",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);
            }
        }
    }
}
