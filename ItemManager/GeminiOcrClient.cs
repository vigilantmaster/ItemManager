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
    /// Client for Google Gemini API to perform OCR on images.
    /// Uses Gemini 1.5 Flash model for text extraction.
    /// </summary>
    public class GeminiOcrClient : IOcrClient
    {
        private static readonly HttpClient _httpClient = new HttpClient 
        { 
            Timeout = TimeSpan.FromSeconds(30) 
        };

        private readonly string _apiKey;
        private const string ApiEndpoint = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent";

        /// <summary>
        /// Gets the provider name.
        /// </summary>
        public string ProviderName => "Gemini (Online)";

        /// <summary>
        /// Initializes a new instance of GeminiOcrClient.
        /// </summary>
        /// <param name="apiKey">Google Gemini API key</param>
        public GeminiOcrClient(string apiKey)
        {
            if (string.IsNullOrWhiteSpace(apiKey))
            {
                throw new ArgumentException("API key cannot be empty", nameof(apiKey));
            }

            _apiKey = apiKey;
        }

        /// <summary>
        /// Extracts text from an image using Google Gemini API.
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

                // Build API request
                var requestBody = new
                {
                    contents = new[]
                    {
                        new
                        {
                            parts = new object[]
                            {
                                new { text = "Extract all visible text from this image. Return only the text content, exactly as it appears in the image, without any additional commentary or formatting." },
                                new
                                {
                                    inline_data = new
                                    {
                                        mime_type = "image/jpeg",
                                        data = base64Image
                                    }
                                }
                            }
                        }
                    },
                    generationConfig = new
                    {
                        temperature = 0.1, // Low temperature for more consistent output
                        maxOutputTokens = 1000
                    }
                };

                string jsonRequest = JsonSerializer.Serialize(requestBody);
                
                // Make API call
                string url = $"{ApiEndpoint}?key={_apiKey}";
                var content = new StringContent(jsonRequest, Encoding.UTF8, "application/json");
                
                System.Diagnostics.Debug.WriteLine("[GeminiOCR] Sending request to Gemini API...");
                
                var response = await _httpClient.PostAsync(url, content);
                
                if (!response.IsSuccessStatusCode)
                {
                    string errorContent = await response.Content.ReadAsStringAsync();
                    System.Diagnostics.Debug.WriteLine($"[GeminiOCR] API Error: {response.StatusCode} - {errorContent}");
                    
                    // Parse error message if possible
                    try
                    {
                        using var errorDoc = JsonDocument.Parse(errorContent);
                        if (errorDoc.RootElement.TryGetProperty("error", out var errorObj))
                        {
                            if (errorObj.TryGetProperty("message", out var message))
                            {
                                return $"[ERROR: {message.GetString()}]";
                            }
                        }
                    }
                    catch { }
                    
                    return $"[ERROR: API returned {response.StatusCode}]";
                }

                string responseJson = await response.Content.ReadAsStringAsync();
                System.Diagnostics.Debug.WriteLine($"[GeminiOCR] Response received: {responseJson.Substring(0, Math.Min(200, responseJson.Length))}...");

                // Parse response
                string extractedText = ParseGeminiResponse(responseJson);
                
                System.Diagnostics.Debug.WriteLine($"[GeminiOCR] Extracted text: {extractedText}");
                
                return extractedText;
            }
            catch (HttpRequestException ex)
            {
                System.Diagnostics.Debug.WriteLine($"[GeminiOCR] Network error: {ex.Message}");
                return $"[ERROR: Network error - {ex.Message}]";
            }
            catch (TaskCanceledException)
            {
                System.Diagnostics.Debug.WriteLine("[GeminiOCR] Request timeout");
                return "[ERROR: Request timed out]";
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[GeminiOCR] Unexpected error: {ex.Message}");
                return $"[ERROR: {ex.Message}]";
            }
        }

        /// <summary>
        /// Tests the API connection with a simple request.
        /// </summary>
        /// <returns>True if connection successful, false otherwise</returns>
        public async Task<(bool Success, string Message)> TestConnectionAsync()
        {
            try
            {
                // Simple test request
                var requestBody = new
                {
                    contents = new[]
                    {
                        new
                        {
                            parts = new[]
                            {
                                new { text = "Hello, respond with 'OK' if you can read this." }
                            }
                        }
                    }
                };

                string jsonRequest = JsonSerializer.Serialize(requestBody);
                string url = $"{ApiEndpoint}?key={_apiKey}";
                var content = new StringContent(jsonRequest, Encoding.UTF8, "application/json");

                var response = await _httpClient.PostAsync(url, content);

                if (!response.IsSuccessStatusCode)
                {
                    string errorContent = await response.Content.ReadAsStringAsync();
                    
                    // Try to parse error message
                    try
                    {
                        using var errorDoc = JsonDocument.Parse(errorContent);
                        if (errorDoc.RootElement.TryGetProperty("error", out var errorObj))
                        {
                            if (errorObj.TryGetProperty("message", out var message))
                            {
                                return (false, $"API Error: {message.GetString()}");
                            }
                        }
                    }
                    catch { }
                    
                    return (false, $"API returned error code: {response.StatusCode}");
                }

                return (true, "Connection successful! Gemini API is responding.");
            }
            catch (HttpRequestException ex)
            {
                return (false, $"Network error: {ex.Message}");
            }
            catch (TaskCanceledException)
            {
                return (false, "Request timed out. Check your internet connection.");
            }
            catch (Exception ex)
            {
                return (false, $"Error: {ex.Message}");
            }
        }

        /// <summary>
        /// Parses the Gemini API response to extract text.
        /// </summary>
        private string ParseGeminiResponse(string jsonResponse)
        {
            try
            {
                using var doc = JsonDocument.Parse(jsonResponse);
                var root = doc.RootElement;

                // Navigate: candidates[0].content.parts[0].text
                if (root.TryGetProperty("candidates", out var candidates) &&
                    candidates.GetArrayLength() > 0)
                {
                    var firstCandidate = candidates[0];
                    
                    if (firstCandidate.TryGetProperty("content", out var content))
                    {
                        if (content.TryGetProperty("parts", out var parts) &&
                            parts.GetArrayLength() > 0)
                        {
                            var firstPart = parts[0];
                            
                            if (firstPart.TryGetProperty("text", out var text))
                            {
                                return text.GetString() ?? string.Empty;
                            }
                        }
                    }
                }

                System.Diagnostics.Debug.WriteLine("[GeminiOCR] Could not parse text from response");
                return "[ERROR: Could not parse API response]";
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[GeminiOCR] Error parsing response: {ex.Message}");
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
                System.Diagnostics.Debug.WriteLine($"[GeminiOCR] Error converting image: {ex.Message}");
                throw;
            }
        }

        /// <summary>
        /// Validates an API key format (basic check).
        /// </summary>
        /// <param name="apiKey">The API key to validate</param>
        /// <returns>True if format looks valid</returns>
        public static bool ValidateApiKeyFormat(string apiKey)
        {
            if (string.IsNullOrWhiteSpace(apiKey))
            {
                return false;
            }

            // Google API keys are typically 39 characters
            // Format: AIza followed by alphanumeric characters
            return apiKey.StartsWith("AIza") && apiKey.Length >= 35;
        }
    }
}
