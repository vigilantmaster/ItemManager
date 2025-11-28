using System;
using System.Diagnostics;
using System.IO;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Media.Imaging;

namespace ItemManager
{
    /// <summary>
    /// OCR client using YOLO detection + EasyOCR recognition via Python
    /// Fast, accurate, modern OCR solution
    /// </summary>
    public class YoloOcrClient : IOcrClient
    {
        private readonly string _pythonScriptPath;
        private const int TimeoutSeconds = 60; // 1 minute timeout

        public YoloOcrClient()
        {
            // Try multiple possible locations for the Python script
            string baseDir = AppDomain.CurrentDomain.BaseDirectory;
            
            // First try: python subdirectory (development)
            string pythonSubdir = Path.Combine(baseDir, "python", "extract_text_yolo.py");
            if (File.Exists(pythonSubdir))
            {
                _pythonScriptPath = pythonSubdir;
            }
            // Second try: root directory (deployed)
            else if (File.Exists(Path.Combine(baseDir, "extract_text_yolo.py")))
            {
                _pythonScriptPath = Path.Combine(baseDir, "extract_text_yolo.py");
            }
            // Fallback: assume python subdirectory
            else
            {
                _pythonScriptPath = pythonSubdir;
            }
            
            System.Diagnostics.Debug.WriteLine($"[YOLO-OCR] Script path: {_pythonScriptPath}");
            System.Diagnostics.Debug.WriteLine($"[YOLO-OCR] Script exists: {File.Exists(_pythonScriptPath)}");
        }

        public string ProviderName => "YOLO + EasyOCR";

        /// <summary>
        /// Test connection - YOLO is local so always returns true if available
        /// </summary>
        public async Task<(bool Success, string Message)> TestConnectionAsync()
        {
            return await Task.Run(() =>
            {
                if (IsAvailable())
                {
                    return (true, "YOLO + EasyOCR is ready");
                }
                else
                {
                    return (false, "Python or EasyOCR not found. Run: pip install easyocr");
                }
            });
        }

        /// <summary>
        /// Checks if YOLO OCR is available (Python + easyocr installed)
        /// </summary>
        public static bool IsAvailable()
        {
            try
            {
                // Check if Python script exists in multiple locations
                string baseDir = AppDomain.CurrentDomain.BaseDirectory;
                string scriptPath = Path.Combine(baseDir, "python", "extract_text_yolo.py");
                if (!File.Exists(scriptPath))
                {
                    scriptPath = Path.Combine(baseDir, "extract_text_yolo.py");
                }
                
                if (!File.Exists(scriptPath))
                {
                    System.Diagnostics.Debug.WriteLine($"[YOLO-OCR] Script not found in python/ or root");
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
                        if (pythonCheck.ExitCode != 0)
                        {
                            System.Diagnostics.Debug.WriteLine("[YOLO-OCR] Python not available");
                            return false;
                        }
                    }
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"[YOLO-OCR] Python check failed: {ex.Message}");
                    return false;
                }

                // Quick check for easyocr package
                try
                {
                    var packageCheck = Process.Start(new ProcessStartInfo
                    {
                        FileName = "python",
                        Arguments = "-c \"import easyocr\"",
                        UseShellExecute = false,
                        RedirectStandardError = true,
                        CreateNoWindow = true
                    });

                    if (packageCheck != null)
                    {
                        packageCheck.WaitForExit(5000); // 5 second timeout
                        bool available = packageCheck.ExitCode == 0;
                        System.Diagnostics.Debug.WriteLine($"[YOLO-OCR] EasyOCR available: {available}");
                        return available;
                    }
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"[YOLO-OCR] Package check failed: {ex.Message}");
                    return false;
                }

                return false;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[YOLO-OCR] Availability check failed: {ex.Message}");
                return false;
            }
        }

        public async Task<string> ExtractTextFromImageAsync(BitmapSource bitmapSource)
        {
            if (bitmapSource == null)
            {
                return string.Empty;
            }

            string tempImagePath = Path.Combine(Path.GetTempPath(), $"yolo_ocr_{Guid.NewGuid()}.jpg");

            try
            {
                // Save bitmap to temporary file
                await Task.Run(() => SaveBitmapToFile(bitmapSource, tempImagePath));

                System.Diagnostics.Debug.WriteLine($"[YOLO-OCR] Saved temp image: {tempImagePath}");
                System.Diagnostics.Debug.WriteLine("[YOLO-OCR] Starting Python process...");

                // Run Python script
                string result = await RunPythonScriptAsync(tempImagePath);

                System.Diagnostics.Debug.WriteLine($"[YOLO-OCR] Result length: {result?.Length ?? 0}");

                return result ?? string.Empty;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"[YOLO-OCR] Error: {ex.Message}");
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
                        System.Diagnostics.Debug.WriteLine("[YOLO-OCR] Cleaned up temp file");
                    }
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine($"[YOLO-OCR] Cleanup failed: {ex.Message}");
                }
            }
        }

        private async Task<string> RunPythonScriptAsync(string imagePath)
        {
            var startInfo = new ProcessStartInfo
            {
                FileName = "python",
                Arguments = $"\"{_pythonScriptPath}\" \"{imagePath}\"",
                UseShellExecute = false,
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                CreateNoWindow = true
            };

            using (var process = new Process { StartInfo = startInfo })
            {
                var output = new StringBuilder();
                var errors = new StringBuilder();

                process.OutputDataReceived += (sender, e) =>
                {
                    if (!string.IsNullOrEmpty(e.Data))
                    {
                        output.AppendLine(e.Data);
                    }
                };

                process.ErrorDataReceived += (sender, e) =>
                {
                    if (!string.IsNullOrEmpty(e.Data))
                    {
                        System.Diagnostics.Debug.WriteLine($"[YOLO-OCR] {e.Data}");
                        errors.AppendLine(e.Data);
                    }
                };

                process.Start();
                process.BeginOutputReadLine();
                process.BeginErrorReadLine();

                await Task.Run(() =>
                {
                    if (!process.WaitForExit(TimeoutSeconds * 1000))
                    {
                        try
                        {
                            process.Kill();
                            throw new TimeoutException($"Python script exceeded {TimeoutSeconds} second timeout");
                        }
                        catch (InvalidOperationException)
                        {
                            // Process already exited
                        }
                    }
                });

                if (process.ExitCode != 0)
                {
                    string errorMsg = errors.ToString();
                    System.Diagnostics.Debug.WriteLine($"[YOLO-OCR] Process failed with code {process.ExitCode}");
                    return $"[ERROR: Process exited with code {process.ExitCode}. {errorMsg}]";
                }

                return output.ToString().Trim();
            }
        }

        private void SaveBitmapToFile(BitmapSource bitmapSource, string filePath)
        {
            using (var fileStream = new FileStream(filePath, FileMode.Create))
            {
                BitmapEncoder encoder = new JpegBitmapEncoder();
                encoder.Frames.Add(BitmapFrame.Create(bitmapSource));
                encoder.Save(fileStream);
            }
        }
    }
}
