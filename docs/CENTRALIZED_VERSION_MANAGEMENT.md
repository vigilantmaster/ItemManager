# Centralized Version Management

## Overview
ItemManager uses a centralized version management system where the version is defined once in `Directory.Build.props` and automatically propagated to all parts of the application.

## Single Source of Truth
**File:** `Directory.Build.props` (in the root directory)

```xml
<Project>
  <PropertyGroup>
    <AppVersion>1.4.1</AppVersion>
    <AppVersionMajor>1</AppVersionMajor>
    <AppVersionMinor>4</AppVersionMinor>
    <AppVersionPatch>1</AppVersionPatch>
  </PropertyGroup>
</Project>
```

## How to Update the Version

### Step 1: Update Directory.Build.props
Open `Directory.Build.props` and modify the version numbers:

```xml
<AppVersion>1.5.0</AppVersion>
<AppVersionMajor>1</AppVersionMajor>
<AppVersionMinor>5</AppVersionMinor>
<AppVersionPatch>0</AppVersionPatch>
```

### Step 2: That's It!
All components will automatically use the new version:

? **Application Assembly**
- Version
- AssemblyVersion
- FileVersion

? **Installer Scripts**
- Installer filename (e.g., `ItemManager_NoOCR_v1.5.0.exe`)
- Registry DisplayVersion
- Console output messages

? **UI Display**
- Version text in the application window (reads from assembly)

## Components That Use the Version

### 1. MSBuild Project System
`Directory.Build.props` is automatically imported by MSBuild for all projects in the directory tree.

**File:** `ItemManager/ItemManager.csproj`
- Automatically inherits `<Version>`, `<AssemblyVersion>`, and `<FileVersion>` from `Directory.Build.props`

### 2. Application Runtime
**File:** `ItemManager/MainWindow.xaml.cs`
```csharp
private void LoadVersionInfo()
{
    var version = Assembly.GetExecutingAssembly().GetName().Version;
    if (version != null && TxtVersion != null)
    {
        TxtVersion.Text = $"{version.Major}.{version.Minor}.{version.Build}";
    }
}
```
This reads the version from the assembly metadata, which comes from `Directory.Build.props`.

### 3. Installer Scripts
**File:** `Installers/App/CreateInstallerWithoutOCR.ps1`
```powershell
# Read version from Directory.Build.props
[xml]$buildProps = Get-Content ".\Directory.Build.props"
$appVersion = $buildProps.Project.PropertyGroup.AppVersion
```

The installer script:
- Reads the version from `Directory.Build.props`
- Uses it in the installer filename
- Embeds it in the registry
- Displays it in console output

## Benefits

### ? Single Update Point
- Change the version in ONE place
- No need to hunt through multiple files
- Reduced risk of version mismatches

### ? Consistency
- All components always show the same version
- No manual synchronization required
- Automatic propagation across the entire solution

### ? Less Error-Prone
- Impossible to have different versions in different components
- Build scripts automatically pick up the correct version
- Installers are always named correctly

### ? Easy Automation
- CI/CD pipelines can update a single file
- Version bumping scripts are simpler
- Release process is streamlined

## Verification

After updating the version, verify it propagates correctly:

### 1. Check Build Output
```powershell
dotnet build ItemManager\ItemManager.csproj -c Release
```
Verify the output shows the correct version.

### 2. Check Assembly Info
```powershell
# View assembly version
$dll = "ItemManager\bin\Release\net8.0-windows\ItemManager.dll"
[System.Reflection.Assembly]::LoadFile((Resolve-Path $dll).Path).GetName().Version
```

### 3. Build Installer
```powershell
.\Installers\App\CreateInstallerWithoutOCR.ps1
```
The installer filename should show the correct version.

### 4. Run Application
Launch the app and check the version displayed in the UI.

## Troubleshooting

### Version Not Updating
1. Clean the build: `dotnet clean`
2. Delete `bin` and `obj` folders
3. Rebuild: `dotnet build -c Release`

### Installer Shows Wrong Version
1. Ensure `Directory.Build.props` is in the repository root
2. Check the PowerShell script is reading from the correct path
3. Verify XML parsing is working correctly

## Migration Notes

**Previous System:**
- Version was hardcoded in `ItemManager.csproj`
- Installer scripts had hardcoded version strings
- Required updates in 3+ locations

**Current System:**
- Version defined once in `Directory.Build.props`
- All components read from this single source
- Single update point

## See Also
- [Microsoft Docs: Directory.Build.props](https://docs.microsoft.com/en-us/visualstudio/msbuild/customize-your-build)
- [Semantic Versioning](https://semver.org/)
- `CHANGELOG.md` for version history
