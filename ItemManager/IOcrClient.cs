using System.Threading.Tasks;
using System.Windows.Media.Imaging;

namespace ItemManager
{
    /// <summary>
    /// Interface for OCR client implementations.
    /// All OCR providers should implement this interface for consistency.
    /// </summary>
    public interface IOcrClient
    {
        /// <summary>
        /// Gets the provider name (e.g., "Tesseract", "Gemini", "Llama").
        /// </summary>
        string ProviderName { get; }

        /// <summary>
        /// Extracts text from an image.
        /// </summary>
        /// <param name="bitmapSource">The image to extract text from</param>
        /// <returns>Extracted text from the image</returns>
        Task<string> ExtractTextFromImageAsync(BitmapSource bitmapSource);

        /// <summary>
        /// Extracts structured OCR result: detected boxes, per-text confidence and combined text.
        /// </summary>
        Task<OcrResult> ExtractResultFromImageAsync(BitmapSource bitmapSource);

        /// <summary>
        /// Tests if the OCR provider is working correctly.
        /// </summary>
        /// <returns>Tuple of (success status, message)</returns>
        Task<(bool Success, string Message)> TestConnectionAsync();
    }
}
