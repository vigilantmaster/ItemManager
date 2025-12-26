using System;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;

namespace ItemManager.Views
{
    public partial class GeminiSetupDialog : Window
    {
        public bool KeyWasSaved { get; private set; }
        public string? ApiKey { get; private set; }

        public GeminiSetupDialog()
        {
            InitializeComponent();
            
            // Load existing key if any
            string? existingKey = Properties.Settings.Default.GeminiApiKey;
            if (!string.IsNullOrWhiteSpace(existingKey))
            {
                TxtApiKey.Password = existingKey;
            }
        }

        private void BtnOpenGeminiSite_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                Process.Start(new ProcessStartInfo
                {
                    FileName = "https://aistudio.google.com/app/apikey",
                    UseShellExecute = true
                });
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    $"Could not open browser: {ex.Message}\n\n" +
                    "Please manually visit: https://aistudio.google.com/app/apikey",
                    "Error",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);
            }
        }

        private void ChkShowKey_Changed(object sender, RoutedEventArgs e)
        {
            // This is a simple approach - you might want a more sophisticated show/hide
            // For now, just show a message
            if (ChkShowKey.IsChecked == true && !string.IsNullOrEmpty(TxtApiKey.Password))
            {
                MessageBox.Show(
                    $"Your API Key:\n\n{TxtApiKey.Password}",
                    "API Key",
                    MessageBoxButton.OK,
                    MessageBoxImage.Information);
            }
        }

        private async void BtnTest_Click(object sender, RoutedEventArgs e)
        {
            string apiKey = TxtApiKey.Password.Trim();
            
            if (string.IsNullOrWhiteSpace(apiKey))
            {
                MessageBox.Show(
                    "Please enter an API key first.",
                    "API Key Required",
                    MessageBoxButton.OK,
                    MessageBoxImage.Warning);
                return;
            }

            // Disable buttons during test
            BtnTest.IsEnabled = false;
            BtnSave.IsEnabled = false;
            BtnTest.Content = "Testing...";

            try
            {
                // Check internet connectivity first
                if (!GeminiHelper.IsInternetAvailable())
                {
                    MessageBox.Show(
                        "No internet connection detected.\n\n" +
                        "Please check your internet connection and try again.",
                        "No Internet",
                        MessageBoxButton.OK,
                        MessageBoxImage.Warning);
                    return;
                }

                // Test the API key with a simple request
                var helper = new GeminiHelper(apiKey);
                
                // Create a simple test message without an image
                // We'll just test the API connectivity
                try
                {
                    var testResult = await helper.AskFollowUpQuestion(
                        "Hello", 
                        "This is a test", 
                        null);

                    if (!string.IsNullOrEmpty(testResult) && !testResult.Contains("Error"))
                    {
                        MessageBox.Show(
                            "? Connection successful!\n\n" +
                            "Your API key is working correctly.\n" +
                            "You can now save it and use the Find Value feature.",
                            "Test Successful",
                            MessageBoxButton.OK,
                            MessageBoxImage.Information);
                    }
                    else
                    {
                        MessageBox.Show(
                            $"?? Test returned unexpected result:\n\n{testResult}\n\n" +
                            "The key might work, but please verify it's correct.",
                            "Unexpected Response",
                            MessageBoxButton.OK,
                            MessageBoxImage.Warning);
                    }
                }
                catch (System.Net.Http.HttpRequestException httpEx)
                {
                    if (httpEx.Message.Contains("401") || httpEx.Message.Contains("403"))
                    {
                        MessageBox.Show(
                            "? Authentication failed!\n\n" +
                            "Your API key appears to be invalid.\n\n" +
                            "Please check:\n" +
                            "• You copied the entire key from Google AI Studio\n" +
                            "• The key hasn't expired\n" +
                            "• You have the Gemini API enabled in your project",
                            "Invalid API Key",
                            MessageBoxButton.OK,
                            MessageBoxImage.Error);
                    }
                    else
                    {
                        throw;
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    $"? Connection failed:\n\n{ex.Message}\n\n" +
                    "Please check:\n" +
                    "• Your API key is correct\n" +
                    "• You have an internet connection\n" +
                    "• The Gemini API is enabled in your Google Cloud project",
                    "Test Failed",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);
            }
            finally
            {
                // Re-enable buttons
                BtnTest.IsEnabled = true;
                BtnSave.IsEnabled = true;
                BtnTest.Content = "?? Test Connection";
            }
        }

        private void BtnSave_Click(object sender, RoutedEventArgs e)
        {
            string apiKey = TxtApiKey.Password.Trim();
            
            if (string.IsNullOrWhiteSpace(apiKey))
            {
                var result = MessageBox.Show(
                    "No API key entered.\n\n" +
                    "Are you sure you want to continue without setting up Gemini?\n" +
                    "You can configure it later from the application.",
                    "No API Key",
                    MessageBoxButton.YesNo,
                    MessageBoxImage.Question);
                
                if (result == MessageBoxResult.No)
                {
                    return;
                }
                
                DialogResult = false;
                Close();
                return;
            }

            try
            {
                // Save to settings
                Properties.Settings.Default.GeminiApiKey = apiKey;
                Properties.Settings.Default.Save();
                
                ApiKey = apiKey;
                KeyWasSaved = true;
                
                MessageBox.Show(
                    "? API key saved successfully!\n\n" +
                    "You can now use the Find Value feature to get AI-powered item valuations.",
                    "Success",
                    MessageBoxButton.OK,
                    MessageBoxImage.Information);
                
                DialogResult = true;
                Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    $"Error saving API key: {ex.Message}",
                    "Error",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);
            }
        }

        private void BtnSkip_Click(object sender, RoutedEventArgs e)
        {
            var result = MessageBox.Show(
                "Skip Gemini setup?\n\n" +
                "You won't be able to use the AI-powered value search feature until you configure it.\n\n" +
                "You can set it up later from the application settings.",
                "Skip Setup",
                MessageBoxButton.YesNo,
                MessageBoxImage.Question);
            
            if (result == MessageBoxResult.Yes)
            {
                KeyWasSaved = false;
                DialogResult = false;
                Close();
            }
        }

        private void Hyperlink_RequestNavigate(object sender, System.Windows.Navigation.RequestNavigateEventArgs e)
        {
            try
            {
                Process.Start(new ProcessStartInfo
                {
                    FileName = e.Uri.AbsoluteUri,
                    UseShellExecute = true
                });
                e.Handled = true;
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Could not open link: {ex.Message}", "Error", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }
    }
}
