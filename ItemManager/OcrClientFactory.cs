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
                    case OcrProvider.Yolo:
                    case OcrProvider.Auto:
                        // YOLO is the only provider
                        if (YoloOcrClient.IsAvailable())
                        {
                            return new YoloOcrClient();
                        }
                        // Return anyway to guide user to install
                        return new YoloOcrClient();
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

            // YOLO is the only provider (offline, no internet needed)
            statuses.Add(await CheckYoloStatusAsync());

            return statuses;
        }
        
        /// <summary>
        /// Checks YOLO + EasyOCR availability.
        /// </summary>
        private static async Task<OcrProviderStatus> CheckYoloStatusAsync()
        {
            return await Task.Run(() =>
            {
                var status = new OcrProviderStatus
                {
                    Provider = OcrProvider.Yolo,
                    DisplayName = "YOLO + EasyOCR (Recommended)"
                };

                try
                {
                    if (YoloOcrClient.IsAvailable())
                    {
                        status.IsAvailable = true;
                        status.StatusMessage = "Available - Fast & Accurate";
                    }
                    else
                    {
                        status.IsAvailable = false;
                        status.StatusMessage = "Install: pip install easyocr";
                    }
                }
                catch (Exception ex)
                {
                    status.IsAvailable = false;
                    status.StatusMessage = $"Error: {ex.Message}";
                }

                return status;
            });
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
