using System;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Text.Json;
using System.Threading.Tasks;
using System.Windows;

namespace ItemManager
{
    /// <summary>
    /// Checks for application updates from GitHub Releases
    /// </summary>
    public class UpdateChecker
    {
        private readonly string _owner = "vigilantmaster";
        private readonly string _repo = "ItemManager";
        private readonly string _currentVersion;
        private readonly HttpClient _httpClient;

        public UpdateChecker(string currentVersion)
        {
            _currentVersion = currentVersion;
            _httpClient = new HttpClient();
            _httpClient.DefaultRequestHeaders.Add("User-Agent", "ItemManager-UpdateChecker");
            
            // Add GitHub token if available (for private repos)
            string? githubToken = Properties.Settings.Default.GitHubToken;
            if (!string.IsNullOrWhiteSpace(githubToken))
            {
                _httpClient.DefaultRequestHeaders.Add("Authorization", $"token {githubToken}");
            }
        }

        /// <summary>
        /// Check if a newer version is available on GitHub
        /// </summary>
        public async Task<UpdateInfo?> CheckForUpdatesAsync()
        {
            try
            {
                string url = $"https://api.github.com/repos/{_owner}/{_repo}/releases/latest";
                
                var response = await _httpClient.GetAsync(url);
                
                if (!response.IsSuccessStatusCode)
                {
                    Debug.WriteLine($"[Update] Failed to check for updates: {response.StatusCode}");
                    return null;
                }

                string json = await response.Content.ReadAsStringAsync();
                using var doc = JsonDocument.Parse(json);
                var root = doc.RootElement;

                string latestVersion = root.GetProperty("tag_name").GetString()?.TrimStart('v') ?? "";
                string releaseUrl = root.GetProperty("html_url").GetString() ?? "";
                string releaseNotes = root.GetProperty("body").GetString() ?? "";
                
                // Find the installer asset
                string? installerUrl = null;
                string? installerName = null;
                
                if (root.TryGetProperty("assets", out var assets))
                {
                    foreach (var asset in assets.EnumerateArray())
                    {
                        string name = asset.GetProperty("name").GetString() ?? "";
                        if (name.EndsWith(".exe", StringComparison.OrdinalIgnoreCase) && 
                            name.Contains("Setup", StringComparison.OrdinalIgnoreCase))
                        {
                            installerUrl = asset.GetProperty("browser_download_url").GetString();
                            installerName = name;
                            break;
                        }
                    }
                }

                // Compare versions
                bool isNewer = IsNewerVersion(latestVersion, _currentVersion);

                return new UpdateInfo
                {
                    LatestVersion = latestVersion,
                    CurrentVersion = _currentVersion,
                    IsUpdateAvailable = isNewer,
                    ReleaseUrl = releaseUrl,
                    ReleaseNotes = releaseNotes,
                    InstallerUrl = installerUrl,
                    InstallerName = installerName
                };
            }
            catch (Exception ex)
            {
                Debug.WriteLine($"[Update] Error checking for updates: {ex.Message}");
                return null;
            }
        }

