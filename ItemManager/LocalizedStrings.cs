using System.Globalization;
using System.Resources;

namespace ItemManager
{
 public static class LocalizedStrings
 {
 private static readonly ResourceManager ResourceManager = new ResourceManager("ItemManager.Resources.Strings", typeof(LocalizedStrings).Assembly);

 public static string CategoryTitle => ResourceManager.GetString("CategoryTitle", CultureInfo.CurrentUICulture) ?? "Category";
 public static string CategoryDesc => ResourceManager.GetString("CategoryDesc", CultureInfo.CurrentUICulture) ?? "Select or type a category for this item. Categories organize images into folders.";

 public static string NameTitle => ResourceManager.GetString("NameTitle", CultureInfo.CurrentUICulture) ?? "Name";
 public static string NameDesc => ResourceManager.GetString("NameDesc", CultureInfo.CurrentUICulture) ?? "The item's name. You can scan the image to suggest a name.";

 public static string CompanyTitle => ResourceManager.GetString("CompanyTitle", CultureInfo.CurrentUICulture) ?? "Company";
 public static string CompanyDesc => ResourceManager.GetString("CompanyDesc", CultureInfo.CurrentUICulture) ?? "Optional: manufacturer or company that produced the item.";

 public static string LocationTitle => ResourceManager.GetString("LocationTitle", CultureInfo.CurrentUICulture) ?? "Location";
 public static string LocationDesc => ResourceManager.GetString("LocationDesc", CultureInfo.CurrentUICulture) ?? "Optional: where the item is stored (shelf, room, etc.).";

 public static string DescriptionTitle => ResourceManager.GetString("DescriptionTitle", CultureInfo.CurrentUICulture) ?? "Description";
 public static string DescriptionDesc => ResourceManager.GetString("DescriptionDesc", CultureInfo.CurrentUICulture) ?? "Any additional details about the item (notes, condition, etc.).";

 public static string ValueTitle => ResourceManager.GetString("ValueTitle", CultureInfo.CurrentUICulture) ?? "Value";
 public static string ValueDesc => ResourceManager.GetString("ValueDesc", CultureInfo.CurrentUICulture) ?? "Numeric value or estimated price. Enter as a decimal (e.g.1234.56).";

 public static string ScanTitle => ResourceManager.GetString("ScanTitle", CultureInfo.CurrentUICulture) ?? "Scan Image";
 public static string ScanDesc => ResourceManager.GetString("ScanDesc", CultureInfo.CurrentUICulture) ?? "Scan the current image for text and suggest a name using OCR.";

 public static string SubmitTitle => ResourceManager.GetString("SubmitTitle", CultureInfo.CurrentUICulture) ?? "Submit";
 public static string SubmitDesc => ResourceManager.GetString("SubmitDesc", CultureInfo.CurrentUICulture) ?? "Save the item to the inventory (image will be stored in the category folder and Excel updated).";

 public static string CropHintStart => ResourceManager.GetString("CropHintStart", CultureInfo.CurrentUICulture) ?? "Click and drag on the image to draw a crop area. Release to finish selection. Then click 'Crop Image' to apply or 'Reset Crop' to cancel.";
 public static string CropHintDragging => ResourceManager.GetString("CropHintDragging", CultureInfo.CurrentUICulture) ?? "Release mouse button to finish selection.";
 public static string CropHintReady => ResourceManager.GetString("CropHintReady", CultureInfo.CurrentUICulture) ?? "Selection ready. Click 'Crop Image' to apply or 'Reset Crop' to cancel.";
 public static string CropOverlayText => ResourceManager.GetString("CropOverlayText", CultureInfo.CurrentUICulture) ?? "Crop mode active — press Esc to cancel";
 }
}
