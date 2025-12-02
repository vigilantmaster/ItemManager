using System;
using System.Globalization;
using System.Windows.Data;
using System.Windows.Media;

namespace ItemManager
{
    /// <summary>
    /// Converts OCR availability boolean to appropriate brush color.
    /// </summary>
    public class AvailabilityToBrushConverter : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            if (value is bool isAvailable)
            {
                return isAvailable 
                    ? new SolidColorBrush(Color.FromRgb(76, 175, 80))  // Green #4CAF50
                    : new SolidColorBrush(Color.FromRgb(244, 67, 54)); // Red #F44336
            }
            
            return new SolidColorBrush(Colors.Gray);
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }
}
