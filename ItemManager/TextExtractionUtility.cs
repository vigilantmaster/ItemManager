using System;
using System.Linq;

namespace ItemManager
{
    /// <summary>
    /// Utility class for processing OCR text and extracting product names.
    /// </summary>
    public static class TextExtractionUtility
    {
        /// <summary>
        /// Extracts the most likely product name from OCR text.
        /// Uses heuristics to identify the main product name.
        /// </summary>
        /// <param name="ocrText">The full OCR text extracted from the image</param>
        /// <returns>The most likely product name</returns>
        public static string ExtractProductName(string ocrText)
        {
            if (string.IsNullOrWhiteSpace(ocrText))
            {
                return string.Empty;
            }

            // Check for error messages
            if (ocrText.StartsWith("[ERROR:"))
            {
                return string.Empty;
            }

            // Split into lines and clean them
            var lines = ocrText.Split(new[] { '\r', '\n', '|' }, StringSplitOptions.RemoveEmptyEntries)
                .Select(l => l.Trim())
                .Where(l => !string.IsNullOrWhiteSpace(l))
                .ToList();

            if (lines.Count == 0)
            {
                return string.Empty;
            }

            // Heuristics for finding the product name:
            // 1. Prefer lines with 2-6 words (typical product names)
            // 2. Avoid lines with only numbers or special characters
            // 3. Prefer lines with capitalized words
            // 4. Prefer longer lines (more descriptive)

            var candidates = lines
                .Where(line => !string.IsNullOrWhiteSpace(line))
                .Where(line => line.Length >= 3) // At least 3 characters
                .Where(line => line.Any(char.IsLetter)) // Contains at least one letter
                .Select(line => new
                {
                    Text = line,
                    WordCount = line.Split(' ', StringSplitOptions.RemoveEmptyEntries).Length,
                    HasUppercase = line.Any(char.IsUpper),
                    Length = line.Length,
                    AlphaRatio = (double)line.Count(char.IsLetter) / line.Length
                })
                .Where(x => x.WordCount >= 1 && x.WordCount <= 8) // 1-8 words
                .Where(x => x.AlphaRatio > 0.3) // At least 30% letters
                .OrderByDescending(x => x.HasUppercase) // Prefer capitalized
                .ThenByDescending(x => x.WordCount >= 2 && x.WordCount <= 5 ? 1 : 0) // Prefer 2-5 words
                .ThenByDescending(x => x.Length) // Prefer longer names
                .ToList();

            if (candidates.Any())
            {
                return candidates.First().Text;
            }

            // Fallback: return the first non-empty line
            return lines.FirstOrDefault() ?? string.Empty;
        }

        /// <summary>
        /// Cleans and normalizes OCR text output.
        /// </summary>
        /// <param name="text">Raw OCR text</param>
        /// <returns>Cleaned text</returns>
        public static string CleanOcrText(string text)
        {
            if (string.IsNullOrWhiteSpace(text))
            {
                return string.Empty;
            }

            // Remove excessive whitespace
            text = System.Text.RegularExpressions.Regex.Replace(text, @"\s+", " ");

            // Trim
            text = text.Trim();

            return text;
        }

        /// <summary>
        /// Checks if OCR text contains actual content or just noise.
        /// </summary>
        /// <param name="text">OCR text to check</param>
        /// <returns>True if text appears to be meaningful</returns>
        public static bool HasMeaningfulContent(string text)
        {
            if (string.IsNullOrWhiteSpace(text))
            {
                return false;
            }

            // Check if it's an error message
            if (text.StartsWith("[ERROR"))
            {
                return false;
            }

            // Count letters
            int letterCount = text.Count(char.IsLetter);

            // Must have at least 3 letters
            if (letterCount < 3)
            {
                return false;
            }

            // Letter ratio must be reasonable (at least 30% letters)
            double letterRatio = (double)letterCount / text.Length;
            if (letterRatio < 0.3)
            {
                return false;
            }

            return true;
        }
    }
}
