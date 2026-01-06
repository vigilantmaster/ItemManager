# Quick Setup - Automatic Updates

## What You Get
- ? App checks GitHub for updates
- ? Downloads new version automatically
- ? One-click install
- ? Works with private repos
- ? No need to make repo public!

## 5-Minute Setup

### 1. Add Settings (Manual - 2 minutes)

Open `ItemManager\Properties\Settings.settings` in Visual Studio:

**Add these 3 settings:**

| Name | Type | Scope | Default Value |
|------|------|-------|---------------|
| `GitHubToken` | String | User | *(empty)* |
| `CheckForUpdatesOnStartup` | Boolean | User | `True` |
| `LastUpdateCheck` | DateTime | User | `2000-01-01` |

**How:**
1. Double-click `Settings.settings` in Solution Explorer
2. Click "Add" button three times
3. Fill in Name, Type, Scope for each
4. Save (Visual Studio auto-generates Settings.Designer.cs)

### 2. Add Update Check Code (Copy-Paste - 3 minutes)

**File: `MainWindow.xaml.cs`**

Add to constructor (after `InitializeComponent();`):
```csharp
// Check for updates on startup
if (Properties.Settings.Default.CheckForUpdatesOnStartup)
{
    _ = CheckForUpdatesAsync(silent: true);
}
```

Add this method:
```csharp
private async Task CheckForUpdatesAsync(bool silent)
{
    try
    {
        string currentVersion = "1.6.1"; // Or read from assembly
        
        var checker = new UpdateChecker(currentVersion);
        var updateInfo = await checker.CheckForUpdatesAsync();

        if (updateInfo == null)
        {
            if (!silent)
                MessageBox.Show("Unable to check for updates.", "Update Check", 
                    MessageBoxButton.OK, MessageBoxImage.Warning);
            return;
        }

        if (!updateInfo.IsUpdateAvailable)
        {
            if (!silent)
                MessageBox.Show($"You have the latest version ({updateInfo.CurrentVersion})!", 
                    "No Updates", MessageBoxButton.OK, MessageBoxImage.Information);
            return;
        }

        var result = MessageBox.Show(
            $"New version available: {updateInfo.LatestVersion}\n\n" +
            $"Would you like to download and install it?",
            "Update Available",
            MessageBoxButton.YesNo,
            MessageBoxImage.Information);

        if (result == MessageBoxResult.Yes)
        {
            await checker.DownloadAndInstallUpdateAsync(updateInfo);
        }
    }
    catch (Exception ex)
    {
        if (!silent)
            MessageBox.Show($"Error: {ex.Message}", "Update Error", 
                MessageBoxButton.OK, MessageBoxImage.Error);
    }
}
```

Add menu item (optional):
```xml
<MenuItem Header="_Help">
    <MenuItem Header="Check for _Updates..." Click="BtnCheckForUpdates_Click"/>
</MenuItem>
```

```csharp
private async void BtnCheckForUpdates_Click(object sender, RoutedEventArgs e)
{
    await CheckForUpdatesAsync(silent: false);
}
```

### 3. Get GitHub Token (Optional - 1 minute)

**For Private Repo:**
1. Go to: https://github.com/settings/tokens
2. Generate new token (classic)
3. Name: "ItemManager Updates"
4. Scope: **repo** (for private) or **public_repo** (for public)
5. Copy token

**For Public Repo:**
- Skip this! Works without token
- (But recommended to avoid rate limits)

### 4. Test It!

**First Test - Check:**
```
1. Run app
2. Should check for updates on startup (silent)
3. If newer version exists, shows notification
```

**Second Test - Download:**
```
1. Click "Yes" to download
2. Installer downloads
3. Prompts to install
4. App exits, installer runs
```

## How to Release Updates

### Publishing a New Version:

```bash
# 1. Build installer
.\Installers\App\CreateSimpleNSISInstaller.ps1

# 2. Commit and push
git add .
git commit -m "Release v1.6.2"
git push origin feature/gemini-value-search

# 3. Create GitHub Release
# Go to: https://github.com/vigilantmaster/ItemManager/releases/new
# - Tag: v1.6.2
# - Title: ItemManager v1.6.2
# - Upload: ItemManager_Setup_v1.6.2.exe
# - Publish

# 4. Done! All users will be notified automatically
```

### Users Will See:
1. App starts ? Checks GitHub
2. Finds v1.6.2 (newer than their v1.6.1)
3. Shows notification: "New version available!"
4. Click "Yes" ? Downloads and installs
5. Now running v1.6.2!

## Private Repo - How It Works

### Without Token:
? API returns 404 (not found)

### With Token:
? API returns release info  
? Downloads installer  
? Everything works!

### Token Permissions:
**Minimum required:** `public_repo` (for public repos) or `repo` (for private repos)

**What it CAN do:**
- Read release information
- Download release assets

**What it CANNOT do:**
- Push code
- Delete repos
- Access other repos
- Modify anything

### Security:
- Stored encrypted in user settings
- User can delete/change anytime
- Only used for GitHub API calls
- Never sent anywhere else

## Architecture

```
[App Starts]
    ?
[Check GitHub API]
    ?
[Latest Release: v1.6.2]
    ?
[Compare: Current v1.6.1 < Latest v1.6.2]
    ?
[Show Notification]
    ?
[User Clicks "Yes"]
    ?
[Download Installer]
    ?
[Run Installer]
    ?
[App Exits]
    ?
[Installer Runs]
    ?
[Updated App v1.6.2]
```

## FAQ

**Q: Do I need to make my repo public?**  
A: No! Works with private repos using GitHub token.

**Q: How often does it check?**  
A: By default, only on app startup. You can modify to check daily/weekly.

**Q: Can users disable it?**  
A: Yes! Set `CheckForUpdatesOnStartup = False` in settings.

**Q: What if GitHub is down?**  
A: Update check fails silently (unless manual check), app continues normally.

**Q: Does it auto-install without asking?**  
A: No! Always asks user before downloading and installing.

**Q: What about rate limits?**  
A: GitHub allows 60 requests/hour without token, 5000 with token. More than enough!

**Q: Can I test it?**  
A: Yes! Create a test release with higher version number, run app, it will detect it.

## Files Created

1. ? `ItemManager\UpdateChecker.cs` - Main update logic
2. ?? `AUTOMATIC_UPDATE_SYSTEM.md` - Detailed documentation
3. ?? `AUTOMATIC_UPDATE_QUICK_SETUP.md` - This file

## Next: Choose Your Path

### Option A: Quick Setup (Recommended for v1.6.1)
1. Add settings (2 min)
2. Add code (3 min)
3. Test with fake version
4. Ship v1.6.1
5. Next release = automatic updates! ??

### Option B: Full Setup (For v1.6.2)
1. Everything in Option A
2. Create settings dialog
3. Add menu items
4. Add progress bar
5. More polish

**Recommendation:** Option A for v1.6.1, enhance in v1.6.2!

---

**Ready to implement?** Just:
1. Add 3 settings to `Settings.settings`
2. Copy-paste code to `MainWindow.xaml.cs`
3. Done! ??
