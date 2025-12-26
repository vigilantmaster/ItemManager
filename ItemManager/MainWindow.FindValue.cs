using System;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media.Imaging;

namespace ItemManager
{
    /// <summary>
    /// MainWindow partial class for Find Value tab functionality
    /// </summary>
    public partial class MainWindow
    {
        private GeminiHelper? _geminiHelper;
        private string _lastGeminiResponse = string.Empty;
        private string _extractedValue = string.Empty;
        private bool _isGeminiSearching = false;

        // Shared image state between Submit New Item and Find Value tabs
        private class SharedImageState
        {
            public BitmapSource? CurrentImage { get; set; }
            public BitmapSource? OriginalImage { get; set; }
            public Rect CropRect { get; set; }
            public bool IsWebcamActive { get; set; }
            public string? ImagePath { get; set; }
        }

        private SharedImageState _sharedImageState = new SharedImageState();

        private void InitializeGemini()
        {
            try
            {
                string apiKey = Properties.Settings.Default.GeminiApiKey ?? string.Empty;
                if (!string.IsNullOrWhiteSpace(apiKey))
                {
                    _geminiHelper = new GeminiHelper(apiKey);
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Failed to initialize Gemini: {ex.Message}");
            }
        }

        private bool EnsureGeminiConfigured()
        {
            // Check if we already have a valid API key
            string apiKey = Properties.Settings.Default.GeminiApiKey ?? string.Empty;
            if (!string.IsNullOrWhiteSpace(apiKey))
            {
                if (_geminiHelper == null)
                {
                    _geminiHelper = new GeminiHelper(apiKey);
                }
                return true;
            }

            // Show setup dialog
            var setupDialog = new Views.GeminiSetupDialog
            {
                Owner = this
            };

            bool? result = setupDialog.ShowDialog();

            if (result == true && setupDialog.KeyWasSaved)
            {
                // Reinitialize with new key
                InitializeGemini();
                return _geminiHelper != null;
            }

            return false;
        }

        private void BtnGoToFindValue_Click(object sender, RoutedEventArgs e)
        {
            // Save current state from Submit New Item tab
            SaveSubmitTabState();
            
            // Switch to Find Value tab
            var tabControl = (TabControl)this.FindName("MainTabControl");
            if (tabControl != null)
            {
                tabControl.SelectedIndex = 1; // Find Value tab
            }

            // Trigger automatic search if internet is available
            if (GeminiHelper.IsInternetAvailable() && _sharedImageState.CurrentImage != null)
            {
                _ = PerformValueSearch();
            }
        }

        private void SaveSubmitTabState()
        {
            // Save the current image state
            if (ImgPreview.Source is BitmapSource currentImage)
            {
                _sharedImageState.CurrentImage = currentImage;
            }
            
            _sharedImageState.OriginalImage = _originalImage;
            _sharedImageState.CropRect = _cropRect;
            _sharedImageState.IsWebcamActive = _isWebcamRunning;
            _sharedImageState.ImagePath = _selectedImagePath;
        }

        private void RestoreSubmitTabState()
        {
            // Restore the image state to Submit New Item tab
            if (_sharedImageState.CurrentImage != null)
            {
                ImgPreview.Source = _sharedImageState.CurrentImage;
            }
            
            _originalImage = _sharedImageState.OriginalImage;
            _cropRect = _sharedImageState.CropRect;
            _selectedImagePath = _sharedImageState.ImagePath;
            
            // Note: Webcam state is handled separately to avoid conflicts
        }

        private void FindValueTab_GotFocus(object sender, RoutedEventArgs e)
        {
            // Load state from Submit tab
            SaveSubmitTabState();
            
            // Update Find Value tab UI
            if (_sharedImageState.CurrentImage != null)
            {
                ImgPreviewFindValue.Source = _sharedImageState.CurrentImage;
            }
            
            // Check internet connectivity
            UpdateInternetStatus();
        }

        private void UpdateInternetStatus()
        {
            if (!GeminiHelper.IsInternetAvailable())
            {
                TxtGeminiResponse.Text = "No internet connection detected.\n\n" +
                                        "Please connect to the internet to use the value search feature.";
                BtnSearchValue.IsEnabled = false;
                BtnAskQuestion.IsEnabled = false;
            }
            else if (_geminiHelper == null)
            {
                TxtGeminiResponse.Text = "Gemini is not configured.\n\n" +
                                        "Click 'Search for Value' to set up your Google Gemini API key.";
                BtnSearchValue.IsEnabled = true; // Enable so user can trigger setup
                BtnAskQuestion.IsEnabled = false;
            }
            else
            {
                TxtGeminiResponse.Text = "Ready to search for item value.\n\n" +
                                        "Click 'Search for Value' to get an estimated value for this item.";
                BtnSearchValue.IsEnabled = true;
            }
        }

        private async void BtnSearchValue_Click(object sender, RoutedEventArgs e)
        {
            await PerformValueSearch();
        }

        private async Task PerformValueSearch()
        {
            if (_isGeminiSearching) return;

            try
            {
                _isGeminiSearching = true;
                BtnSearchValue.IsEnabled = false;
                BtnSearchValue.Content = "Searching...";

                BitmapSource? imageToSearch = null;

                // Check if we need to capture from webcam
                if (_sharedImageState.IsWebcamActive && ImgPreviewFindValue.Source == null)
                {
                    // Take a snapshot from the webcam
                    if (ImgPreview.Source is BitmapSource webcamImage)
                    {
                        imageToSearch = webcamImage.Clone();
                        ImgPreviewFindValue.Source = imageToSearch;
                        _sharedImageState.CurrentImage = imageToSearch;
                    }
                }
                else
                {
                    imageToSearch = ImgPreviewFindValue.Source as BitmapSource ?? _sharedImageState.CurrentImage;
                }

                if (imageToSearch == null)
                {
                    TxtGeminiResponse.Text = "No image available. Please capture or select an image first.";
                    return;
                }

                // Ensure Gemini is configured (this will show setup dialog if needed)
                if (!EnsureGeminiConfigured())
                {
                    TxtGeminiResponse.Text = "Gemini API setup was cancelled.\n\n" +
                                           "You need to configure your API key to use this feature.";
                    return;
                }

                if (_geminiHelper == null)
                {
                    TxtGeminiResponse.Text = "Gemini API is not configured. Please set up your API key.";
                    return;
                }

                var result = await _geminiHelper.SearchForItemValue(imageToSearch);

                if (result.Success)
                {
                    _lastGeminiResponse = result.FullResponse;
                    _extractedValue = result.Value;

                    TxtGeminiResponse.Text = result.FullResponse;
                    
                    if (!string.IsNullOrEmpty(result.Value))
                    {
                        TxtFoundValue.Text = result.Value;
                    }

                    BtnAskQuestion.IsEnabled = true;
                    BtnTransferValue.IsEnabled = true;
                }
                else
                {
                    TxtGeminiResponse.Text = result.FullResponse;
                    BtnAskQuestion.IsEnabled = false;
                    BtnTransferValue.IsEnabled = false;
                }
            }
            catch (Exception ex)
            {
                TxtGeminiResponse.Text = $"Error during search: {ex.Message}";
            }
            finally
            {
                _isGeminiSearching = false;
                BtnSearchValue.IsEnabled = true;
                BtnSearchValue.Content = "Search for Value";
            }
        }

        private async void BtnAskQuestion_Click(object sender, RoutedEventArgs e)
        {
            string question = TxtFollowUpQuestion.Text?.Trim() ?? string.Empty;
            
            if (string.IsNullOrWhiteSpace(question))
            {
                MessageBox.Show("Please enter a question first.", "No Question", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }

            try
            {
                BtnAskQuestion.IsEnabled = false;
                BtnAskQuestion.Content = "Asking...";

                var imageToUse = ImgPreviewFindValue.Source as BitmapSource;
                string response = await _geminiHelper!.AskFollowUpQuestion(question, _lastGeminiResponse, imageToUse);

                // Append the question and answer to the response text
                TxtGeminiResponse.Text += $"\n\n--- Follow-up Question ---\nQ: {question}\n\nA: {response}";
                
                // Update context for future questions
                _lastGeminiResponse = TxtGeminiResponse.Text;

                // Clear the question input
                TxtFollowUpQuestion.Text = string.Empty;
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Error asking question: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
            }
            finally
            {
                BtnAskQuestion.IsEnabled = true;
                BtnAskQuestion.Content = "Ask Question";
            }
        }

        private void BtnTransferValue_Click(object sender, RoutedEventArgs e)
        {
            string valueToTransfer = TxtFoundValue.Text?.Trim() ?? string.Empty;

            if (string.IsNullOrWhiteSpace(valueToTransfer))
            {
                MessageBox.Show("No value to transfer. Please search for a value first.", "No Value", MessageBoxButton.OK, MessageBoxImage.Information);
                return;
            }

            // Transfer the value to the Submit New Item tab
            TxtValue.Text = valueToTransfer;

            // Restore the image state to Submit tab
            RestoreSubmitTabState();

            // Switch back to Submit New Item tab
            var tabControl = (TabControl)this.FindName("MainTabControl");
            if (tabControl != null)
            {
                tabControl.SelectedIndex = 0; // Submit New Item tab
            }

            MessageBox.Show($"Value ${valueToTransfer} has been transferred to the Submit New Item tab.", "Value Transferred", MessageBoxButton.OK, MessageBoxImage.Information);
        }

        private void TxtFoundValue_TextChanged(object sender, TextChangedEventArgs e)
        {
            // Update the extracted value when user modifies it
            _extractedValue = TxtFoundValue.Text?.Trim() ?? string.Empty;
        }
    }
}
