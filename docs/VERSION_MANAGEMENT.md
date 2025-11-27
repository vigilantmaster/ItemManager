# ?? VERSION MANAGEMENT GUIDE

## ?? Current Version: **1.1.0**

---

## ?? How to Update Version Number

### When Making Changes:

**1. Determine Version Type:**
- **Bug Fix?** ? Increment PATCH (1.1.0 ? 1.1.1)
- **New Feature?** ? Increment MINOR (1.1.0 ? 1.2.0)
- **Breaking Change?** ? Increment MAJOR (1.1.0 ? 2.0.0)

**2. Update These Files:**

#### A. `ItemManager/ItemManager.csproj`
```xml
<Version>1.1.0</Version>
<AssemblyVersion>1.1.0.0</AssemblyVersion>
<FileVersion>1.1.0.0</FileVersion>
```

#### B. `CreateSimpleNSISInstaller.ps1` (3 locations)
```powershell
# Line ~93
OutFile "ItemManager_Setup_v1.1.0.exe"

# Line ~237
WriteRegStr HKCU "..." "DisplayVersion" "1.1.0"

# Line ~262-270 (success message)
if (Test-Path "$outputPath\ItemManager_Setup_v1.1.0.exe") {
    $size = (Get-Item "$outputPath\ItemManager_Setup_v1.1.0.exe").Length / 1MB
    Write-Host "  File: ItemManager_Setup_v1.1.0.exe"
    Write-Host "  Location: $outputPath\ItemManager_Setup_v1.1.0.exe"
    Start-Process explorer.exe -ArgumentList "/select,`"$((Resolve-Path $outputPath).Path)\ItemManager_Setup_v1.1.0.exe`""
}
```

#### C. `CHANGELOG.md`
Add new section at top:
```markdown
## [1.X.X] - YYYY-MM-DD

### Added
- New feature description

### Changed
- Modified feature description

### Fixed
- Bug fix description
```

**3. Commit with Version Tag:**
```powershell
git add ItemManager/ItemManager.csproj CreateSimpleNSISInstaller.ps1 CHANGELOG.md
git commit -m "Bump version to 1.X.X

- Description of changes
- What's new
- What was fixed"

git tag -a v1.X.X -m "Version 1.X.X"
git push origin UI_Improvements
git push origin v1.X.X
```

---

## ?? VERSION UPDATE CHECKLIST

When releasing a new version:

- [ ] **Update Version Numbers**
  - [ ] ItemManager.csproj (Version, AssemblyVersion, FileVersion)
  - [ ] CreateSimpleNSISInstaller.ps1 (OutFile, DisplayVersion, success paths)
  - [ ] CHANGELOG.md (add new version section)

- [ ] **Test Build**
  - [ ] `dotnet build ItemManager\ItemManager.csproj -c Release`
  - [ ] Verify version in app (Help tab shows correct version)
  - [ ] Build installer: `.\CreateSimpleNSISInstaller.ps1`
  - [ ] Verify installer filename: `ItemManager_Setup_vX.X.X.exe`

- [ ] **Test Installer**
  - [ ] Install on clean system or VM
  - [ ] Check Programs & Features shows correct version
  - [ ] Test application functionality
  - [ ] Test uninstaller

- [ ] **Update Documentation**
  - [ ] Update README.md with new features
  - [ ] Add migration guide if needed
  - [ ] Update screenshots if UI changed

- [ ] **Commit and Tag**
  - [ ] Commit version bump
  - [ ] Create git tag: `git tag -a vX.X.X -m "Version X.X.X"`
  - [ ] Push commits: `git push origin branch-name`
  - [ ] Push tags: `git push origin vX.X.X`

- [ ] **Release**
  - [ ] Create GitHub release
  - [ ] Upload installer .exe
  - [ ] Copy CHANGELOG entry to release notes

---

## ?? SEMANTIC VERSIONING EXPLAINED

### Format: **MAJOR.MINOR.PATCH**

```
   1  .  1  .  0
   ?     ?     ?
   ?     ?     ???? PATCH: Bug fixes
   ?     ?????????? MINOR: New features (backward-compatible)
   ???????????????? MAJOR: Breaking changes
```

### Examples:

**PATCH (1.1.0 ? 1.1.1):**
- Fixed crash when loading corrupted images
- Fixed typo in Help tab
- Performance improvement in Excel export
- Minor UI adjustment

**MINOR (1.1.0 ? 1.2.0):**
- Added new OCR provider
- Added backup/restore feature
- New keyboard shortcuts
- Enhanced search functionality
- New settings page

**MAJOR (1.1.0 ? 2.0.0):**
- Complete UI redesign
- Changed data storage format (Excel ? Database)
- Removed old OCR providers
- New application architecture
- .NET 9 upgrade

---

## ?? VERSION HISTORY

| Version | Date | Description |
|---------|------|-------------|
| **1.1.0** | 2025-11-26 | Llama 11B Vision, offline support, workspace organization |
| **1.0.0** | 2025-11-XX | Initial release with Tesseract OCR, webcam, Excel storage |

---

## ?? QUICK VERSION BUMP COMMANDS

### For Bug Fixes (1.1.0 ? 1.1.1):
```powershell
# Update version in files (manually)
# Then:
git add ItemManager/ItemManager.csproj CreateSimpleNSISInstaller.ps1 CHANGELOG.md
git commit -m "Bump version to 1.1.1 - Bug fixes"
git tag -a v1.1.1 -m "Version 1.1.1 - Bug fixes"
git push origin UI_Improvements && git push origin v1.1.1
```

### For New Features (1.1.0 ? 1.2.0):
```powershell
# Update version in files (manually)
# Then:
git add ItemManager/ItemManager.csproj CreateSimpleNSISInstaller.ps1 CHANGELOG.md
git commit -m "Bump version to 1.2.0 - New features"
git tag -a v1.2.0 -m "Version 1.2.0 - Feature release"
git push origin UI_Improvements && git push origin v1.2.0
```

---

## ?? AUTOMATION SCRIPT (Future)

Consider creating `BumpVersion.ps1`:
```powershell
param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('major','minor','patch')]
    [string]$Type
)

# Parse current version
# Increment based on type
# Update all files
# Commit and tag
# Push
```

---

## ?? BEST PRACTICES

1. **Always update CHANGELOG.md** with each version
2. **Tag releases in git** for easy rollback
3. **Test installer** before releasing
4. **Keep version numbers synchronized** across all files
5. **Document breaking changes** clearly
6. **Use release branches** for stable versions
7. **Keep main branch** for development

---

## ?? FILES CONTAINING VERSION NUMBERS

1. `ItemManager/ItemManager.csproj` (3 places)
2. `CreateSimpleNSISInstaller.ps1` (5 places)
3. `CHANGELOG.md` (version history)
4. `README.md` (optional - current version badge)

**Always check all these files when bumping version!**

---

## ? CURRENT VERSION STATUS

**Version:** 1.1.0  
**Date:** November 26, 2025  
**Status:** ? Updated and committed  
**Installer:** ItemManager_Setup_v1.1.0.exe  
**Branch:** UI_Improvements  

---

**Last Updated:** November 26, 2025  
**Next Version:** 1.1.1 (bug fixes) or 1.2.0 (new features)
