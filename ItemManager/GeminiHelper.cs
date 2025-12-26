using System;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows.Media.Imaging;

namespace ItemManager
{
    /// <summary>
    /// Helper class for Google Gemini API integration to search for item values
    /// </summary>
    public class GeminiHelper
    {
        private readonly string _apiKey;
        private readonly HttpClient _httpClient;
        private const string API_ENDPOINT = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent";

        public GeminiHelper(string apiKey)
        {
            _apiKey = apiKey;
            _httpClient = new HttpClient();
            _httpClient.Timeout = TimeSpan.FromSeconds(60);
        }

        public static bool IsInternetAvailable()
        {
            try
            {
                using (var client = new HttpClient())
                {
                    client.Timeout = TimeSpan.FromSeconds(5);
                    var response = client.GetAsync("https://www.google.com").Result;
                    return response.IsSuccessStatusCode;
                }
            }
            catch
            {
                return false;
            }
        }

        public async Task<(bool Success, string Value, string FullResponse)> SearchForItemValue(BitmapSource imageSource)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(_apiKey))
                {
                    return (false, string.Empty, "Gemini API is not configured. Please set up your API key.");
                }

                // Convert BitmapSource to base64 string
                string base64Image;
                using (var stream = new MemoryStream())
                {
                    var encoder = new PngBitmapEncoder();
                    encoder.Frames.Add(BitmapFrame.Create(imageSource));
                    encoder.Save(stream);
                    base64Image = Convert.ToBase64String(stream.ToArray());
                }

                // Create the prompt for value estimation
                string prompt = "Analyze this image of a product/item and provide an estimated market value or price range. " +
                              "If you can identify the specific product, give the current market price. " +
                              "If it's a range, provide both the low and high values. " +
                              "Format your response clearly with the value(s) in USD. " +
                              "Be as specific as possible about the product and explain your valuation.";

                // Create JSON request
                var requestBody = new
                {
                    contents = new[]
                    {
                        new
                        {
                            parts = new object[]
                            {
                                new { text = prompt },
                                new
                                {
                                    inline_data = new
                                    {
                                        mime_type = "image/png",
                                        data = base64Image
                                    }
                                }
                            }
                        }
                    }
                };

                string jsonRequest = JsonSerializer.Serialize(requestBody);
                var content = new StringContent(jsonRequest, Encoding.UTF8, "application/json");

                string url = $"{API_ENDPOINT}?key={_apiKey}";
                var response = await _httpClient.PostAsync(url, content);

                if (!response.IsSuccessStatusCode)
                {
                    string errorContent = await response.Content.ReadAsStringAsync();
                    return (false, string.Empty, $"API Error: {response.StatusCode}\n{errorContent}");
                }

                string responseText = await response.Content.ReadAsStringAsync();
                string fullResponse = ExtractTextFromResponse(responseText);
                string extractedValue = ExtractValueFromResponse(fullResponse);

                return (true, extractedValue, fullResponse);
            }
            catch (Exception ex)
            {
                return (false, string.Empty, $"Error searching for value: {ex.Message}");
            }
        }

        public async Task<string> AskFollowUpQuestion(string question, string previousContext, BitmapSource? imageSource = null)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(_apiKey))
                {
                    return "Gemini API is not configured.";
                }

                string contextPrompt = $"Previous context: {previousContext}\n\nUser question: {question}";

                object[] parts;
                if (imageSource != null)
                {
                    string base64Image;
                    using (var stream = new MemoryStream())
                    {
                        var encoder = new PngBitmapEncoder();
                        encoder.Frames.Add(BitmapFrame.Create(imageSource));
                        encoder.Save(stream);
                        base64Image = Convert.ToBase64String(stream.ToArray());
                    }

                    parts = new object[]
                    {
                        new { text = contextPrompt },
                        new
                        {
                            inline_data = new
                            {
                                mime_type = "image/png",
                                data = base64Image
                            }
                        }
                    };
                }
                else
                {
                    parts = new object[] { new { text = contextPrompt } };
                }

                var requestBody = new
                {
                    contents = new[] { new { parts = parts } }
                };

                string jsonRequest = JsonSerializer.Serialize(requestBody);
                var content = new StringContent(jsonRequest, Encoding.UTF8, "application/json");

                string url = $"{API_ENDPOINT}?key={_apiKey}";
                var response = await _httpClient.PostAsync(url, content);

                if (!response.IsSuccessStatusCode)
                {
                    string errorContent = await response.Content.ReadAsStringAsync();
                    return $"API Error: {response.StatusCode}\n{errorContent}";
                }

                string responseText = await response.Content.ReadAsStringAsync();
                return ExtractTextFromResponse(responseText);
            }
            catch (Exception ex)
            {
                return $"Error: {ex.Message}";
            }
        }

        private string ExtractTextFromResponse(string jsonResponse)
        {
            try
            {
                using var doc = JsonDocument.Parse(jsonResponse);
                var candidates = doc.RootElement.GetProperty("candidates");
                if (candidates.GetArrayLength() > 0)
                {
                    var content = candidates[0].GetProperty("content");
                    var parts = content.GetProperty("parts");
                    if (parts.GetArrayLength() > 0)
                    {
                        return parts[0].GetProperty("text").GetString() ?? "No response";
                    }
                }
                return "No response";
            }
            catch
            {
                return "Failed to parse response";
            }
        }

        private string ExtractValueFromResponse(string response)
        {
            try
            {
                // Try to find dollar amounts in the response
                var matches = Regex.Matches(response, @"\$\s*(\d+(?:,\d{3})*(?:\.\d{2})?)", RegexOptions.IgnoreCase);
                
                if (matches.Count == 0)
                {
                    // Try to find numbers followed by USD, dollars, etc.
                    matches = Regex.Matches(response, @"(\d+(?:,\d{3})*(?:\.\d{2})?)\s*(?:USD|dollars?)", RegexOptions.IgnoreCase);
                }

                if (matches.Count == 0)
                {
                    return string.Empty;
                }

                // Extract all numeric values
                var values = matches.Cast<Match>()
                    .Select(m => m.Groups[1].Value.Replace(",", ""))
                    .Select(v => decimal.TryParse(v, out decimal d) ? d : 0)
                    .Where(v => v > 0)
                    .OrderBy(v => v)
                    .ToList();

                if (values.Count == 0)
                {
                    return string.Empty;
                }

                // If there's only one value, use it
                if (values.Count == 1)
                {
                    return values[0].ToString("F2");
                }

                // If there are multiple values (likely a range), calculate median
                decimal median;
                if (values.Count == 2)
                {
                    // For two values (typical range), use average
                    median = (values[0] + values[1]) / 2;
                }
                else
                {
                    // For multiple values, use actual median
                    int mid = values.Count / 2;
                    median = values.Count % 2 == 0 
                        ? (values[mid - 1] + values[mid]) / 2 
                        : values[mid];
                }

                return median.ToString("F2");
            }
            catch
            {
                return string.Empty;
            }
        }
    }
}

