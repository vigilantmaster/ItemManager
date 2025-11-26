using System;
using System.IO;
using System.Text.Json;

namespace ItemManager
{
    /// <summary>
    /// Manages configuration for local Llama model OCR.
    /// </summary>
    public class LlamaConfig
    {
        private static readonly string ConfigDirectory = Path.Combine(
            Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            "ItemManager");

        private static readonly string ConfigFilePath = Path.Combine(ConfigDirectory, "llama_config.json");

        /// <summary>
        /// Configuration data structure for Llama
        /// </summary>
        private class ConfigData
        {
            public string? Endpoint { get; set; } = "http://localhost:11434/api/generate";
            public string? ModelName { get; set; } = "llava"; // Default vision model
            public string? ModelPath { get; set; } = @"C:\llama\Llama-3.2-90B-Vision-Instruct"; // Python model path
            public int TimeoutSeconds { get; set; } = 60;
        }

        /// <summary>
        /// Gets the Llama API endpoint.
        /// </summary>
        /// <returns>Endpoint URL or null if not configured</returns>
        public static string? GetEndpoint()
        {
            try
            {
                var config = LoadConfig();
                return config?.Endpoint;
            }
            catch
            {
                return "http://localhost:11434/api/generate"; // Default Ollama endpoint
            }
        }

        /// <summary>
        /// Gets the Llama model name to use.
        /// </summary>
        /// <returns>Model name or "llava" as default</returns>
        public static string? GetModelName()
        {
            try
            {
                var config = LoadConfig();
                return config?.ModelName ?? "llava";
            }
            catch
            {
                return "llava";
            }
        }

        /// <summary>
        /// Sets the Llama endpoint.
        /// </summary>
        /// <param name="endpoint">Endpoint URL</param>
        public static void SetEndpoint(string endpoint)
        {
            try
            {
                Directory.CreateDirectory(ConfigDirectory);
                var config = LoadConfig() ?? new ConfigData();
                config.Endpoint = endpoint;
                SaveConfig(config);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[LlamaConfig] Error setting endpoint: {ex.Message}");
            }
        }

        /// <summary>
        /// Sets the Llama model name.
        /// </summary>
        /// <param name="modelName">Model name (e.g., "llava", "bakllava")</param>
        public static void SetModelName(string modelName)
        {
            try
            {
                Directory.CreateDirectory(ConfigDirectory);
                var config = LoadConfig() ?? new ConfigData();
                config.ModelName = modelName;
                SaveConfig(config);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[LlamaConfig] Error setting model name: {ex.Message}");
            }
        }

        /// <summary>
        /// Gets the Llama model path (for Python-based client).
        /// </summary>
        /// <returns>Model path or null if not configured</returns>
        public static string? GetModelPath()
        {
            try
            {
                var config = LoadConfig();
                return config?.ModelPath ?? @"C:\llama\Llama-3.2-90B-Vision-Instruct";
            }
            catch
            {
                return @"C:\llama\Llama-3.2-90B-Vision-Instruct";
            }
        }

        /// <summary>
        /// Sets the Llama model path (for Python-based client).
        /// </summary>
        /// <param name="modelPath">Full path to model directory</param>
        public static void SetModelPath(string modelPath)
        {
            try
            {
                Directory.CreateDirectory(ConfigDirectory);
                var config = LoadConfig() ?? new ConfigData();
                config.ModelPath = modelPath;
                SaveConfig(config);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[LlamaConfig] Error setting model path: {ex.Message}");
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
                    // Create default config
                    var defaultConfig = new ConfigData();
                    SaveConfig(defaultConfig);
                    return defaultConfig;
                }

                string json = File.ReadAllText(ConfigFilePath);
                return JsonSerializer.Deserialize<ConfigData>(json);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[LlamaConfig] Error loading config: {ex.Message}");
                return null;
            }
        }

        /// <summary>
        /// Saves configuration to file.
        /// </summary>
        private static void SaveConfig(ConfigData config)
        {
            try
            {
                Directory.CreateDirectory(ConfigDirectory);
                string json = JsonSerializer.Serialize(config, new JsonSerializerOptions
                {
                    WriteIndented = true
                });
                File.WriteAllText(ConfigFilePath, json);
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[LlamaConfig] Error saving config: {ex.Message}");
            }
        }

        /// <summary>
        /// Gets the configuration file path.
        /// </summary>
        public static string GetConfigFilePath()
        {
            return ConfigFilePath;
        }
    }
}
