using System;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Media.Imaging;
using Tesseract;

namespace ItemManager
{
    /// <summary>
    /// OCR Provider types supported by OcrHelper
    /// </summary>
    public enum OcrProvider
    {
        Tesseract,
        Gemini,
        Llama,  // Local Llama model
        Auto // Automatically choose best available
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
    /// Supports Tesseract (offline) and Google Gemini API (online).
    /// </summary>
    public class OcrHelper
    {
        private readonly string _tessDataPath;
        private const string TessDataFolder = "tessdata";
        private GeminiOcrClient? _geminiClient;
        private LlamaOcrClient? _llamaClient;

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
            
            // Initialize Gemini client if API key is available
            InitializeGeminiClient();
            
            // Initialize Llama client if model is available
            InitializeLlamaClient();
            
            System.Diagnostics.Debug.WriteLine($"[OCR] Using tessdata path: {_tessDataPath}");
            System.Diagnostics.Debug.WriteLine($"[OCR] Gemini available: {_geminiClient != null}");
            System.Diagnostics.Debug.WriteLine($"[OCR] Llama available: {_llamaClient != null}");
        }

        /// <summary>
        /// Initializes the Llama OCR client if a local model is available.
        /// </summary>
        private void InitializeLlamaClient()
        {
            try
            {
                // Check if Python Llama model is available
                if (PythonLlamaOcrClient.IsAvailable())
                {
                    _llamaClient = new LlamaOcrClient();
                    System.Diagnostics.Debug.WriteLine("[OCR] Python Llama model initialized");
                }
                else
                {
                    System.Diagnostics.Debug.WriteLine("[OCR] Python Llama model not found");
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[OCR] Failed to initialize Llama: {ex.Message}");
                _llamaClient = null;
            }
        }

        /// <summary>
        /// Initializes the Gemini OCR client if an API key is configured.
        /// </summary>
        private void InitializeGeminiClient()
        {
            try
            {
                string? apiKey = GeminiConfig.LoadApiKey();
                if (!string.IsNullOrWhiteSpace(apiKey))
                {
                    _geminiClient = new GeminiOcrClient(apiKey);
                    System.Diagnostics.Debug.WriteLine("[OCR] Gemini client initialized");
                }
                else
                {
                    System.Diagnostics.Debug.WriteLine("[OCR] No Gemini API key found");
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[OCR] Failed to initialize Gemini: {ex.Message}");
                _geminiClient = null;
            }
        }

        /// <summary>
        /// Performs OCR on a BitmapSource image and returns the extracted text.
        /// Automatically selects the best available OCR provider.
        /// </summary>
        /// <param name="bitmapSource">The image to perform OCR on</param>
        /// <returns>Extracted text from the image</returns>
        public async Task<string> ExtractTextFromImage(BitmapSource bitmapSource)
        {
            return await ExtractTextFromImage(bitmapSource, OcrProvider.Auto);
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

            // Try primary provider
            string result = await ExtractTextWithProvider(bitmapSource, provider);

            // If primary fails and fallback is enabled, try Tesseract
            if (result.StartsWith("[ERROR") && 
                provider == OcrProvider.Gemini && 
                GeminiConfig.GetFallbackToTesseract() &&
                IsOcrAvailable())
            {
                System.Diagnostics.Debug.WriteLine("[OCR] Gemini failed, falling back to Tesseract");
                result = await ExtractTextWithProvider(bitmapSource, OcrProvider.Tesseract);
            }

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
        /// Extracts text using Google Gemini API.
        /// </summary>
        private async Task<string> ExtractTextWithGemini(BitmapSource bitmapSource)
        {
            if (_geminiClient == null)
            {
                // Try to reinitialize
                InitializeGeminiClient();
                
                if (_geminiClient == null)
                {
                    return "[ERROR: Gemini API key not configured]";
                }
            }

            return await _geminiClient.ExtractTextFromImageAsync(bitmapSource);
        }

        /// <summary>
        /// Extracts text using Tesseract OCR.
        /// </summary>
        private async Task<string> ExtractTextWithTesseract(BitmapSource bitmapSource)
        {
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
                    System.Diagnostics.Debug.WriteLine($"[OCR] Tesseract Error: {ex.Message}");
                    return $"[ERROR: {ex.Message}]";
                }
            });
        }

