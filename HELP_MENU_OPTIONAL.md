# Help Menu - Add "Check for Updates" (Optional)

## ?? Add This to MainWindow.xaml

### Find the Help Menu:
Search for: `<MenuItem Header="_Help"` or `<MenuItem Header="Help"`

### Add This MenuItem:
```xml
<MenuItem Header="_Help">
    <MenuItem Header="Check for _Updates..." Click="BtnCheckForUpdates_Click"/>
    <Separator/>
    <MenuItem Header="_About" Click="BtnAbout_Click"/>
</MenuItem>
```

## ?? Note: This is OPTIONAL

The automatic update system works WITHOUT a menu item:
- ? Checks on startup automatically
- ? Shows notification if update available
- ? User can download/install

Adding the menu item just gives users a way to **manually check** for updates.

## If You Want to Add It Later:

Just add this line to your Help menu:
```xml
<MenuItem Header="Check for _Updates..." Click="BtnCheckForUpdates_Click"/>
```

The event handler (`BtnCheckForUpdates_Click`) is already in `MainWindow.xaml.cs`!

## Current Status:

**Works NOW:**
- ? Auto-check on startup
- ? Notification if update available  
- ? Download and install

**If you add menu item:**
- ? All of the above, PLUS
- ? Manual check anytime from Help menu

---

**Recommendation:** Ship v1.6.1 without menu item, add it in v1.6.2 if desired.

The auto-check on startup is the most important part and that's already working!