        /// <summary>
        /// Download and install update
        /// </summary>
        public async Task<bool> DownloadAndInstallUpdateAsync(UpdateInfo updateInfo, IProgress<int>? progress = null)
        {
            if (string.IsNullOrEmpty(updateInfo.InstallerUrl))
            {
                MessageBox.Show("Update installer URL not found.", "Update Error", 
                    MessageBoxButton.OK, MessageBoxImage.Error);
                return false;
            }

            try
            {
                // Create temp directory for download
                string tempPath = Path.Combine(Path.GetTempPath(), "ItemManagerUpdate");
                Directory.CreateDirectory(tempPath);
                
                string installerPath = Path.Combine(tempPath, updateInfo.InstallerName ?? "ItemManager_Setup.exe");

                // Download installer
                Debug.WriteLine($"[Update] Downloading from: {updateInfo.InstallerUrl}");
                
                using (var response = await _httpClient.GetAsync(updateInfo.InstallerUrl, HttpCompletionOption.ResponseHeadersRead))
                {
                    response.EnsureSuccessStatusCode();
                    
                    long? totalBytes = response.Content.Headers.ContentLength;
                    
                    using (var contentStream = await response.Content.ReadAsStreamAsync())
                    using (var fileStream = new FileStream(installerPath, FileMode.Create, FileAccess.Write, FileShare.None, 8192, true))
                    {
                        var buffer = new byte[8192];
                        long totalRead = 0;
                        int bytesRead;

                        while ((bytesRead = await contentStream.ReadAsync(buffer, 0, buffer.Length)) > 0)
                        {
                            await fileStream.WriteAsync(buffer, 0, bytesRead);
                            totalRead += bytesRead;
                            
                            if (totalBytes.HasValue && progress != null)
                            {
                                int percentage = (int)((totalRead * 100) / totalBytes.Value);
                                progress.Report(percentage);
                            }
                        }
                    }
                }

                Debug.WriteLine($"[Update] Downloaded to: {installerPath}");

                // Verify file exists and has size
                var fileInfo = new FileInfo(installerPath);
                if (!fileInfo.Exists || fileInfo.Length == 0)
                {
                    MessageBox.Show("Downloaded installer is invalid.", "Update Error", 
                        MessageBoxButton.OK, MessageBoxImage.Error);
                    return false;
                }

                // Ask user to install now or later
                var result = MessageBox.Show(
                    $"Update downloaded successfully!\n\n" +
                    $"ItemManager will now close and the installer will run.\n\n" +
                    $"Click OK to install now, or Cancel to install later.",
                    "Install Update",
                    MessageBoxButton.OKCancel,
                    MessageBoxImage.Information);

                if (result == MessageBoxResult.OK)
                {
                    // Start installer and exit application
                    Process.Start(new ProcessStartInfo
                    {
                        FileName = installerPath,
                        UseShellExecute = true
                    });

                    // Exit the application
                    Application.Current.Shutdown();
                    return true;
                }
                else
                {
                    MessageBox.Show(
                        $"Update installer saved to:\n{installerPath}\n\n" +
                        $"You can run it manually when ready.",
                        "Update Ready",
                        MessageBoxButton.OK,
                        MessageBoxImage.Information);
                    return false;
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Error downloading update: {ex.Message}", "Update Error", 
                    MessageBoxButton.OK, MessageBoxImage.Error);
                Debug.WriteLine($"[Update] Download error: {ex}");
                return false;
            }
        }

        /// <summary>
        /// Compare version strings (e.g., "1.6.1" vs "1.6.0")
        /// </summary>
        private bool IsNewerVersion(string latestVersion, string currentVersion)
        {
            try
            {
                // Remove 'v' prefix if present
                latestVersion = latestVersion.TrimStart('v');
                currentVersion = currentVersion.TrimStart('v');

                var latestParts = latestVersion.Split('.').Select(int.Parse).ToArray();
                var currentParts = currentVersion.Split('.').Select(int.Parse).ToArray();

                // Compare major.minor.patch
                for (int i = 0; i < Math.Min(latestParts.Length, currentParts.Length); i++)
                {
                    if (latestParts[i] > currentParts[i])
                        return true;
                    if (latestParts[i] < currentParts[i])
                        return false;
                }

                // If all compared parts are equal, check if latest has more parts
                return latestParts.Length > currentParts.Length;
            }
            catch
            {
                // If version parsing fails, assume no update
                return false;
            }
        }
    }

    /// <summary>
    /// Information about an available update
    /// </summary>
    public class UpdateInfo
    {
        public string LatestVersion { get; set; } = string.Empty;
        public string CurrentVersion { get; set; } = string.Empty;
        public bool IsUpdateAvailable { get; set; }
        public string ReleaseUrl { get; set; } = string.Empty;
        public string ReleaseNotes { get; set; } = string.Empty;
        public string? InstallerUrl { get; set; }
        public string? InstallerName { get; set; }
    }
}
