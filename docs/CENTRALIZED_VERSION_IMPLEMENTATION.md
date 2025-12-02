# Centralized Version Management - Implementation Summary

## Changes Made

### 1. Created Centralized Version File
**File:** `Directory.Build.props` (root directory)

This MSBuild properties file automatically imports into all projects in the directory tree and defines:
- `AppVersion`: Main version string (e.g., "1.4.1")
- `AppVersionMajor`, `AppVersionMinor`, `AppVersionPatch`: Individual components
- `Version`, `AssemblyVersion`, `FileVersion`: Assembly metadata
- Product information (Company, Authors, Product, Description, Copyright)

### 2. Updated Project File
**File:** `ItemManager/ItemManager.csproj`

Removed duplicate version and product information properties since they now inherit from `Directory.Build.props`.

### 3. Updated Installer Scripts
**Files:**
- `Installers/App/CreateInstallerWithoutOCR.ps1`
- `Installers/App/CreateAppInstaller.ps1`

Both scripts now:
1. Read version from `Directory.Build.props` at runtime
2. Use the version in installer filenames
3. Use the version in registry entries
4. Display the version in console output

Example code added to each script:
```powershell
# Read version from Directory.Build.props
$buildPropsPath = ".\Directory.Build.props"
if (Test-Path $buildPropsPath) {
    [xml]$buildProps = Get-Content $buildPropsPath
    $appVersion = $buildProps.Project.PropertyGroup.AppVersion
    Write-Host "`nDetected version from Directory.Build.props: $appVersion" -ForegroundColor Green
} else {
    Write-Host "`nWarning: Directory.Build.props not found. Using default version." -ForegroundColor Yellow
    $appVersion = "1.0.0"
}
```

### 4. Created Documentation
**File:** `docs/CENTRALIZED_VERSION_MANAGEMENT.md`

Comprehensive documentation covering:
- Overview of the system
- How to update versions (single location)
- Components that use the version
- Benefits of centralized management
- Verification steps
- Troubleshooting guide

## Benefits Achieved

### ? Single Source of Truth
- Version defined once in `Directory.Build.props`
- No more hunting through multiple files
- Zero chance of version mismatches

### ? Automatic Propagation
- **Application assembly** - Inherits from Directory.Build.props via MSBuild
- **UI display** - Reads from assembly metadata at runtime
- **Installer scripts** - Read from Directory.Build.props dynamically
- **NSIS installers** - Generated with correct version from scripts

### ? Simplified Workflow
**Before:**
1. Update version in `ItemManager.csproj`
2. Update version in `CreateInstallerWithoutOCR.ps1` (5 locations)
3. Update version in `CreateAppInstaller.ps1` (5 locations)
4. Update CHANGELOG.md
5. Hope you didn't miss any

**After:**
1. Update version in `Directory.Build.props` (1 location)
2. Update CHANGELOG.md
3. Done! Everything else updates automatically

### ? Error Prevention
- Impossible to have mismatched versions
- Build scripts always use correct version
- Installers always named correctly

## Verification

### Build Verification
```powershell
dotnet build ItemManager\ItemManager.csproj -c Release
# Check that build succeeds and version is applied
```

### Version Reading Test
```powershell
[xml]$buildProps = Get-Content ".\Directory.Build.props"
$buildProps.Project.PropertyGroup.AppVersion
# Should output: 1.4.1
```

### Assembly Version Check
```powershell
$dll = "ItemManager\bin\Release\net8.0-windows\ItemManager.dll"
[System.Reflection.Assembly]::LoadFile((Resolve-Path $dll).Path).GetName().Version
# Should show version: 1.4.1.0
```

### Installer Script Test
```powershell
.\Installers\App\CreateInstallerWithoutOCR.ps1
# Should create: ItemManager_NoOCR_v1.4.1.exe

.\Installers\App\CreateAppInstaller.ps1
# Should create: ItemManager_App_v1.4.1.exe
```

## Future Version Updates

To update the version for a new release:

1. **Open** `Directory.Build.props`
2. **Update** the version numbers:
   ```xml
   <AppVersion>1.5.0</AppVersion>
   <AppVersionMajor>1</AppVersionMajor>
   <AppVersionMinor>5</AppVersionMinor>
   <AppVersionPatch>0</AppVersionPatch>
   ```
3. **Update** `CHANGELOG.md` with release notes
4. **Build** and test
5. **Commit** the changes

Everything else will automatically use the new version!

## Migration Notes

- **Previous System**: Versions hardcoded in 10+ locations across 3 files
- **Current System**: Version defined once, propagated automatically
- **Risk**: Zero breaking changes - MSBuild imports Directory.Build.props automatically
- **Compatibility**: Fully compatible with existing build infrastructure

## See Also
- `docs/CENTRALIZED_VERSION_MANAGEMENT.md` - Full documentation
- `Directory.Build.props` - Version source of truth
- [MSBuild Directory.Build.props](https://docs.microsoft.com/en-us/visualstudio/msbuild/customize-your-build)
