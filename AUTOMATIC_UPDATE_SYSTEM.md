# Automatic Update System Implementation

## Overview
ItemManager now includes an automatic update system that checks GitHub Releases for new versions and can download/install them automatically.

## How It Works

### 1. Update Check
- **On Startup**: Optionally checks for updates when app starts
- **Manual Check**: Via Help ? Check for Updates menu
- **Frequency**: Configurable (daily, weekly, never)

### 2. GitHub Integration
- **API**: Uses GitHub Releases API
- **Private Repo Support**: Works with private repos using Personal Access Token (PAT)
- **Release Assets**: Downloads installer from release assets

### 3. Update Process
```
1. App checks GitHub API for latest release
2. Compares version (e.g., 1.6.1 vs 1.6.0)
3. If newer version found:
   - Shows update notification
   - Displays release notes
   - Offers to download
4. Downloads installer to temp folder
5. Runs installer and exits app
6. User installs update
7. Updated app starts
```

## Setup Instructions

### Step 1: Add GitHub Token to Settings

**File:** `ItemManager\Properties\Settings.settings`

Add these settings:
```xml
<Setting Name="GitHubToken" Type="System.String" Scope="User">
  <Value Profile="(Default)" />
</Setting>
<Setting Name="CheckForUpdatesOnStartup" Type="System.Boolean" Scope="User">
  <Value Profile="(Default)">True</Value>
</Setting>
<Setting Name="LastUpdateCheck" Type="System.DateTime" Scope="User">
  <Value Profile="(Default)">2000-01-01</Value>
</Setting>
```

**Manual Steps:**
1. Open `Settings.settings` in Visual Studio
2. Add three new settings:
   - **Name:** `GitHubToken`, **Type:** `String`, **Scope:** `User`
   - **Name:** `CheckForUpdatesOnStartup`, **Type:** `Boolean`, **Scope:** `User`, **Value:** `True`
   - **Name:** `LastUpdateCheck`, **Type:** `DateTime`, **Scope:** `User`, **Value:** `2000-01-01`
3. Save and let Visual Studio regenerate Settings.Designer.cs

### Step 2: Create GitHub Personal Access Token (PAT)

