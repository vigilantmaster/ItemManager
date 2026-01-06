# Quick Release Commands - Version 1.6.1

## ?? Important: Use Correct Installer Script!

**CORRECT PATH:** `.\Installers\App\CreateSimpleNSISInstaller.ps1`  
**DO NOT USE:** `.\CreateSimpleNSISInstaller.ps1` (root - kept for backwards compatibility only)

---

## Step 1: Create Installer (Manual)
```powershell
# Navigate to correct directory first!
cd Installers\App
.\CreateSimpleNSISInstaller.ps1

# Or run from root with correct path:
.\Installers\App\CreateSimpleNSISInstaller.ps1
```
**Wait for:** `SimpleNSIS\ItemManager_Setup_v1.6.1.exe` to be created

---

## Step 2: Git Commit and Push

### Option A: Copy-Paste All Commands (Recommended)
```bash
git add .
git commit -m "Release v1.6.1: Fix Gemini API and Find Value crop

- Updated Gemini API to use gemini-2.5-flash model with v1 endpoint
- Fixed Find Value crop calculation for accurate second crops
- Added Canvas resize after crop to maintain coordinate system
- Added webcam live feed protection
- Enhanced debug logging for troubleshooting
- Updated version to 1.6.1"
git push origin feature/gemini-value-search
```

### Option B: Step by Step
```bash
# Stage all changes
git add .

# Commit with message
git commit -m "Release v1.6.1: Fix Gemini API and Find Value crop"

# Push to GitHub
git push origin feature/gemini-value-search
```

---

## Step 3: Create GitHub Release

1. **Go to releases page:**
   ```
   https://github.com/vigilantmaster/ItemManager/releases/new
   ```

2. **Fill in details:**
   - **Tag:** `v1.6.1`
   - **Title:** `ItemManager v1.6.1 - Bug Fix Release`
   - **Description:** Copy from `VERSION_1.6.1_RELEASE_NOTES.md`

3. **Upload installer:**
   - Drag and drop: `SimpleNSIS\ItemManager_Setup_v1.6.1.exe`

4. **Click:** "Publish release"

---

## Quick Verification

After push, verify:
```bash
# Check your current branch
git status

# Verify commit was pushed
git log --oneline -1

# Check remote status
git remote -v
```

Should show:
- ? Branch: `feature/gemini-value-search`
- ? Latest commit: "Release v1.6.1..."
- ? Remote: `origin https://github.com/vigilantmaster/ItemManager`

---

## What Gets Pushed

### Files Added/Modified:
- `Directory.Build.props` - Version 1.6.1
- `ItemManager\GeminiHelper.cs` - Gemini 2.5 Flash
- `ItemManager\MainWindow.FindValue.cs` - Crop fixes
- `CreateSimpleNSISInstaller.ps1` - v1.6.1
- `VERSION_1.6.1_RELEASE_NOTES.md` - New
- `RELEASE_CHECKLIST_v1.6.1.md` - New
- `QUICK_RELEASE_v1.6.1.md` - New (this file)

### Installer (Manual Upload):
- `SimpleNSIS\ItemManager_Setup_v1.6.1.exe` - Upload to GitHub Release

---

## Troubleshooting

### If push fails:
```bash
# Pull latest changes first
git pull origin feature/gemini-value-search

# Then push again
git push origin feature/gemini-value-search
```

### If you need to modify the commit message:
```bash
# Amend last commit
git commit --amend

# Force push (only if not shared with others!)
git push origin feature/gemini-value-search --force
```

---

## Summary

1. ? **Build:** Successful (1.6.1)
2. ? **Installer:** Run `CreateSimpleNSISInstaller.ps1`
3. ? **Git Push:** Run commands above
4. ? **GitHub Release:** Create manually with installer

**All files are ready!** Just run the installer script and push! ??
