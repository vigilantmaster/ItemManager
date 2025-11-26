using System;
using System.IO;
using System.Net.Http;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using System.Windows.Media.Imaging;

namespace ItemManager
{
    /// <summary>
    /// Client for local Llama model OCR.
    /// Connects to a local Llama instance (e.g., Ollama, LM Studio) for text extraction.
    /// </summary>
    public class LlamaOcrClient
    {
        private static readonly HttpClient _httpClient = new HttpClient
        {
            Timeout = TimeSpan.FromSeconds(60) // Llama might be slower
        };

        private readonly string _modelEndpoint;
        private const string DefaultEndpoint = "http://localhost:11434/api/generate"; // Ollama default

        /// <summary>
        /// Initializes a new instance of LlamaOcrClient.
        /// </summary>
        public LlamaOcrClient()
        {
            _modelEndpoint = LlamaConfig.GetEndpoint() ?? DefaultEndpoint;
            System.Diagnostics.Debug.WriteLine($"[LlamaOCR] Using endpoint: {_modelEndpoint}");
        }

        /// <summary>
        /// Checks if Llama model is available on the system.
        /// </summary>
        /// <returns>True if model is available</returns>
        public static bool IsModelAvailable()
        {
            try
            {
                // Check if Ollama or similar is running
                string endpoint = LlamaConfig.GetEndpoint() ?? DefaultEndpoint;
                
                using var client = new HttpClient();
                client.Timeout = TimeSpan.FromSeconds(3);
                
                // Try to connect to the endpoint
                var response = client.GetAsync(endpoint.Replace("/api/generate", "/api/tags")).Result;
                return response.IsSuccessStatusCode;
            }
            catch
            {
                return false;
            }
        }

        /// <summary>
        /// Extracts text from an image using local Llama model.
        /// </summary>
        /// <param name="bitmapSource">The image to extract text from</param>
        /// <returns>Extracted text from the image</returns>
        public async Task<string> ExtractTextFromImageAsync(BitmapSource bitmapSource)
        {
            if (bitmapSource == null)
            {
                return string.Empty;
            }

            try
            {
                // Convert BitmapSource to base64-encoded JPEG
                string base64Image = await Task.Run(() => BitmapSourceToBase64(bitmapSource));

                // Get model name from config
                string modelName = LlamaConfig.GetModelName() ?? "llava"; // Default to llava for vision

                // Build API request for Llama/Ollama
                var requestBody = new
                {
                    model = modelName,
                    prompt = "Extract all visible text from this image. Return only the text content, exactly as it appears in the image, without any additional commentary or formatting.",
                    images = new[] { base64Image },
                    stream = false
                };

                string jsonRequest = JsonSerializer.Serialize(requestBody);

                System.Diagnostics.Debug.WriteLine("[LlamaOCR] Sending request to Llama API...");

                var content = new StringContent(jsonRequest, Encoding.UTF8, "application/json");
                var response = await _httpClient.PostAsync(_modelEndpoint, content);

                if (!response.IsSuccessStatusCode)
                {
                    string errorContent = await response.Content.ReadAsStringAsync();
                    System.Diagnostics.Debug.WriteLine($"[LlamaOCR] API Error: {response.StatusCode} - {errorContent}");
                    return $"[ERROR: API returned {response.StatusCode}]";
                }

                string responseJson = await response.Content.ReadAsStringAsync();
                System.Diagnostics.Debug.WriteLine($"[LlamaOCR] Response received");

                // Parse response
                string extractedText = ParseLlamaResponse(responseJson);

                System.Diagnostics.Debug.WriteLine($"[LlamaOCR] Extracted text: {extractedText}");

                return extractedText;
            }
            catch (HttpRequestException ex)
            {
                System.Diagnostics.Debug.WriteLine($"[LlamaOCR] Network error: {ex.Message}");
                return $"[ERROR: Network error - {ex.Message}]";
            }
            catch (TaskCanceledException)
            {
                System.Diagnostics.Debug.WriteLine("[LlamaOCR] Request timeout");
                return "[ERROR: Request timed out - Llama model might be slow or unavailable]";
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[LlamaOCR] Unexpected error: {ex.Message}");
                return $"[ERROR: {ex.Message}]";
            }
        }

        /// <summary>
        /// Tests the connection to Llama model.
        /// </summary>
        /// <returns>Success status and message</returns>
        public async Task<(bool Success, string Message)> TestConnectionAsync()
        {
            try
            {
                // Try to list available models
                string listEndpoint = _modelEndpoint.Replace("/api/generate", "/api/tags");
                var response = await _httpClient.GetAsync(listEndpoint);

                if (!response.IsSuccessStatusCode)
                {
                    return (false, $"Cannot connect to Llama server: {response.StatusCode}");
                }

                string responseJson = await response.Content.ReadAsStringAsync();
                
                // Check if we have the vision model
                string modelName = LlamaConfig.GetModelName() ?? "llava";
                if (responseJson.Contains(modelName))
                {
                    return (true, $"? Llama model '{modelName}' is available and ready!");
                }
                else
                {
                    return (false, $"Model '{modelName}' not found. Please install it first (e.g., 'ollama pull {modelName}')");
                }
            }
            catch (HttpRequestException ex)
            {
                return (false, $"Cannot connect to Llama server: {ex.Message}. Is Ollama running?");
            }
            catch (TaskCanceledException)
            {
                return (false, "Connection timeout. Is Ollama running?");
            }
            catch (Exception ex)
            {
                return (false, $"Error: {ex.Message}");
            }
        }

        /// <summary>
        /// Parses the Llama API response to extract text.
        /// </summary>
        private string ParseLlamaResponse(string jsonResponse)
        {
            try
            {
                using var doc = JsonDocument.Parse(jsonResponse);
                var root = doc.RootElement;

                // Ollama format: { "response": "extracted text" }
                if (root.TryGetProperty("response", out var response))
                {
                    return response.GetString() ?? string.Empty;
                }

                System.Diagnostics.Debug.WriteLine("[LlamaOCR] Could not parse text from response");
                return "[ERROR: Could not parse API response]";
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[LlamaOCR] Error parsing response: {ex.Message}");
                return $"[ERROR: Failed to parse response - {ex.Message}]";
            }
        }

        /// <summary>
        /// Converts a BitmapSource to base64-encoded JPEG string.
        /// </summary>
        private string BitmapSourceToBase64(BitmapSource bitmapSource)
        {
            try
            {
                // Encode as JPEG
                var encoder = new JpegBitmapEncoder
                {
                    QualityLevel = 85 // Good quality while keeping size reasonable
                };

                encoder.Frames.Add(BitmapFrame.Create(bitmapSource));

                using (var stream = new MemoryStream())
                {
                    encoder.Save(stream);
                    byte[] imageBytes = stream.ToArray();
                    return Convert.ToBase64String(imageBytes);
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[LlamaOCR] Error converting image: {ex.Message}");
                throw;
            }
        }
    }
}
