using System;
using System.Globalization;
using System.IO;
using System.Windows.Data;
using System.Windows.Media.Imaging;

namespace ItemManager
{
 public class ImagePathToThumbnailConverter : IValueConverter
 {
 // Desired thumbnail size (matches UI)
 private const int DecodePixel =70;

 public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
 {
 try
 {
 var path = value as string;
 if (string.IsNullOrWhiteSpace(path)) return null;

 if (!File.Exists(path)) return null;

 var bmp = new BitmapImage();
 bmp.BeginInit();
 bmp.CacheOption = BitmapCacheOption.OnLoad; // release file handle after load
 bmp.DecodePixelWidth = DecodePixel;
 bmp.UriSource = new Uri(path);
 bmp.EndInit();
 bmp.Freeze();
 return bmp;
 }
 catch
 {
 return null;
 }
 }

 public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture)
 {
 throw new NotImplementedException();
 }
 }
}
