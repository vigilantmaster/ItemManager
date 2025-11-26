using System;
using System.IO;
using System.Threading.Tasks;
using System.Windows.Media.Imaging;
using Tesseract;

namespace ItemManager
{
    /// <summary>
    /// OCR client for Tesseract (offline, traditional OCR).
    /// </summary>
    public class TesseractOcrClient : IOcrClient
    {
        private readonly string _tessDataPath;
        private const string TessDataFolder = "tessdata";

        /// <summary>
        /// Initializes a new instance of TesseractOcrClient.
        /// </summary>
        public TesseractOcrClient()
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

            // Create directory if it doesn't exist
            if (!Directory.Exists(_tessDataPath))
            {
                Directory.CreateDirectory(_tessDataPath);
            }

            System.Diagnostics.Debug.WriteLine($"[Tesseract] Using tessdata path: {_tessDataPath}");
        }

        /// <summary>
        /// Gets the provider name.
        /// </summary>
        public string ProviderName => "Tesseract (Offline)";

        /// <summary>
        /// Checks if Tesseract OCR is available.
        /// </summary>
        /// <returns>True if available</returns>
        public static bool IsAvailable()
        {
            try
            {
                // Check data folder first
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

        /// <summary>
        /// Extracts text from an image using Tesseract OCR.
        /// </summary>
        /// <param name="bitmapSource">The image to extract text from</param>
        /// <returns>Extracted text from the image</returns>
        public async Task<string> ExtractTextFromImageAsync(BitmapSource bitmapSource)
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
                                string text = page.GetText();
                                System.Diagnostics.Debug.WriteLine($"[Tesseract] Extracted {text?.Length ?? 0} characters");
                                return text ?? string.Empty;
                            }
                        }
                    }
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"[Tesseract] Error: {ex.Message}");
                    return $"[ERROR: {ex.Message}]";
                }
            });
        }

        /// <summary>
        /// Tests if Tesseract OCR is working correctly.
        /// </summary>
        /// <returns>Success status and message</returns>
        public async Task<(bool Success, string Message)> TestConnectionAsync()
        {
            return await Task.Run(() =>
            {
                try
                {
                    if (!IsAvailable())
                    {
                        return (false, "Tesseract is not available.\n\n" +
                                     "The eng.traineddata file is missing.\n\n" +
                                     $"Expected location:\n{GetTessDataPath()}");
                    }

                    // Try to initialize the engine
                    try
                    {
                        using (var engine = new TesseractEngine(_tessDataPath, "eng", EngineMode.Default))
                        {
                            return (true, "? Tesseract is working correctly!\n\n" +
                                        "The eng.traineddata file is present and accessible.\n\n" +
                                        "You can use Tesseract for offline OCR.");
                        }
                    }
                    catch (Exception ex)
                    {
                        return (false, $"Tesseract engine failed to initialize:\n\n{ex.Message}");
                    }
                }
                catch (Exception ex)
                {
                    return (false, $"Test failed: {ex.Message}");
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

            using (var stream = new System.IO.MemoryStream())
            {
                encoder.Save(stream);
                return stream.ToArray();
            }
        }
    }
}
