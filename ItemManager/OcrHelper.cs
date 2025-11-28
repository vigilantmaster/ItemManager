using System;
using System;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Media.Imaging;

namespace ItemManager
{
    /// <summary>
    /// OCR Provider types supported by OcrHelper
    /// </summary>
    public enum OcrProvider
    {
        Yolo,    // YOLO + EasyOCR (only provider - fast, accurate, offline)
        Auto     // Same as YOLO (kept for compatibility)
    }

    /// <summary>
    /// Status information for an OCR provider
    /// </summary>
    public class OcrProviderStatus
    {
        public OcrProvider Provider { get; set; }
        public bool IsAvailable { get; set; }
        public string StatusMessage { get; set; } = string.Empty;
        public string DisplayName { get; set; } = string.Empty;
    }

    /// <summary>
    /// Helper class for performing Optical Character Recognition (OCR) on images
    /// to extract text, particularly product names.
    /// Supports YOLO + EasyOCR (offline only).
    /// </summary>
    public class OcrHelper
    {
        private YoloOcrClient? _yoloClient;

        /// <summary>
        /// Initializes a new instance of the OcrHelper class.
        /// </summary>
        public OcrHelper()
        {
            // Initialize YOLO client (only OCR provider)
            InitializeYoloClient();
            
            System.Diagnostics.Debug.WriteLine($"[OCR] YOLO available: {_yoloClient != null}");
        }

        /// <summary>
        /// Initializes the YOLO OCR client if Python + EasyOCR is available.
        /// </summary>
        private void InitializeYoloClient()
        {
            try
            {
                // Check if YOLO OCR is available (Python + easyocr)
                if (YoloOcrClient.IsAvailable())
                {
                    _yoloClient = new YoloOcrClient();
                    System.Diagnostics.Debug.WriteLine("[OCR] YOLO + EasyOCR initialized");
                }
                else
                {
                    System.Diagnostics.Debug.WriteLine("[OCR] YOLO + EasyOCR not available");
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[OCR] Failed to initialize YOLO: {ex.Message}");
                _yoloClient = null;
            }
        }

        /// <summary>
        /// Performs OCR on a BitmapSource image and returns the extracted text.
        /// Uses YOLO + EasyOCR (only provider).
        /// </summary>
        /// <param name="bitmapSource">The image to perform OCR on</param>
        /// <returns>Extracted text from the image</returns>
        public async Task<string> ExtractTextFromImage(BitmapSource bitmapSource)
        {
            return await ExtractTextFromImage(bitmapSource, OcrProvider.Auto);
        }

        /// <summary>
        /// Performs OCR and returns structured result (detections + combined text).
        /// </summary>
        public async Task<OcrResult> ExtractResultFromImage(BitmapSource bitmapSource, OcrProvider provider = OcrProvider.Auto)
        {
            var empty = new OcrResult();
            if (bitmapSource == null) return empty;
            if (provider == OcrProvider.Auto) provider = DetermineProvider();
            try
            {
                var client = OcrClientFactory.CreateClient(provider);
                if (client == null) { empty.CombinedText = $"[ERROR: {provider} OCR client unavailable]"; return empty; }
                return await client.ExtractResultFromImageAsync(bitmapSource);
            }
            catch (Exception ex)
            {
                empty.CombinedText = $"[ERROR: {ex.Message}]";
                return empty;
            }
        }

        /// <summary>
        /// Extracts product name from OCR text using utility class.
        /// </summary>
        /// <param name="ocrText">The full OCR text</param>
        /// <returns>Extracted product name</returns>
        public string ExtractProductName(string ocrText)
        {
            return TextExtractionUtility.ExtractProductName(ocrText);
        }

        /// <summary>
        /// Performs OCR on a BitmapSource image using the specified provider.
        /// </summary>
        /// <param name="bitmapSource">The image to perform OCR on</param>
        /// <param name="provider">The OCR provider to use</param>
        /// <returns>Extracted text from the image</returns>
        public async Task<string> ExtractTextFromImage(BitmapSource bitmapSource, OcrProvider provider)
        {
            if (bitmapSource == null)
            {
                return string.Empty;
            }

            // Auto-select provider
            if (provider == OcrProvider.Auto)
            {
                provider = DetermineProvider();
            }

            System.Diagnostics.Debug.WriteLine($"[OCR] Using provider: {provider}");

            // Extract text using provider
            string result = await ExtractTextWithProvider(bitmapSource, provider);

            return result;
        }

        /// <summary>
        /// Extracts text using the specified provider.
        /// </summary>
        private async Task<string> ExtractTextWithProvider(BitmapSource bitmapSource, OcrProvider provider)
        {
            try
            {
                // Use factory to create client
                var client = OcrClientFactory.CreateClient(provider);
                
                if (client == null)
                {
                    return $"[ERROR: {provider} OCR client is not available]";
                }

                // Extract text
                return await client.ExtractTextFromImageAsync(bitmapSource);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[OCR] Error with {provider}: {ex.Message}");
                return $"[ERROR: {ex.Message}]";
            }
        }

        /// <summary>
        /// Determines which OCR provider to use based on availability.
        /// </summary>
        private OcrProvider DetermineProvider()
        {
            // YOLO is the only provider
            System.Diagnostics.Debug.WriteLine("[OCR] Using YOLO (only provider)");
            return OcrProvider.Yolo;
        }

        /// <summary>
        /// Checks if OCR is available (YOLO/EasyOCR).
        /// </summary>
        /// <returns>True if OCR is available, false otherwise</returns>
        public static bool IsOcrAvailable()
        {
            return YoloOcrClient.IsAvailable();
        }

        /// <summary>
        /// Gets the availability status of all OCR providers.
        /// </summary>
        /// <returns>List of provider statuses</returns>
        public static async Task<List<OcrProviderStatus>> GetProviderStatusesAsync()
        {
            // Use the factory to get statuses
            return await OcrClientFactory.GetAllProviderStatusesAsync();
        }
    }
}
