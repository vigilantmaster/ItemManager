# ?? ID Management Feature

## Overview

The ID Management feature allows you to reorganize inventory item IDs and maintain sequential numbering, especially useful after deleting items.

## Features

### 1. **Reorganize All IDs Sequentially**

This tool renumbers ALL items in your inventory to be sequential (1, 2, 3, 4...), filling any gaps from deleted items.

#### When to Use:
- After deleting multiple items that created gaps in ID sequence
- To standardize ID numbering across your inventory
- To ensure inventory count matches ID sequence
- When you want clean, sequential numbering

#### What It Does:
1. ? Creates automatic backup before making any changes
2. ? Analyzes current inventory and assigns new sequential IDs
3. ? Shows preview of changes before applying
4. ? Renames image files to match new IDs
5. ? Updates Excel database with new IDs and paths
6. ? Maintains all other item data (category, name, company, etc.)

#### How It Works:

**Example Scenario:**
```
Before reorganization:
- ID 0001: Laptop
- ID 0002: Mouse
- ID 0005: Keyboard (IDs 3 and 4 were deleted)
- ID 0008: Monitor (IDs 6 and 7 were deleted)

After reorganization:
- ID 0001: Laptop
- ID 0002: Mouse
- ID 0003: Keyboard (was 0005)
- ID 0004: Monitor (was 0008)
```

#### Process:
1. Click **"?? Reorganize All IDs Sequentially"** button in Tools tab
2. Review the preview showing old ID ? new ID mappings
3. Confirm the changes
4. Wait for the process to complete
5. Review success message and any errors

#### Important Notes:
- ?? **This affects ALL items** - every item will be renumbered based on current order
- ?? Items are numbered in the order they appear in the Excel file
- ?? Automatic backup is created before changes
- ??? Image files are renamed (e.g., `0005.jpg` ? `0003.jpg`)
- ?? Excel paths are updated to reflect new filenames

### 2. **Manual ID Change**

Change a specific item's ID without affecting other items.

#### When to Use:
- Need to change just one item's ID
- Want to assign a specific ID number
- Correcting a single item's ID

#### What It Does:
1. ? Validates that current ID exists
2. ? Validates that new ID doesn't already exist
3. ? Creates backup before making changes
4. ? Renames the item's image file
5. ? Updates Excel with new ID and image path
6. ? Shows confirmation before and after

#### How to Use:
1. Enter the **Current ID** (e.g., `0005`)
2. Enter the **New ID** (e.g., `0003`)
3. Click **"Change Item ID"** button
4. Review confirmation dialog showing:
   - Item name and category
   - Old and new IDs
   - Warning about image file rename
5. Confirm the change
6. Receive success message

#### Important Notes:
- ?? New ID must not already exist in the inventory
- ??? Image file is renamed (e.g., `0005.jpg` ? `0003.jpg`)
- ?? Excel database is updated with new ID and path
- ?? Automatic backup is created
- ? If Excel update fails, image rename is rolled back

## Safety Features

### Automatic Backups
Both operations create timestamped backups:
```
Backups/
  ??? Inventory_BeforeIdReorg_20240115_143022.xlsx
  ??? Inventory_BeforeIdChange_20240115_144530.xlsx
```

### File Locking Check
The tool checks if Excel is open before making changes:
- ? Prevents corruption if file is in use
- ? Prompts user to close Excel before continuing

### Validation
- ? Checks that items exist before changes
- ? Prevents duplicate IDs
- ? Validates file paths and permissions
- ? Shows preview before applying changes

### Error Handling
- ? Detailed error messages
- ? Partial success reporting
- ? Rollback on critical failures
- ? Error logging for troubleshooting

## Technical Details

### File Operations
- **Image Files**: Renamed to match new ID (e.g., `0005.jpg` ? `0003.jpg`)
- **Excel Database**: Updated with new IDs and file paths
- **Directory Structure**: Maintained (images stay in same category folders)

### ID Format
- Default: 4-digit format (0001, 0002, 0003...)
- Automatically expands if inventory exceeds 9999 items
- Maintains leading zeros for consistent sorting

### Process Flow

**Reorganize IDs:**
```
1. Load all items from Excel
2. Assign new sequential IDs
3. Show preview to user
4. Create backup
5. Rename image files (first pass)
6. Update Excel database (second pass)
7. Reload grid to show changes
8. Report results
```

**Manual ID Change:**
```
1. Validate inputs
2. Find item with current ID
3. Check new ID doesn't exist
4. Show confirmation
5. Create backup
6. Rename image file
7. Update Excel database
8. Reload grid
9. Confirm success
```

## User Interface

Located in **Tools** tab, the ID Management section includes:

### Reorganize Section:
- Description of when to use
- List of what it does
- Warning about affecting all items
- Large button: "?? Reorganize All IDs Sequentially"

### Manual Change Section:
- Separated by divider line
- Two input fields: Current ID and New ID
- Button: "Change Item ID"
- Brief instructions

## Common Use Cases

### Scenario 1: After Bulk Deletion
**Problem:** Deleted items 50-75, leaving gaps in ID sequence  
**Solution:** Use "Reorganize All IDs Sequentially"  
**Result:** All remaining items renumbered to fill gaps

### Scenario 2: Fix Single ID
**Problem:** Item has wrong ID (e.g., typo during data entry)  
**Solution:** Use "Manual ID Change" to correct it  
**Result:** Single item updated, others unaffected

### Scenario 3: Merge Inventories
**Problem:** Imported items from another source with conflicting IDs  
**Solution:** Use "Reorganize All IDs Sequentially"  
**Result:** All items renumbered sequentially

## Best Practices

1. **Before Reorganizing:**
   - ? Close Excel if it's open
   - ? Run a manual backup (use "Create Backup ZIP")
   - ? Note any specific ID references you need to update elsewhere

2. **After Reorganizing:**
   - ? Verify items in View tab
   - ? Check image paths are correct
   - ? Update any external references to item IDs

3. **Manual Changes:**
   - ? Use for single items only
   - ? Choose new IDs that won't conflict
   - ? Consider future growth when selecting IDs

4. **Recovery:**
   - ? Backups stored in `Backups/` folder
   - ? Restore from backup if needed
   - ? Check error log for troubleshooting

## Error Messages

### "File In Use"
**Cause:** Excel file is open  
**Solution:** Close Excel and try again

### "ID Already Exists"
**Cause:** Trying to change to an ID that's already in use  
**Solution:** Choose a different new ID

### "Item Not Found"
**Cause:** Current ID doesn't exist in database  
**Solution:** Verify ID spelling/formatting

### "Failed to rename image"
**Cause:** File permission issues or file in use  
**Solution:** Check file permissions, close image viewers

## Code Location

- **Backend Logic:** `ItemManager/MainWindow.IdManagement.cs`
- **UI Definition:** `ItemManager/MainWindow.xaml` (Tools tab)
- **Related Files:** `ItemManager/MainWindow.Data.cs` (Excel operations)

## Version History

- **v1.6.2:** Initial implementation of ID Management feature
  - Reorganize all IDs sequentially
  - Manual single ID change
  - Automatic backups
  - Error handling and validation

## Future Enhancements

Potential improvements for future versions:
- [ ] Batch ID changes (change multiple specific IDs)
- [ ] ID range preservation (reorganize but keep certain ID ranges)
- [ ] Undo last reorganization
- [ ] ID gap analysis tool
- [ ] Export ID mapping report
