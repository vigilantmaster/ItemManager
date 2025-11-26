# ItemManager

A WPF inventory management application with webcam capture, image cropping, and Excel-based data storage.

## ?? Getting Started

### First Launch

When you first run Item Manager, it will:
1. Create the folder structure: `Pictures\Item manager\`
2. Initialize the `Inventory.xlsx` Excel database
3. Set up the `Images\` folder for storing item photos

### Automatic Migration Detection ??

**If you have existing data with old ID formats (GUID or 3-digit IDs), the app will automatically detect this at startup!**

**What Happens:**
1. **App starts** and loads your inventory
2. **Old format detected** - You'll see a prompt asking if you want to upgrade
3. **You choose:**
   - **Yes** ? Automatic migration begins with progress feedback
   - **No** ? Continue using your current format (you can migrate later manually)
4. **Migration completes** ? Your data is upgraded and the app refreshes

**Migration Prompt Example:**
```
Old ID Format Detected!

Found GUID-based IDs that need conversion.

Would you like to convert your inventory to the new 4-digit sequential ID format?

Benefits:
• Human-readable IDs (0001, 0002, 0003...)
• Better organization and sorting
• Unlimited capacity with automatic expansion

A complete backup will be created before migration.

Migrate now?
[Yes] [No]
```

**What Gets Migrated:**
- **Old Format**: GUIDs (`a1b2c3d4-...`) or 3-digit IDs (`001`, `042`)
- **New Format**: 4-digit sequential (`0001`, `0002`, `0003`...)
- **Files**: All images renamed to match new IDs
- **Backup**: Complete backup created before any changes

**Safety Features:**
- ? Automatic backup with timestamp before migration
- ? Non-destructive - can always restore from backup
- ? Progress window shows migration status
- ? Detailed results summary after completion
- ? Error logging if any issues occur

**Backup Location:**
```
Pictures\Item manager\Backups\Backup_YYYYMMDD_HHMMSS\
??? Inventory.xlsx (original)
??? Images\ (all original images)
```

---

How It Works

File Structure: When you first run the application, it will create a folder `Pictures\Item manager` inside your user profile (e.g., `C:\Users\<you>\Pictures\Item manager`). Inside it the app creates an `Images` folder and the Excel file `Inventory.xlsx`.

## Submit Tab:

### Image Capture

- Use `Start Webcam` to get a live feed from your camera, then click `Take Picture` to capture a frame.
- Or use `Choose Image File` to select a picture from your computer.

### Image Cropping

- After taking a picture or choosing a file, the `Crop Image` button becomes available.
- Click and drag on the image to draw a red dashed rectangle around the area you want to keep.
- Click `Crop Image` to apply the crop.
- Click `Reset Crop` to restore the original image if you want to try again.

### Item Details

- `Category`: An editable dropdown populated from folder names under `Pictures\Item manager\Images`. Select an existing category or type a new one.
- `Name`: **Required** - The item's name.
- `Company`: Optional - The manufacturer or company that made the item.
- `Location`: Optional - Where the item is stored or located.
- `Description`: Optional - Additional details about the item.
- `Value (Price)`: **Required** - Must be a valid decimal number. Automatically formatted as currency in Excel ($1,234.56).

### Currency Formatting ??
**All monetary values are stored and displayed in currency format:**
- Input: You enter `1234.56`
- Excel Storage: Automatically formatted as `$1,234.56`
- Display in Grid: Shows as `$1,234.56`
- Running Total: Displayed as `$12,345.67`
- Consistent formatting across all operations (add, edit, delete, migrate)

### Sequential ID System ??
**Items are automatically assigned sequential IDs:**
- First item: **0001**
- Second item: **0002**
- Tenth item: **0010**
- Hundredth item: **0100**
- Thousandth item: **1000**
- Ten thousandth item: **10000**
- **IDs are human-readable** and easy to reference
- **4-digit format by default** (0001-9999) with **automatic expansion** for larger collections
- The app automatically finds the highest existing ID and increments it
- If you delete items, the sequence continues from the last highest number (gaps are OK)
- **No upper limit** - the system dynamically expands to accommodate any collection size
- Success message shows the assigned ID: "Item successfully saved with ID: 0042"

### Smart Memory Feature ??
**The app remembers your workflow to speed up batch processing:**
- **Last Used Category**: After submitting an item, the category field stays filled with the same category for the next item
- **Camera Auto-Restart**: If you were using the webcam, it automatically restarts after submit so you can immediately take the next picture
- **Camera Selection**: The last camera you selected stays selected between submissions
- **Perfect for batch processing** multiple items in the same category!

When you hit `Submit`, the app validates inputs:

- A sequential ID is automatically assigned (0001, 0002, 0003, etc.) or existing ID is used when editing.
- If the category folder doesn't exist under `Pictures\Item manager\Images`, it is created.
- The image (cropped if you used the crop feature) is saved into the category folder and renamed to the ID number (keeps original extension for file imports; webcam captures are saved as `.jpg`).
- Example image paths: `0001.jpg`, `0002.png`, `0042.jpg`, `1234.jpg`
- `Inventory.xlsx` is updated (or created if missing) with columns: `ID`, `Category`, `Name`, `Company`, `Location`, `Description`, `Value`, `ImagePath`.
- **After submit, the form resets but keeps your category and restarts the webcam if it was running** - ready for the next item!

## View Items Tab:

### Total Value Display ??

- **Running Total** displayed in the top-right corner
- Shows the sum of all item values in your inventory
- Updates automatically when items are added, edited, or deleted
- Formatted as currency (e.g., $12,345.67)
- Bold, accent-colored display for easy visibility

### Grid View with Thumbnails

- The DataGrid displays all items with **thumbnail images** in the first column
- Each row shows: Image thumbnail (70x70), ID, Category, Name, Company, Location, Description, and Value
- Row height is automatically set to 80 pixels to accommodate the thumbnails
- **IDs are displayed as sequential numbers** (0001, 0002, 0003) making items easy to identify

### Image Preview Panel

- **Click on any row** to see a **large preview** of the item's image
- The preview panel appears at the bottom showing:
  - Large image preview (200px wide)
  - Complete item details including the sequential ID
  - Full file path to the image
  - **Edit Item** button - loads the item into the Submit tab for editing
  - **Delete Item** button - permanently removes the item and its image

### Editing Items

1. **Select an item** in the DataGrid to show the preview panel
2. **Click "Edit Item"** button in the preview panel
3. The app switches to the Submit tab with all fields populated
4. The Submit button changes to **"Update Item"**
5. Make your changes (modify fields, crop image, change image, etc.)
6. Click **"Update Item"** to save changes
7. Click **"Cancel Edit"** to discard changes and return to normal mode
8. **Note**: Edit mode does NOT preserve category/camera settings - it's a one-time edit operation
9. **The item's ID remains unchanged** when editing - sequential IDs are permanent

### Deleting Items

1. **Select an item** in the DataGrid to show the preview panel
2. **Click "Delete Item"** button
3. Confirm the deletion in the dialog (shows item name and ID)
4. The item is removed from the Excel file and the image file is deleted from disk
5. **Note**: Deleting an item creates a gap in the sequence, but new items continue from the highest number

### Search Functionality

- The search box at the top filters rows in real time
- Searches across: `ID`, `Category`, `Name`, `Company`, `Location`, and `Description`
- You can search by ID number (e.g., type "0042" or "42" to find item 0042)
- The grid refreshes automatically when you switch to the View tab

## Notes

- The application stores its data under the user `Pictures` folder (`Pictures\Item manager`).
- Existing data saved under the previous location (Documents) will not be migrated automatically.
- The `Inventory.xlsx` format includes `Name`, `Company`, and `Location` columns; older workbooks without these columns may display differently.
- **Old items with 3-digit or GUID IDs**: The app automatically detects old formats at startup and offers to migrate them.
- **Automatic migration detection**: On first launch with old data, you'll be prompted to upgrade to the new format.
- Image cropping is non-destructive until you submit - use `Reset Crop` to undo.

## Features

- ? Webcam capture with live preview
- ? Image file import
- ? Interactive image cropping with visual feedback
- ? **Thumbnail images in the DataGrid**
- ? **Large image preview on row selection**
- ? **Edit existing items** - modify any field or replace/crop image
- ? **Delete items** - remove from inventory with confirmation
- ? **Sequential ID system** - human-readable 4-digit IDs (0001, 0002, 0003...)
- ? **Dynamic ID expansion** - automatically handles collections larger than 9999 items
- ? **Automatic ID assignment** - no manual ID entry needed
- ? **Unlimited capacity** - no upper limit on collection size
- ? **ID-based file naming** - easy to match items to images
- ? **Currency formatting** - all values stored and displayed in proper currency format ($1,234.56)
- ? **Automatic migration detection** - detects old ID formats at startup and offers to upgrade
- ? **Smart migration prompts** - one-time notification with clear benefits explanation
- ? **Automatic backups** - created before every migration
- ? **Backup restoration capability** - can manually restore from backup files if needed
- ? **Running total display** - see the total value of your entire collection at a glance
- ? **Excel file-open protection** - prevents save errors when Excel is open
- ? **Comprehensive error logging** - all errors logged to ErrorLog.txt for troubleshooting
- ? **Smart error handling** - clear messages with restart recommendations
- ? **Data preservation on error** - form data not lost when save fails
- ? **Smart category memory** - remembers last used category
- ? **Automatic webcam restart** - continues where you left off
- ? **Camera selection memory** - keeps your preferred camera selected
- ? **Optimized for batch processing** - perfect for cataloging multiple similar items
- ? Category organization with automatic folder creation
- ? Excel-based inventory tracking
- ? Real-time search across multiple fields (including ID search)
- ? Company and location tracking
- ? Visual item browsing with images
- ? Safe edit cancellation
