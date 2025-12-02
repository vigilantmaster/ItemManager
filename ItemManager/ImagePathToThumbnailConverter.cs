using System;
using System.Globalization;
using System.IO;
using System.Windows;
using System.Windows.Data;
using System.Windows.Media.Imaging;
using System.Diagnostics;

namespace ItemManager
{
    public class ImagePathToThumbnailConverter : IValueConverter
    {
        // Desired thumbnail size (matches UI)
        private const int DecodePixel = 70;

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            try
            {
                var path = value as string;
                
                // Debug: Log what we received
                if (string.IsNullOrWhiteSpace(path))
                {
                    Debug.WriteLine("[ImageConverter] ImagePath is null or empty");
                    return DependencyProperty.UnsetValue;
                }

                // Trim any whitespace
                path = path.Trim();
                
                Debug.WriteLine($"[ImageConverter] Attempting to load: {path}");

                if (!File.Exists(path))
                {
                    Debug.WriteLine($"[ImageConverter] File does NOT exist: {path}");
                    return DependencyProperty.UnsetValue;
                }

                var bmp = new BitmapImage();
                bmp.BeginInit();
                bmp.CacheOption = BitmapCacheOption.OnLoad; // release file handle after load
                bmp.DecodePixelWidth = DecodePixel;
                bmp.UriSource = new Uri(path, UriKind.Absolute);
                // Force cache refresh by setting CreateOptions to IgnoreImageCache
                bmp.CreateOptions = BitmapCreateOptions.IgnoreImageCache;
                bmp.EndInit();
                bmp.Freeze();
                
                Debug.WriteLine($"[ImageConverter] Successfully loaded: {path}");
                return bmp;
            }
            catch (Exception ex)
            {
                Debug.WriteLine($"[ImageConverter] ERROR loading image: {ex.Message}");
                Debug.WriteLine($"[ImageConverter] Path was: {value}");
                return DependencyProperty.UnsetValue;
            }
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }
}
