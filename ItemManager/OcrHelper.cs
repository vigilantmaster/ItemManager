using System;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Media.Imaging;
using Tesseract;

namespace ItemManager
{
    /// <summary>
    /// Helper class for performing Optical Character Recognition (OCR) on images
    /// to extract text, particularly product names.
    /// Uses Tesseract OCR engine.
    /// </summary>
    public class OcrHelper
    {
        private readonly string _tessDataPath;
        private const string TessDataFolder = "tessdata";

        /// <summary>
        /// Initializes a new instance of the OcrHelper class.
        /// </summary>
        public OcrHelper()
        {
            // Try data folder first (Pictures\Item manager\tessdata)
            string dataPath = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.MyPictures),
                "Item manager",
                TessDataFolder);
            
            // Check if tessdata exists in data folder
            if (Directory.Exists(dataPath) && File.Exists(Path.Combine(dataPath, "eng.traineddata")))
            {
                _tessDataPath = dataPath;
            }
            else
            {
                // Fall back to app directory
                _tessDataPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, TessDataFolder);
            }

            // Check if tessdata folder exists, if not, provide guidance
            if (!Directory.Exists(_tessDataPath))
            {
                Directory.CreateDirectory(_tessDataPath);
            }
            
            System.Diagnostics.Debug.WriteLine($"[OCR] Using tessdata path: {_tessDataPath}");
        }

        /// <summary>
        /// Performs OCR on a BitmapSource image and returns the extracted text.
        /// </summary>
        /// <param name="bitmapSource">The image to perform OCR on</param>
        /// <returns>Extracted text from the image</returns>
        public async Task<string> ExtractTextFromImage(BitmapSource bitmapSource)
        {
            if (bitmapSource == null)
            {
                return string.Empty;
            }

            return await Task.Run(() =>
            {
                try
                {
                    // Check if trained data exists
                    string engTrainedData = Path.Combine(_tessDataPath, "eng.traineddata");
                    if (!File.Exists(engTrainedData))
                    {
                        return "[ERROR: Tesseract data not found. Please download eng.traineddata]";
                    }

                    // Convert BitmapSource to byte array
                    byte[] imageBytes = BitmapSourceToBytes(bitmapSource);

                    // Use Tesseract to perform OCR
                    using (var engine = new TesseractEngine(_tessDataPath, "eng", EngineMode.Default))
                    {
                        using (var img = Pix.LoadFromMemory(imageBytes))
                        {
                            using (var page = engine.Process(img))
                            {
                                return page.GetText();
                            }
                        }
                    }
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"OCR Error: {ex.Message}");
                    return $"[ERROR: {ex.Message}]";
                }
            });
        }

        /// <summary>
        /// Converts a BitmapSource to byte array.
        /// </summary>
        private byte[] BitmapSourceToBytes(BitmapSource bitmapSource)
        {
            BitmapEncoder encoder = new PngBitmapEncoder();
            encoder.Frames.Add(BitmapFrame.Create(bitmapSource));

            using (var stream = new MemoryStream())
            {
                encoder.Save(stream);
                return stream.ToArray();
            }
        }

        /// <summary>
        /// Extracts the most likely product name from OCR text.
        /// Uses heuristics to identify the main product name.
        /// </summary>
        /// <param name="ocrText">The full OCR text extracted from the image</param>
        /// <returns>The most likely product name</returns>
        public string ExtractProductName(string ocrText)
        {
            if (string.IsNullOrWhiteSpace(ocrText))
            {
                return string.Empty;
            }

            // Check for error messages
            if (ocrText.StartsWith("[ERROR:"))
            {
                return string.Empty;
            }

            // Split into lines and clean them
            var lines = ocrText.Split(new[] { '\r', '\n', '|' }, StringSplitOptions.RemoveEmptyEntries)
                .Select(l => l.Trim())
                .Where(l => !string.IsNullOrWhiteSpace(l))
                .ToList();

            if (lines.Count == 0)
            {
                return string.Empty;
            }

            // Heuristics for finding the product name:
            // 1. Prefer lines with 2-6 words (typical product names)
            // 2. Avoid lines with only numbers or special characters
            // 3. Prefer lines with capitalized words
            // 4. Prefer longer lines (more descriptive)

            var candidates = lines
                .Where(line => !string.IsNullOrWhiteSpace(line))
                .Where(line => line.Length >= 3) // At least 3 characters
                .Where(line => line.Any(char.IsLetter)) // Contains at least one letter
                .Select(line => new
                {
                    Text = line,
                    WordCount = line.Split(' ', StringSplitOptions.RemoveEmptyEntries).Length,
                    HasUppercase = line.Any(char.IsUpper),
                    Length = line.Length,
                    AlphaRatio = (double)line.Count(char.IsLetter) / line.Length
                })
                .Where(x => x.WordCount >= 1 && x.WordCount <= 8) // 1-8 words
                .Where(x => x.AlphaRatio > 0.3) // At least 30% letters
                .OrderByDescending(x => x.HasUppercase) // Prefer capitalized
                .ThenByDescending(x => x.WordCount >= 2 && x.WordCount <= 5 ? 1 : 0) // Prefer 2-5 words
                .ThenByDescending(x => x.Length) // Prefer longer names
                .ToList();

            if (candidates.Any())
            {
                return candidates.First().Text;
            }

            // Fallback: return the first non-empty line
            return lines.FirstOrDefault() ?? string.Empty;
        }

        /// <summary>
        /// Checks if OCR is available (Tesseract data files are present).
        /// </summary>
        /// <returns>True if OCR is available, false otherwise</returns>
        public static bool IsOcrAvailable()
        {
            try
            {
                // Check data folder first (Pictures\Item manager\tessdata)
                string dataPath = Path.Combine(
                    Environment.GetFolderPath(Environment.SpecialFolder.MyPictures),
                    "Item manager",
                    TessDataFolder);
                string engTrainedDataInData = Path.Combine(dataPath, "eng.traineddata");
                
                if (File.Exists(engTrainedDataInData))
                {
                    return true;
                }
                
                // Fall back to app directory
                string tessDataPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, TessDataFolder);
                string engTrainedData = Path.Combine(tessDataPath, "eng.traineddata");
                return File.Exists(engTrainedData);
            }
            catch
            {
                return false;
            }
        }

        /// <summary>
        /// Gets the path where Tesseract data files should be placed.
        /// Returns the data folder path if it exists, otherwise app directory.
        /// </summary>
        public static string GetTessDataPath()
        {
            // Check data folder first
            string dataPath = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.MyPictures),
                "Item manager",
                TessDataFolder);
            
            if (Directory.Exists(dataPath))
            {
                return dataPath;
            }
            
            // Fall back to app directory
            return Path.Combine(AppDomain.CurrentDomain.BaseDirectory, TessDataFolder);
        }
    }
}
