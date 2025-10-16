# ItemManager
How It Works
File Structure: When you first run the application, it will create a folder C:\ItemManagerData. Inside, it will create another folder called Images and the Excel file Inventory.xlsx.

## Submit Tab:

You can either Start Webcam to get a live feed or Choose Image File to select a picture from your computer.

The Category box is a ComboBox. You can select an existing category from the dropdown (which is populated by scanning the folder names inside C:\ItemManagerData\Images) or simply type a new one.

When you hit Submit, the app validates the inputs.

It then creates a unique ID (a GUID).

If the category folder doesn't exist, it creates it.

It saves the image into the correct category folder, renaming the image file to the unique ID to prevent filename conflicts.

Finally, it opens Inventory.xlsx, adds a new row with the ID, file path, category, description, and value, and saves the file.

## View Items Tab:

This tab contains a DataGrid that reads and displays all the data from your Inventory.xlsx file.

The search bar at the top will filter the grid in real-time as you type, searching across the ID, Category, and Description fields.

The data is automatically refreshed every time you click on this tab.
