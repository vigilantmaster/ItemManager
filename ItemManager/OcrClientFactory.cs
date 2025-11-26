using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace ItemManager
{
    /// <summary>
    /// Factory class for creating and managing OCR clients.
    /// </summary>
    public static class OcrClientFactory
    {
        /// <summary>
        /// Creates an OCR client for the specified provider.
        /// </summary>
        /// <param name="provider">The OCR provider</param>
        /// <returns>OCR client instance or null if unavailable</returns>
        public static IOcrClient? CreateClient(OcrProvider provider)
        {
            try
            {
                switch (provider)
                {
                    case OcrProvider.Tesseract:
                        if (TesseractOcrClient.IsAvailable())
                        {
                            return new TesseractOcrClient();
                        }
                        break;

                    case OcrProvider.Gemini:
                        string? apiKey = GeminiConfig.LoadApiKey();
                        if (!string.IsNullOrWhiteSpace(apiKey))
                        {
                            return new GeminiOcrClient(apiKey);
                        }
                        break;

                    case OcrProvider.Llama:
                        if (PythonLlamaOcrClient.IsAvailable())
                        {
                            return new PythonLlamaOcrClient();
                        }
                        break;

                    case OcrProvider.Auto:
                        // Return first available provider in priority order:
                        // 1. Gemini (best accuracy if online)
                        // 2. Llama (AI-powered, private)
                        // 3. Tesseract (fallback)
                        
                        string? geminiKey = GeminiConfig.LoadApiKey();
                        if (!string.IsNullOrWhiteSpace(geminiKey))
                        {
                            return new GeminiOcrClient(geminiKey);
                        }

                        if (PythonLlamaOcrClient.IsAvailable())
                        {
                            return new PythonLlamaOcrClient();
                        }

                        if (TesseractOcrClient.IsAvailable())
                        {
                            return new TesseractOcrClient();
                        }
                        break;
                }

                return null;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[OcrFactory] Error creating client: {ex.Message}");
                return null;
            }
        }

        /// <summary>
        /// Gets availability status for all OCR providers.
        /// </summary>
        /// <returns>List of provider statuses</returns>
        public static async Task<List<OcrProviderStatus>> GetAllProviderStatusesAsync()
        {
            var statuses = new List<OcrProviderStatus>();

            // Check Tesseract
            statuses.Add(await CheckTesseractStatusAsync());

            // Check Gemini
            statuses.Add(await CheckGeminiStatusAsync());

            // Check Llama
            statuses.Add(await CheckPythonLlamaStatusAsync());

            return statuses;
        }

        /// <summary>
        /// Checks Tesseract availability.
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
                    if (TesseractOcrClient.IsAvailable())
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
        /// Checks Gemini API availability.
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
        /// Checks Python Llama availability.
        /// </summary>
        private static async Task<OcrProviderStatus> CheckPythonLlamaStatusAsync()
        {
            return await Task.Run(() =>
            {
                var status = new OcrProviderStatus
                {
                    Provider = OcrProvider.Llama,
                    DisplayName = "Llama 90B (Python)"
                };

                try
                {
                    if (PythonLlamaOcrClient.IsAvailable())
                    {
                        status.IsAvailable = true;
                        status.StatusMessage = "? Available - Local AI model (Python)";
                    }
                    else
                    {
                        status.IsAvailable = false;
                        status.StatusMessage = "? Python/Model not found";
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
        /// Checks internet connectivity.
        /// </summary>
        private static async Task<bool> CheckInternetConnectivityAsync()
        {
            try
            {
                using var httpClient = new System.Net.Http.HttpClient();
                httpClient.Timeout = TimeSpan.FromSeconds(5);

                var response = await httpClient.GetAsync("http://clients3.google.com/generate_204");
                return response.IsSuccessStatusCode;
            }
            catch
            {
                return false;
            }
        }

        /// <summary>
        /// Tests a specific OCR provider.
        /// </summary>
        /// <param name="provider">The provider to test</param>
        /// <returns>Test result</returns>
        public static async Task<(bool Success, string Message)> TestProviderAsync(OcrProvider provider)
        {
            try
            {
                var client = CreateClient(provider);
                if (client == null)
                {
                    return (false, $"{provider} client could not be created. Provider may not be available.");
                }

                return await client.TestConnectionAsync();
            }
            catch (Exception ex)
            {
                return (false, $"Test failed: {ex.Message}");
            }
        }
    }
}
