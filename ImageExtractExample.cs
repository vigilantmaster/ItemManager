using System;
using System.Diagnostics;
using System.IO;

public string ExtractTextFromImage(string imagePath)
{
    // 1. Setup the Python process
    ProcessStartInfo start = new ProcessStartInfo();
    start.FileName = "python"; // Or full path: @"C:\Python312\python.exe"
    
    // Quotes around paths are critical if they contain spaces
    string scriptPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "extract_text_90b.py");
    start.Arguments = $"\"{scriptPath}\" \"{imagePath}\"";
    
    start.UseShellExecute = false;
    start.RedirectStandardOutput = true; // Capture the text
    start.RedirectStandardError = true;  // Capture "Loading..." status
    start.CreateNoWindow = true;

    // 2. Run and wait
    using (Process process = Process.Start(start))
    {
        // Read output synchronously
        string result = process.StandardOutput.ReadToEnd();
        string logs = process.StandardError.ReadToEnd();
        
        process.WaitForExit();

        if (process.ExitCode != 0)
        {
            // Log the error log somewhere
            Console.WriteLine("Python Error Log: " + logs);
            throw new Exception("Text extraction failed. See logs.");
        }

        return result.Trim();
    }
}