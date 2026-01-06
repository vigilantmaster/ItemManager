# Testing Auto-Update System

## Quick Test - See If Update Check Works

### Test 1: Verify Update Check on Startup

1. **Run the app** (from installed v1.6.1)
2. **Watch for:** Silent background check (no notification expected since you're on latest)
3. **Check debug output** (if running from Visual Studio)

**Expected:** No notification (you're on v1.6.1, which is latest)

---

### Test 2: Manual Update Check (Add to Help Menu)

We need to add a "Check for Updates" menu item so you can manually trigger it.

**Quick code to add to MainWindow.xaml:**

Find the Help menu and add this:
```xml
<MenuItem Header="_Help">
    <MenuItem Header="Check for _Updates..." Click="BtnCheckForUpdates_Click"/>
    <Separator/>
    <MenuItem Header="About _Gemini API..." Click="BtnAboutGemini_Click"/>
    <MenuItem Header="_About" Click="BtnAbout_Click"/>
</MenuItem>
```

Then run the app and click "Check for Updates" - should show "You're on latest version!"

---

### Test 3: Create Fake Update to Trigger Download

To test the full download/install flow:

1. **Edit your local version:**
   - Open `Directory.Build.props`
   - Change version from `1.6.1` to `1.6.0`
   - Save

2. **Rebuild and run:**
   ```powershell
   dotnet build -c Release
   dotnet run --project ItemManager\ItemManager.csproj --configuration Release
   ```

3. **App should detect:**
   - "You're on 1.6.0"
   - "Latest is 1.6.1"
   - Show update notification!

4. **Click "Yes"** to test download (it will download the actual v1.6.1 installer)

---

### Test 4: Check Settings

Verify settings are working:

1. **Open app**
2. **Check in your user settings:**
   - Location: `%APPDATA%\Local\ItemManager\` (or check app.config)
   - Should see: `CheckForUpdatesOnStartup = True`

---

## What You Should See

### On Startup (v1.6.1):
```
[Debug] Checking for updates...
[Debug] Latest version: 1.6.1
[Debug] Current version: 1.6.1
[Debug] No update available
```

### On Startup (if you fake v1.6.0):
```
[Debug] Checking for updates...
[Debug] Latest version: 1.6.1
[Debug] Current version: 1.6.0
[Update Dialog appears]
"New version available: 1.6.1
Would you like to download and install?"
[Yes] [No]
```

### After Clicking "Yes":
```
[Progress Window]
"Downloading update... 45%"

[After Download]
"Download complete! Install now?"
[OK] [Cancel]

[After OK]
App exits ? Installer runs ? v1.6.1 installed
```

---

## Troubleshooting

### No Update Notification?
- Check: `CheckForUpdatesOnStartup` in Settings
- Check: Internet connection
- Check: GitHub token (optional, but helps)

### Can't Manually Check?
- Need to add "Check for Updates" menu item (see code above)
- Event handler `BtnCheckForUpdates_Click` is already in MainWindow.xaml.cs

### Download Fails?
- Check: GitHub release has installer attached
- Check: Installer is public (or GitHub token configured)

---

## Next: Add Gemini Help

After testing auto-update, we'll add:
1. Help menu item for Gemini setup
2. Dialog explaining how to get API key
3. Link to setup guide

See next document for Gemini Help implementation!
