using System;
using System;
using System.Linq;
using System.Diagnostics;
using System.IO;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Media.Imaging;

namespace ItemManager
{
    /// <summary>
    /// OCR client for YOLO + EasyOCR (Python script execution).
    /// </summary>
    public class YoloOcrClient : IOcrClient
    {
        private readonly string _pythonScriptPath;
        private const int TimeoutSeconds = 60;

        public YoloOcrClient()
        {
            string baseDir = AppDomain.CurrentDomain.BaseDirectory;
            string pythonSubdir = Path.Combine(baseDir, "python", "extract_text_yolo.py");
            if (File.Exists(pythonSubdir))
            {
                _pythonScriptPath = pythonSubdir;
            }
            else if (File.Exists(Path.Combine(baseDir, "extract_text_yolo.py")))
            {
                _pythonScriptPath = Path.Combine(baseDir, "extract_text_yolo.py");
            }
            else
            {
                _pythonScriptPath = pythonSubdir; // fallback
            }

            Debug.WriteLine($"[YOLO-OCR] Script path: {_pythonScriptPath}");
            Debug.WriteLine($"[YOLO-OCR] Script exists: {File.Exists(_pythonScriptPath)}");
        }

        public string ProviderName => "YOLO + EasyOCR";

        public async Task<(bool Success, string Message)> TestConnectionAsync()
        {
            return await Task.Run(() => IsAvailable() ? (true, "YOLO + EasyOCR is ready") : (false, "Python or EasyOCR not found. Run: pip install easyocr"));
        }

        public static bool IsAvailable()
        {
            try
            {
                string baseDir = AppDomain.CurrentDomain.BaseDirectory;
                string scriptPath = Path.Combine(baseDir, "python", "extract_text_yolo.py");
                if (!File.Exists(scriptPath)) scriptPath = Path.Combine(baseDir, "extract_text_yolo.py");
                if (!File.Exists(scriptPath)) return false;

                var pythonCheck = Process.Start(new ProcessStartInfo
                {
                    FileName = "python",
                    Arguments = "--version",
                    UseShellExecute = false,
                    RedirectStandardOutput = true,
                    CreateNoWindow = true
                });
                pythonCheck?.WaitForExit();
                if (pythonCheck == null || pythonCheck.ExitCode != 0) return false;

                var packageCheck = Process.Start(new ProcessStartInfo
                {
                    FileName = "python",
                    Arguments = "-c \"import easyocr\"",
                    UseShellExecute = false,
                    RedirectStandardError = true,
                    CreateNoWindow = true
                });
                packageCheck?.WaitForExit(5000);
                return packageCheck != null && packageCheck.ExitCode == 0;
            }
            catch
            {
                return false;
            }
        }

        public async Task<string> ExtractTextFromImageAsync(BitmapSource bitmapSource)
        {
            var result = await ExtractResultFromImageAsync(bitmapSource);
            return result.CombinedText;
        }

        public async Task<OcrResult> ExtractResultFromImageAsync(BitmapSource bitmapSource)
        {
            var result = new OcrResult();
            if (bitmapSource == null) return result;
            string tempImagePath = Path.Combine(Path.GetTempPath(), $"yolo_ocr_{Guid.NewGuid()}.jpg");
            try
            {
                await Task.Run(() => SaveBitmapToFile(bitmapSource, tempImagePath));
                string raw = await RunPythonScriptAsync(tempImagePath);
                result.RawOutput = raw;
                ParseOcrOutput(raw, result);
                return result;
            }
            catch (Exception ex)
            {
                result.CombinedText = $"[ERROR: {ex.Message}]";
                return result;
            }
            finally
            {
                try { if (File.Exists(tempImagePath)) File.Delete(tempImagePath); } catch { }
            }
        }

        private void ParseOcrOutput(string raw, OcrResult target)
        {
            if (string.IsNullOrWhiteSpace(raw)) return;
            using var reader = new StringReader(raw);
            string? line;
            while ((line = reader.ReadLine()) != null)
            {
                if (line.StartsWith("DETECTION:"))
                {
                    try
                    {
                        var payload = line.Substring("DETECTION:".Length);
                        var segments = payload.Split('|');
                        var coordTokens = segments[0].Split(',');
                        if (coordTokens.Length != 4) continue;
                        int x1 = int.Parse(coordTokens[0]);
                        int y1 = int.Parse(coordTokens[1]);
                        int x2 = int.Parse(coordTokens[2]);
                        int y2 = int.Parse(coordTokens[3]);
                        string text = segments.FirstOrDefault(s => s.StartsWith("TEXT:"))?.Substring(5) ?? string.Empty;
                        string confStr = segments.FirstOrDefault(s => s.StartsWith("CONF:"))?.Substring(5) ?? "0";
                        double conf = double.TryParse(confStr, out var c) ? c : 0.0;
                        target.Detections.Add(new OcrDetection
                        {
                            Bounds = new System.Windows.Rect(x1, y1, Math.Max(1, x2 - x1), Math.Max(1, y2 - y1)),
                            Text = text,
                            Confidence = conf
                        });
                    }
                    catch (Exception ex)
                    {
                        Debug.WriteLine($"[YOLO-OCR] Parse detection failed: {ex.Message}");
                    }
                }
                else if (line.StartsWith("COMBINED:"))
                {
                    target.CombinedText = line.Substring("COMBINED:".Length).Trim();
                }
            }
            if (string.IsNullOrWhiteSpace(target.CombinedText) && target.Detections.Count > 0)
            {
                target.CombinedText = string.Join(" ", target.Detections.Select(d => d.Text)).Trim();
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
            using var process = new Process { StartInfo = startInfo };
            var output = new StringBuilder();
            var errors = new StringBuilder();
            process.OutputDataReceived += (s, e) => { if (!string.IsNullOrEmpty(e.Data)) output.AppendLine(e.Data); };
            process.ErrorDataReceived += (s, e) => { if (!string.IsNullOrEmpty(e.Data)) errors.AppendLine(e.Data); };
            process.Start();
            process.BeginOutputReadLine();
            process.BeginErrorReadLine();
            await Task.Run(() =>
            {
                if (!process.WaitForExit(TimeoutSeconds * 1000))
                {
                    try { process.Kill(); } catch { }
                    output.AppendLine($"[ERROR: Timeout after {TimeoutSeconds}s]");
                }
            });
            if (process.ExitCode != 0)
            {
                return $"[ERROR: Process exited with code {process.ExitCode}. {errors}]";
            }
            return output.ToString().Trim();
        }

        private void SaveBitmapToFile(BitmapSource bitmapSource, string filePath)
        {
            using var fileStream = new FileStream(filePath, FileMode.Create);
            BitmapEncoder encoder = new JpegBitmapEncoder();
            encoder.Frames.Add(BitmapFrame.Create(bitmapSource));
            encoder.Save(fileStream);
        }
    }
}
