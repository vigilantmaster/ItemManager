using System;
using System.Diagnostics;
using System.IO;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Media.Imaging;

namespace ItemManager
{
    /// <summary>
    /// OCR client that uses Python + Llama 3.2 Vision model (11B) via subprocess.
    /// Model should be located at C:/llama/LlamaModel or auto-downloads from HuggingFace.
    /// </summary>
    public class PythonLlamaOcrClient : IOcrClient
    {
        private readonly string _pythonScriptPath;
        private readonly string _modelPath;
        private const string DefaultModelPath = @"C:\llama\LlamaModel";
        private const int TimeoutSeconds = 300; // 5 minutes for model loading and inference

        /// <summary>
        /// Initializes a new instance of PythonLlamaOcrClient.
        /// Uses Llama 3.2 11B Vision model (optimized for 16GB laptops).
        /// </summary>
        public PythonLlamaOcrClient()
        {
            // Python script should be in the application directory
            _pythonScriptPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "extract_text.py");
            _modelPath = LlamaConfig.GetModelPath() ?? DefaultModelPath;

            System.Diagnostics.Debug.WriteLine($"[PythonLlama] Script: {_pythonScriptPath}");
            System.Diagnostics.Debug.WriteLine($"[PythonLlama] Model: {_modelPath}");
        }

        /// <summary>
        /// Gets the provider name.
        /// </summary>
        public string ProviderName => "Llama 11B Vision";

        /// <summary>
        /// Checks if the Python Llama OCR is available.
        /// </summary>
        /// <returns>True if available</returns>
        public static bool IsAvailable()
        {
            try
            {
                // Check if Python script exists
                string scriptPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "extract_text.py");
                if (!File.Exists(scriptPath))
                {
                    System.Diagnostics.Debug.WriteLine($"[PythonLlama] Script not found: {scriptPath}");
                    return false;
                }

                // Check if model directory exists
                string modelPath = LlamaConfig.GetModelPath() ?? DefaultModelPath;
                if (!Directory.Exists(modelPath))
                {
                    System.Diagnostics.Debug.WriteLine($"[PythonLlama] Model not found: {modelPath}");
                    return false;
                }

                // Check if Python is available
                try
                {
                    var pythonCheck = Process.Start(new ProcessStartInfo
                    {
                        FileName = "python",
                        Arguments = "--version",
                        UseShellExecute = false,
                        RedirectStandardOutput = true,
                        CreateNoWindow = true
                    });

                    if (pythonCheck != null)
                    {
                        pythonCheck.WaitForExit();
                        bool pythonAvailable = pythonCheck.ExitCode == 0;
                        System.Diagnostics.Debug.WriteLine($"[PythonLlama] Python available: {pythonAvailable}");
                        return pythonAvailable;
                    }
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"[PythonLlama] Python check failed: {ex.Message}");
                    return false;
                }

