using System;
using System.IO;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;

namespace ItemManager
{
    /// <summary>
    /// Manages configuration for Google Gemini API, including secure API key storage.
    /// </summary>
    public class GeminiConfig
    {
        private static readonly string ConfigDirectory = Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "ItemManager");
        
        private static readonly string ConfigFilePath = Path.Combine(ConfigDirectory, "config.json");

        /// <summary>
        /// Configuration data structure
        /// </summary>
        private class ConfigData
        {
            public string? EncryptedApiKey { get; set; }
            public string OcrProvider { get; set; } = "Tesseract";
            public bool FallbackToTesseract { get; set; } = true;
        }

        /// <summary>
        /// Saves the Gemini API key securely using Windows DPAPI encryption.
        /// </summary>
        /// <param name="apiKey">The API key to save</param>
        /// <returns>True if saved successfully, false otherwise</returns>
        public static bool SaveApiKey(string apiKey)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(apiKey))
                {
                    return false;
                }

                // Ensure config directory exists
                Directory.CreateDirectory(ConfigDirectory);

                // Encrypt the API key
                string encryptedKey = EncryptString(apiKey);

                // Load existing config or create new
                var config = LoadConfig() ?? new ConfigData();
                config.EncryptedApiKey = encryptedKey;
                config.OcrProvider = "Gemini"; // Switch to Gemini when key is saved

                // Save to file
                string json = JsonSerializer.Serialize(config, new JsonSerializerOptions 
                { 
                    WriteIndented = true 
                });
                
                File.WriteAllText(ConfigFilePath, json);

                System.Diagnostics.Debug.WriteLine("[GeminiConfig] API key saved successfully");
                return true;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[GeminiConfig] Error saving API key: {ex.Message}");
                return false;
            }
        }

        /// <summary>
        /// Loads the Gemini API key from secure storage.
        /// </summary>
        /// <returns>The decrypted API key, or null if not found</returns>
        public static string? LoadApiKey()
        {
            try
            {
                var config = LoadConfig();
                if (config?.EncryptedApiKey == null)
                {
                    return null;
                }

                // Decrypt and return
                return DecryptString(config.EncryptedApiKey);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[GeminiConfig] Error loading API key: {ex.Message}");
                return null;
            }
        }

        /// <summary>
        /// Checks if a valid API key is configured.
        /// </summary>
        /// <returns>True if API key exists, false otherwise</returns>
        public static bool HasApiKey()
        {
            try
            {
                var apiKey = LoadApiKey();
                return !string.IsNullOrWhiteSpace(apiKey);
            }
            catch
            {
                return false;
            }
        }

        /// <summary>
        /// Removes the saved API key.
        /// </summary>
        /// <returns>True if removed successfully</returns>
        public static bool RemoveApiKey()
        {
            try
            {
                var config = LoadConfig();
                if (config != null)
                {
                    config.EncryptedApiKey = null;
                    config.OcrProvider = "Tesseract"; // Fall back to Tesseract

                    string json = JsonSerializer.Serialize(config, new JsonSerializerOptions 
                    { 
                        WriteIndented = true 
                    });
                    
                    File.WriteAllText(ConfigFilePath, json);
                }

                System.Diagnostics.Debug.WriteLine("[GeminiConfig] API key removed");
                return true;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[GeminiConfig] Error removing API key: {ex.Message}");
                return false;
            }
        }

        /// <summary>
        /// Gets the preferred OCR provider.
        /// </summary>
        /// <returns>OCR provider name (Tesseract or Gemini)</returns>
        public static string GetOcrProvider()
        {
            try
            {
                var config = LoadConfig();
                return config?.OcrProvider ?? "Tesseract";
            }
            catch
            {
                return "Tesseract";
            }
        }

        /// <summary>
        /// Sets the preferred OCR provider.
        /// </summary>
        /// <param name="provider">Provider name (Tesseract or Gemini)</param>
        public static void SetOcrProvider(string provider)
        {
            try
            {
                var config = LoadConfig() ?? new ConfigData();
                config.OcrProvider = provider;

                string json = JsonSerializer.Serialize(config, new JsonSerializerOptions 
                { 
                    WriteIndented = true 
                });
                
                File.WriteAllText(ConfigFilePath, json);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[GeminiConfig] Error setting OCR provider: {ex.Message}");
            }
        }

        /// <summary>
        /// Gets whether to fallback to Tesseract if Gemini fails.
        /// </summary>
        public static bool GetFallbackToTesseract()
        {
            try
            {
                var config = LoadConfig();
                return config?.FallbackToTesseract ?? true;
            }
            catch
            {
                return true;
            }
        }

        /// <summary>
        /// Loads configuration from file.
        /// </summary>
        private static ConfigData? LoadConfig()
        {
            try
            {
                if (!File.Exists(ConfigFilePath))
                {
                    return null;
                }

                string json = File.ReadAllText(ConfigFilePath);
                return JsonSerializer.Deserialize<ConfigData>(json);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[GeminiConfig] Error loading config: {ex.Message}");
                return null;
            }
        }

        /// <summary>
        /// Encrypts a string using Windows DPAPI (user-specific).
        /// </summary>
        private static string EncryptString(string plainText)
        {
            byte[] plainBytes = Encoding.UTF8.GetBytes(plainText);
            byte[] encryptedBytes = ProtectedData.Protect(
                plainBytes,
                null, // No additional entropy
                DataProtectionScope.CurrentUser); // User-specific encryption
            
            return Convert.ToBase64String(encryptedBytes);
        }

        /// <summary>
        /// Decrypts a string using Windows DPAPI.
        /// </summary>
        private static string DecryptString(string encryptedText)
        {
            byte[] encryptedBytes = Convert.FromBase64String(encryptedText);
            byte[] plainBytes = ProtectedData.Unprotect(
                encryptedBytes,
                null,
                DataProtectionScope.CurrentUser);
            
            return Encoding.UTF8.GetString(plainBytes);
        }

        /// <summary>
        /// Gets the configuration file path (for informational purposes).
        /// </summary>
        public static string GetConfigFilePath()
        {
            return ConfigFilePath;
        }
    }
}
