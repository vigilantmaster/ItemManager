# Add Help Menu Items - Instructions

## Current Situation

The Help tab exists but it's a TabItem with content, not a Menu with menu items.

## Two Options:

### Option 1: Add to existing Help Tab Content (Recommended)

Add these sections to the Help tab's ScrollViewer content:

```xml
<!-- Add this after the "About ItemManager" section in Help tab -->

<!-- Auto-Update Help -->
<Border BorderBrush="#4CAF50" 
        BorderThickness="2" 
        Background="#334CAF50"
        Padding="15"
        Margin="0,0,0,20">
    <StackPanel>
        <TextBlock Text="?? Automatic Updates" 
                   FontSize="18" 
                   FontWeight="Bold"
                   Foreground="#4CAF50"
                   Margin="0,0,0,15"/>
        
        <TextBlock TextWrapping="Wrap" 
                   FontSize="12"
                   Foreground="{DynamicResource ForegroundBrush}"
                   LineHeight="20">
            <Run FontWeight="Bold">How it works:</Run>
            <LineBreak/>
            • ItemManager checks GitHub for new versions on startup
            <LineBreak/>
            • You'll be notified when updates are available
            <LineBreak/>
            • Click "Yes" to download and install automatically
            <LineBreak/>
            <LineBreak/>
            <Run FontWeight="Bold">Manual Check:</Run>
            <LineBreak/>
            Click the button below to check for updates now
        </TextBlock>
        
        <Button x:Name="BtnCheckForUpdatesHelp"
                Content="?? Check for Updates Now"
                Height="40"
                Margin="0,15,0,0"
                Click="BtnCheckForUpdates_Click"
                Background="#4CAF50"
                Foreground="White"
                FontWeight="Bold"/>
    </StackPanel>
</Border>

<!-- Gemini API Help -->
<Border BorderBrush="#2196F3" 
        BorderThickness="2" 
        Background="#332196F3"
        Padding="15"
        Margin="0,0,0,20">
    <StackPanel>
        <TextBlock Text="?? Google Gemini - Find Item Values" 
                   FontSize="18" 
                   FontWeight="Bold"
                   Foreground="#2196F3"
                   Margin="0,0,0,15"/>
        
        <TextBlock TextWrapping="Wrap" 
                   FontSize="12"
                   Foreground="{DynamicResource ForegroundBrush}"
                   LineHeight="20">
            <Run FontWeight="Bold">What is Gemini?</Run>
            <LineBreak/>
            Google Gemini is an AI that can analyze product images and find their market value online.
            <LineBreak/>
            <LineBreak/>
            <Run FontWeight="Bold">How to use:</Run>
            <LineBreak/>
            1? Get a free API key from Google AI Studio
            <LineBreak/>
            2? Enter the key in Tools tab ? Gemini Settings
            <LineBreak/>
            3? Go to Find Value tab
            <LineBreak/>
            4? Take/load product image
            <LineBreak/>
            5? Click "Search for Value"
            <LineBreak/>
            6? Get instant price estimates!
            <LineBreak/>
            <LineBreak/>
            <Run FontWeight="Bold">Get your FREE API key:</Run>
            <LineBreak/>
            Visit: https://aistudio.google.com/app/apikey
            <LineBreak/>
            <LineBreak/>
            <Run FontWeight="Bold">Features:</Run>
            <LineBreak/>
            • Identifies products from images
            <LineBreak/>
            • Provides market value estimates
            <LineBreak/>
            • Gives price ranges (low-high)
            <LineBreak/>
            • Answers follow-up questions
            <LineBreak/>
            <LineBreak/>
            <Run FontWeight="Bold">Free Tier Limits:</Run>
            <LineBreak/>
            • 15 requests per minute
            <LineBreak/>
            • 1,500 requests per day
            <LineBreak/>
            • No credit card required
        </TextBlock>
        
        <Button x:Name="BtnOpenGeminiSetup"
                Content="?? Open Gemini Setup (Tools Tab)"
                Height="40"
                Margin="0,15,0,0"
                Click="BtnOpenGeminiSetup_Click"
                Background="#2196F3"
                Foreground="White"
                FontWeight="Bold"/>
        
        <Button x:Name="BtnGoToGeminiSite"
                Content="?? Get API Key from Google"
                Height="40"
                Margin="0,10,0,0"
                Click="BtnGoToGeminiSite_Click"
                Background="{DynamicResource AccentBrush}"
                Foreground="White"/>
    </StackPanel>
</Border>
```

### Event Handlers to Add (MainWindow.xaml.cs):

```csharp
// Auto-update button (already exists)
private async void BtnCheckForUpdates_Click(object sender, RoutedEventArgs e)
{
    await CheckForUpdatesAsync(silent: false);
}

// Navigate to Gemini setup in Tools tab
private void BtnOpenGeminiSetup_Click(object sender, RoutedEventArgs e)
{
    // Switch to Tools tab and scroll to Gemini section
    MainTabControl.SelectedIndex = 3; // Tools tab index
    MessageBox.Show("Scroll down to find 'Google Gemini OCR Settings' section.", 
        "Navigate to Gemini Setup", MessageBoxButton.OK, MessageBoxImage.Information);
}

// Open Google AI Studio in browser
private void BtnGoToGeminiSite_Click(object sender, RoutedEventArgs e)
{
    try
    {
        System.Diagnostics.Process.Start(new System.Diagnostics.ProcessStartInfo
        {
            FileName = "https://aistudio.google.com/app/apikey",
            UseShellExecute = true
        });
    }
    catch (Exception ex)
    {
        MessageBox.Show($"Could not open browser: {ex.Message}\n\nPlease visit:\nhttps://aistudio.google.com/app/apikey", 
            "Error", MessageBoxButton.OK, MessageBoxImage.Error);
    }
}
```

---

## Testing Auto-Update

To test if auto-update is working:

### Test 1: Check on Startup (Silent)
- App is checking automatically
- Look in debug console for:  
  `[Update] Checking for updates...`
  `[Update] Latest version: 1.6.1`
  `[Update] Current version: 1.6.1`
  `[Update] No update available`

### Test 2: Manual Check
- Add the "Check for Updates" button to Help tab
- Click it
- Should show: "You have the latest version (1.6.1)!"

### Test 3: Simulate Available Update
1. Edit `Directory.Build.props`
2. Change version from `1.6.1` to `1.6.0`
3. Rebuild: `dotnet build -c Release`
4. Run app
5. Should detect v1.6.1 is available
6. Click "Yes" to download (will download real v1.6.1 installer)

### Test 4: Verify Settings
Check that these settings exist and are working:
- `CheckForUpdatesOnStartup` = True
- `GitHubToken` = (empty for public repo)
- `LastUpdateCheck` = (date/time of last check)

---

## Next Steps:

1. **Add the Help sections** (copy XML above into Help tab)
2. **Add event handlers** (copy C# code into MainWindow.xaml.cs)
3. **Build and test**
4. **Run the app and click "Check for Updates"**

This will give users a clear guide on how to:
- Use automatic updates
- Set up Gemini API
- Get their API key

Let me know when you've added these and we can test the auto-update!