                return false;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[PythonLlama] Availability check failed: {ex.Message}");
                return false;
            }
        }

        /// <summary>
        /// Extracts text from an image using Python Llama model.
        /// </summary>
        /// <param name="bitmapSource">The image to extract text from</param>
        /// <returns>Extracted text from the image</returns>
        public async Task<string> ExtractTextFromImageAsync(BitmapSource bitmapSource)
        {
            if (bitmapSource == null)
            {
                return string.Empty;
            }

            // Create temporary image file
            string tempImagePath = Path.Combine(Path.GetTempPath(), $"llama_ocr_{Guid.NewGuid()}.jpg");

            try
            {
                // Save bitmap to temporary file
                await Task.Run(() => SaveBitmapToFile(bitmapSource, tempImagePath));

                System.Diagnostics.Debug.WriteLine($"[PythonLlama] Saved temp image: {tempImagePath}");
                System.Diagnostics.Debug.WriteLine("[PythonLlama] Starting Python process...");

                // Run Python script
                string result = await RunPythonScriptAsync(tempImagePath);

                System.Diagnostics.Debug.WriteLine($"[PythonLlama] Result length: {result?.Length ?? 0}");

                return result ?? string.Empty;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[PythonLlama] Error: {ex.Message}");
                return $"[ERROR: {ex.Message}]";
            }
            finally
            {
                // Clean up temp file
                try
                {
                    if (File.Exists(tempImagePath))
                    {
                        File.Delete(tempImagePath);
                        System.Diagnostics.Debug.WriteLine("[PythonLlama] Cleaned up temp file");
                    }
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"[PythonLlama] Cleanup failed: {ex.Message}");
                }
            }
        }

        /// <summary>
        /// Runs the Python script with the image path.
        /// </summary>
        private async Task<string> RunPythonScriptAsync(string imagePath)
        {
            var processInfo = new ProcessStartInfo
            {
                FileName = "python",
                Arguments = $"\"{_pythonScriptPath}\" \"{imagePath}\"",
                UseShellExecute = false,
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                CreateNoWindow = true,
                StandardOutputEncoding = Encoding.UTF8,
                StandardErrorEncoding = Encoding.UTF8
            };

            // Set environment variable for model path if needed
            processInfo.EnvironmentVariables["LLAMA_MODEL_PATH"] = _modelPath;

            using var process = new Process { StartInfo = processInfo };

            var outputBuilder = new StringBuilder();
            var errorBuilder = new StringBuilder();

            process.OutputDataReceived += (sender, args) =>
            {
                if (!string.IsNullOrEmpty(args.Data))
                {
                    outputBuilder.AppendLine(args.Data);
                }
            };

            process.ErrorDataReceived += (sender, args) =>
            {
                if (!string.IsNullOrEmpty(args.Data))
                {
                    errorBuilder.AppendLine(args.Data);
                    System.Diagnostics.Debug.WriteLine($"[PythonLlama] stderr: {args.Data}");
                }
            };

            process.Start();
            process.BeginOutputReadLine();
            process.BeginErrorReadLine();

            // Wait with timeout
            var completedTask = await Task.Run(() => process.WaitForExit(TimeoutSeconds * 1000));

            if (!completedTask)
            {
                try
                {
                    process.Kill();
                }
                catch { }

                return "[ERROR: Python process timed out. The 90B model is very large and may need more time.]";
            }

            if (process.ExitCode != 0)
            {
                string errorMessage = errorBuilder.ToString();
                return $"[ERROR: Python script failed with exit code {process.ExitCode}. {errorMessage}]";
            }

            return outputBuilder.ToString().Trim();
        }

        /// <summary>
        /// Saves a BitmapSource to a JPEG file.
        /// </summary>
        private void SaveBitmapToFile(BitmapSource bitmap, string filePath)
        {
            var encoder = new JpegBitmapEncoder
            {
                QualityLevel = 95 // High quality for better OCR
            };

            encoder.Frames.Add(BitmapFrame.Create(bitmap));

            using var stream = new FileStream(filePath, FileMode.Create);
            encoder.Save(stream);
        }

        /// <summary>
        /// Tests the Python Llama OCR connection.
        /// </summary>
        /// <returns>Success status and message</returns>
        public async Task<(bool Success, string Message)> TestConnectionAsync()
        {
            try
            {
                // Check if script exists
                if (!File.Exists(_pythonScriptPath))
                {
                    return (false, $"Python script not found at: {_pythonScriptPath}\n\n" +
                                 "Please ensure extract_text.py is in the application directory.");
                }

                // Check if model exists
                if (!Directory.Exists(_modelPath))
                {
                    return (false, $"Llama model not found at: {_modelPath}\n\n" +
                                 "Please download the Llama-3.2-90B-Vision-Instruct model to C:\\llama\\");
                }

                // Check if Python is available
                try
                {
                    var pythonCheck = await Task.Run(() =>
                    {
                        var proc = Process.Start(new ProcessStartInfo
                        {
                            FileName = "python",
                            Arguments = "--version",
                            UseShellExecute = false,
                            RedirectStandardOutput = true,
                            RedirectStandardError = true,
                            CreateNoWindow = true
                        });

                        if (proc != null)
                        {
                            string version = proc.StandardOutput.ReadToEnd();
                            proc.WaitForExit();
                            return (proc.ExitCode == 0, version.Trim());
                        }

                        return (false, "");
                    });

                    if (!pythonCheck.Item1)
                    {
                        return (false, "Python is not installed or not in PATH.\n\n" +
                                     "Please install Python 3.8+ from python.org");
                    }

                    return (true, $"? Python Llama OCR is ready!\n\n" +
                                $"Python: {pythonCheck.Item2}\n" +
                                $"Model: {_modelPath}\n" +
                                $"Script: {Path.GetFileName(_pythonScriptPath)}\n\n" +
                                "Note: First run will be slow as the 90B model loads into memory.");
                }
                catch (Exception ex)
                {
                    return (false, $"Python check failed: {ex.Message}");
                }
            }
            catch (Exception ex)
            {
                return (false, $"Test failed: {ex.Message}");
            }
        }
    }
}
