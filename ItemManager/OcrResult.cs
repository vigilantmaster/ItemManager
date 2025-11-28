using System.Collections.Generic;
using System.Windows;

namespace ItemManager
{
    public class OcrDetection
    {
        public Rect Bounds { get; set; }
        public string Text { get; set; } = string.Empty;
        public double Confidence { get; set; }
    }

    public class OcrResult
    {
        public List<OcrDetection> Detections { get; set; } = new List<OcrDetection>();
        public string CombinedText { get; set; } = string.Empty;
        public bool HasError => CombinedText.StartsWith("[ERROR:");
        public string RawOutput { get; set; } = string.Empty; // Entire stdout for diagnostics
    }
}