        /// <summary>
        /// Determines which OCR provider to use based on availability.
        /// </summary>
        private OcrProvider DetermineProvider()
        {
            // Check configured preference
            string configuredProvider = GeminiConfig.GetOcrProvider();
            
            if (configuredProvider == "Gemini" && _geminiClient != null)
            {
                return OcrProvider.Gemini;
            }
            
            if (configuredProvider == "Gemini" && _geminiClient == null)
            {
                System.Diagnostics.Debug.WriteLine("[OCR] Gemini preferred but not available, using Tesseract");
            }

            return OcrProvider.Tesseract;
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
        /// Checks if OCR is available (Tesseract data files are present).
        /// </summary>
        /// <returns>True if OCR is available, false otherwise</returns>
        public static bool IsOcrAvailable()
        {
            // Use TesseractOcrClient for consistency
            return TesseractOcrClient.IsAvailable();
        }

        /// <summary>
        /// Gets the path where Tesseract data files should be placed.
        /// Returns the data folder path if it exists, otherwise app directory.
        /// </summary>
        public static string GetTessDataPath()
        {
            // Use TesseractOcrClient for consistency
            return TesseractOcrClient.GetTessDataPath();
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

        /// <summary>
        /// Checks if Tesseract OCR is available.
        /// </summary>
        private static async Task<OcrProviderStatus> CheckTesseractStatusAsync()
        {
            return await Task.Run(() =>
            {
                var status = new OcrProviderStatus
                {
                    Provider = OcrProvider.Tesseract,
                    DisplayName = "Tesseract (Offline)"
                };

                try
                {
                    string tessDataPath = GetTessDataPath();
                    string engTrainedData = Path.Combine(tessDataPath, "eng.traineddata");

                    if (File.Exists(engTrainedData))
                    {
                        status.IsAvailable = true;
                        status.StatusMessage = "? Available - Offline OCR";
                    }
                    else
                    {
                        status.IsAvailable = false;
                        status.StatusMessage = "? Missing: eng.traineddata file";
                    }
                }
                catch (Exception ex)
                {
                    status.IsAvailable = false;
                    status.StatusMessage = $"? Error: {ex.Message}";
                }

                return status;
            });
        }

        /// <summary>
        /// Checks if Gemini API is available (requires internet and API key).
        /// </summary>
        private static async Task<OcrProviderStatus> CheckGeminiStatusAsync()
        {
            var status = new OcrProviderStatus
            {
                Provider = OcrProvider.Gemini,
                DisplayName = "Gemini (Online)"
            };

            try
            {
                // Check if API key exists
                string? apiKey = GeminiConfig.LoadApiKey();
                if (string.IsNullOrWhiteSpace(apiKey))
                {
                    status.IsAvailable = false;
                    status.StatusMessage = "? No API key configured";
                    return status;
                }

                // Check internet connectivity
                if (!await CheckInternetConnectivityAsync())
                {
                    status.IsAvailable = false;
                    status.StatusMessage = "? No internet connection";
                    return status;
                }

                // Try to test the connection
                var client = new GeminiOcrClient(apiKey);
                var testResult = await client.TestConnectionAsync();

                if (testResult.Success)
                {
                    status.IsAvailable = true;
                    status.StatusMessage = "? Available - Online, requires internet";
                }
                else
                {
                    status.IsAvailable = false;
                    status.StatusMessage = $"? API Error: {testResult.Message}";
                }
            }
            catch (Exception ex)
            {
                status.IsAvailable = false;
                status.StatusMessage = $"? Error: {ex.Message}";
            }

            return status;
        }

        /// <summary>
        /// Checks if local Llama model is available.
        /// </summary>
        private static async Task<OcrProviderStatus> CheckLlamaStatusAsync()
        {
            return await Task.Run(() =>
            {
                var status = new OcrProviderStatus
                {
                    Provider = OcrProvider.Llama,
                    DisplayName = "Llama (Local AI)"
                };

                try
                {
                    if (LlamaOcrClient.IsModelAvailable())
                    {
                        status.IsAvailable = true;
                        status.StatusMessage = "? Available - Local AI model";
                    }
                    else
                    {
                        status.IsAvailable = false;
                        status.StatusMessage = "? Model not found - Download required";
                    }
                }
                catch (Exception ex)
                {
                    status.IsAvailable = false;
                    status.StatusMessage = $"? Error: {ex.Message}";
                }

                return status;
            });
        }

        /// <summary>
        /// Checks if internet connectivity is available.
        /// </summary>
        private static async Task<bool> CheckInternetConnectivityAsync()
        {
            try
            {
                using var httpClient = new System.Net.Http.HttpClient();
                httpClient.Timeout = TimeSpan.FromSeconds(5);

                // Try to reach Google's DNS (reliable and fast)
                var response = await httpClient.GetAsync("http://clients3.google.com/generate_204");
                return response.IsSuccessStatusCode;
            }
            catch
            {
                // No internet connection
                return false;
            }
        }

        /// <summary>
        /// Extracts text using local Llama model.
        /// </summary>
        private async Task<string> ExtractTextWithLlama(BitmapSource bitmapSource)
        {
            if (_llamaClient == null)
            {
                // Try to reinitialize
                InitializeLlamaClient();

                if (_llamaClient == null)
                {
                    return "[ERROR: Llama model not available]";
                }
            }

            return await _llamaClient.ExtractTextFromImageAsync(bitmapSource);
        }
    }
}
