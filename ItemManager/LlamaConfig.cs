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
            public string? ModelName { get; set; } = "llama3.2-vision:11b"; // Llama 3.2 11B Vision
            public string? ModelPath { get; set; } = null; // Let GetModelPath() auto-detect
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
        /// Checks multiple locations in order:
        /// 1. LLAMA_MODEL_PATH environment variable
        /// 2. Config file
        /// 3. C:\llama\LlamaModel (standard location)
        /// 4. Application Resources\LlamaModel
        /// </summary>
        /// <returns>Model path or null if not found</returns>
        public static string? GetModelPath()
        {
            try
            {
                // 1. Check environment variable (highest priority)
                string? envPath = Environment.GetEnvironmentVariable("LLAMA_MODEL_PATH");
                if (!string.IsNullOrEmpty(envPath) && Directory.Exists(envPath))
                {
                    System.Diagnostics.Debug.WriteLine($"[LlamaConfig] Using model from env var: {envPath}");
                    return envPath;
                }

                // 2. Check config file
                var config = LoadConfig();
                if (!string.IsNullOrEmpty(config?.ModelPath) && Directory.Exists(config.ModelPath))
                {
                    System.Diagnostics.Debug.WriteLine($"[LlamaConfig] Using model from config: {config.ModelPath}");
                    return config.ModelPath;
                }

                // 3. Check standard location
                string standardPath = @"C:\llama\LlamaModel";
                if (Directory.Exists(standardPath))
                {
                    System.Diagnostics.Debug.WriteLine($"[LlamaConfig] Using model from standard location: {standardPath}");
                    return standardPath;
                }

                // 4. Check application Resources folder
                string resourcesPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "Resources", "LlamaModel");
                if (Directory.Exists(resourcesPath))
                {
                    System.Diagnostics.Debug.WriteLine($"[LlamaConfig] Using model from Resources: {resourcesPath}");
                    return resourcesPath;
                }

                System.Diagnostics.Debug.WriteLine("[LlamaConfig] Model not found in any location");
                return null;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[LlamaConfig] Error getting model path: {ex.Message}");
                return null;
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