**For Private Repos:**
1. Go to: https://github.com/settings/tokens
2. Click "Generate new token" ? "Classic"
3. Give it a name: "ItemManager Update Checker"
4. Select scopes: **ONLY** `public_repo` (or `repo` for private)
5. Click "Generate token"
6. **Copy the token** (you won't see it again!)

**For Public Repos:**
- Token is optional (API works without it)
- Recommended to avoid rate limits

### Step 3: Add Menu Item to MainWindow

**File:** `MainWindow.xaml`

Add to Help menu:
```xml
<MenuItem Header="_Help">
    <MenuItem Header="Check for _Updates..." Click="BtnCheckForUpdates_Click"/>
    <Separator/>
    <MenuItem Header="_About" Click="BtnAbout_Click"/>
</MenuItem>
```

### Step 4: Add Update Check Code

**File:** `MainWindow.xaml.cs`

Add to constructor:
```csharp
public MainWindow()
{
    InitializeComponent();
    // ... existing code ...
    
    // Check for updates on startup
    if (Properties.Settings.Default.CheckForUpdatesOnStartup)
    {
        _ = CheckForUpdatesAsync(silent: true);
    }
}
```

Add these methods:
```csharp
private async void BtnCheckForUpdates_Click(object sender, RoutedEventArgs e)
{
    await CheckForUpdatesAsync(silent: false);
}

private async Task CheckForUpdatesAsync(bool silent)
{
    try
    {
        string currentVersion = Assembly.GetExecutingAssembly()
            .GetName().Version?.ToString(3) ?? "1.0.0";
        
        var checker = new UpdateChecker(currentVersion);
        var updateInfo = await checker.CheckForUpdatesAsync();

        if (updateInfo == null)
        {
            if (!silent)
            {
                MessageBox.Show("Unable to check for updates.\n\nPlease check your internet connection.", 
                    "Update Check Failed", MessageBoxButton.OK, MessageBoxImage.Warning);
            }
            return;
        }

        if (!updateInfo.IsUpdateAvailable)
        {
            if (!silent)
            {
                MessageBox.Show($"You have the latest version ({updateInfo.CurrentVersion})!", 
                    "No Updates", MessageBoxButton.OK, MessageBoxImage.Information);
            }
            return;
        }

        // Show update dialog
        var result = MessageBox.Show(
            $"A new version is available!\n\n" +
            $"Current version: {updateInfo.CurrentVersion}\n" +
            $"Latest version: {updateInfo.LatestVersion}\n\n" +
            $"Release Notes:\n{updateInfo.ReleaseNotes.Substring(0, Math.Min(200, updateInfo.ReleaseNotes.Length))}...\n\n" +
            $"Would you like to download and install this update?",
            "Update Available",
            MessageBoxButton.YesNo,
            MessageBoxImage.Information);

        if (result == MessageBoxResult.Yes)
        {
            // Show progress window
            var progressWindow = new Window
            {
                Title = "Downloading Update",
                Width = 400,
                Height = 150,
                WindowStartupLocation = WindowStartupLocation.CenterOwner,
                Owner = this,
                ResizeMode = ResizeMode.NoResize
            };

            var progressBar = new System.Windows.Controls.ProgressBar
            {
                Height = 30,
                Margin = new Thickness(20),
                IsIndeterminate = false
            };

            var textBlock = new TextBlock
            {
                Text = "Downloading update...",
                TextAlignment = TextAlignment.Center,
                Margin = new Thickness(20, 60, 20, 20)
            };

            var grid = new Grid();
            grid.Children.Add(textBlock);
            grid.Children.Add(progressBar);
            progressWindow.Content = grid;

            progressWindow.Show();

            var progress = new Progress<int>(percent =>
            {
                progressBar.Value = percent;
                textBlock.Text = $"Downloading update... {percent}%";
            });

            bool success = await checker.DownloadAndInstallUpdateAsync(updateInfo, progress);
            
            progressWindow.Close();

            if (!success)
            {
                MessageBox.Show("Update download cancelled or failed.", 
                    "Update", MessageBoxButton.OK, MessageBoxImage.Information);
            }
        }
    }
    catch (Exception ex)
    {
        if (!silent)
        {
            MessageBox.Show($"Error checking for updates: {ex.Message}", 
                "Update Error", MessageBoxButton.OK, MessageBoxImage.Error);
        }
        System.Diagnostics.Debug.WriteLine($"[Update] Error: {ex}");
    }
}
```

Add using statements:
```csharp
using System.Reflection;
using System.Threading.Tasks;
```

## Configuration Dialog (Optional)

Create a settings dialog where users can:
- Enter/update GitHub token
- Enable/disable automatic update checks
- Set update check frequency

**File:** `Views\UpdateSettingsDialog.xaml`

```xml
<Window x:Class="ItemManager.Views.UpdateSettingsDialog"
        xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Update Settings" Height="300" Width="500"
        WindowStartupLocation="CenterOwner"
        ResizeMode="NoResize">
    <Grid Margin="20">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <TextBlock Grid.Row="0" TextWrapping="Wrap" Margin="0,0,0,15">
            <Run FontWeight="Bold">Automatic Updates</Run>
            <LineBreak/>
            Configure how ItemManager checks for updates from GitHub.
        </TextBlock>

        <CheckBox Grid.Row="1" x:Name="ChkCheckOnStartup" 
                  Content="Check for updates on startup" 
                  Margin="0,0,0,15"/>

        <TextBlock Grid.Row="2" Margin="0,0,0,5">
            GitHub Personal Access Token (optional for public repo):
        </TextBlock>

        <PasswordBox Grid.Row="3" x:Name="TxtGitHubToken" 
                     Margin="0,0,0,15"/>

        <StackPanel Grid.Row="4" Orientation="Horizontal" HorizontalAlignment="Right">
            <Button Content="Save" Width="80" Height="30" Margin="0,0,10,0" 
                    Click="BtnSave_Click" IsDefault="True"/>
            <Button Content="Cancel" Width="80" Height="30" 
                    Click="BtnCancel_Click" IsCancel="True"/>
        </StackPanel>
    </Grid>
</Window>
```

## GitHub Release Workflow

### Publishing a Release:

1. **Create Release on GitHub:**
   ```
   - Go to: https://github.com/vigilantmaster/ItemManager/releases/new
   - Tag: v1.6.1
   - Title: ItemManager v1.6.1
   - Description: Release notes
   - Upload: ItemManager_Setup_v1.6.1.exe
   - Publish release
   ```

2. **App Will Detect:**
   - Checks GitHub API endpoint
   - Finds latest release (v1.6.1)
   - Compares with current version
   - Shows update notification if newer

### API Endpoints Used:

**Latest Release:**
```
GET https://api.github.com/repos/vigilantmaster/ItemManager/releases/latest
```

**Response includes:**
- `tag_name`: "v1.6.1"
- `html_url`: Release page URL
- `body`: Release notes (markdown)
- `assets[]`: Array of uploaded files
  - `name`: "ItemManager_Setup_v1.6.1.exe"
  - `browser_download_url`: Direct download link

## Security Considerations

### GitHub Token:
- **Stored encrypted** in user settings
- **Minimal permissions** - only `public_repo` or `repo`
- **Optional** - works without token for public repos
- **User-controlled** - can be changed/removed

### Download Security:
- **HTTPS only** - GitHub CDN uses HTTPS
- **File verification** - checks file size after download
- **Temp folder** - uses Windows temp directory
- **User approval** - requires confirmation before installing

## Testing

### Test Update Check:
1. Set current version to older (e.g., 1.0.0)
2. Create a release on GitHub (e.g., 1.6.1)
3. Run app
4. Should show update notification

### Test Download:
1. Click "Yes" to download
2. Progress bar should show download
3. Installer should download to temp folder
4. Should prompt to install

### Test Installation:
1. Click "OK" to install
2. App should exit
3. Installer should run
4. After install, new version should run

## Troubleshooting

### "Unable to check for updates"
**Cause:** Network error or GitHub API issue  
**Fix:** Check internet connection, try again later

### "No installer found in release"
**Cause:** Release doesn't have .exe file attached  
**Fix:** Ensure installer is uploaded to release as asset

### "403 Forbidden" error
**Cause:** API rate limit or private repo without token  
**Fix:** Add GitHub PAT to settings

### "Update available but download fails"
**Cause:** Network issue or invalid download URL  
**Fix:** Download installer manually from GitHub releases page

## Benefits

? **Automatic updates** - Users always have latest version  
? **Easy deployment** - Just create GitHub release  
? **No web server needed** - Uses GitHub infrastructure  
? **Private repo support** - Works with private repos  
? **User control** - Users can enable/disable updates  
? **Seamless experience** - Download and install in one click  

## Files Added

1. `ItemManager\UpdateChecker.cs` - Update check logic
2. `ItemManager\Properties\Settings.settings` - Settings updated
3. `MainWindow.xaml` - Menu item added
4. `MainWindow.xaml.cs` - Update check integration
5. `Views\UpdateSettingsDialog.xaml` (optional) - Settings UI

## Next Steps

1. **Update Settings.settings** - Add three new settings (manual in VS)
2. **Create GitHub PAT** - For private repo access
3. **Add menu item** - Help ? Check for Updates
4. **Add startup check** - Call CheckForUpdatesAsync in constructor
5. **Test** - Create test release on GitHub
6. **Deploy** - Users will automatically get updates!

---

**Version:** 1.6.1+  
**Status:** Ready to implement  
**Estimated time:** 30 minutes
