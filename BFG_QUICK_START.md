# ?? BFG QUICK START - 3 SIMPLE STEPS

## ? PREREQUISITES DONE:
- ? `.gitignore` updated with comprehensive exclusions
- ? Ready to clean git history

---

## ?? OPTION 1: RUN THE AUTOMATED SCRIPT (EASIEST)

### Just run this one command:

```powershell
.\CleanRepoWithBFG.ps1
```

**The script will:**
1. ? Check if Java is installed
2. ? Download BFG automatically if needed
3. ? Create a backup of your repository
4. ? Remove all files > 50MB from git history
5. ? Clean up git references
6. ? Show before/after size
7. ? Optionally push to GitHub

**That's it!** The script handles everything.

---

## ?? OPTION 2: MANUAL STEPS (3 COMMANDS)

### 1. Download BFG (one time only):
```powershell
mkdir C:\Tools -ErrorAction SilentlyContinue
Invoke-WebRequest -Uri "https://repo1.maven.org/maven2/com/madgag/bfg/1.14.0/bfg-1.14.0.jar" -OutFile "C:\Tools\bfg.jar"
```

### 2. Run BFG to clean history:
```powershell
cd "C:\Users\vigil\OneDrive\Projects\ItemManager"
java -jar C:\Tools\bfg.jar --strip-blobs-bigger-than 50M .
git reflog expire --expire=now --all
git gc --prune=now --aggressive
```

### 3. Push to GitHub:
```powershell
git push origin UI_Improvements --force
```

---

## ? WHICH OPTION SHOULD I USE?

### Use **Option 1 (Automated Script)** if:
- ? You want the easiest method
- ? You want automatic backup
- ? You want detailed progress messages
- ? You want verification of results

### Use **Option 2 (Manual)** if:
- ? You're comfortable with command line
- ? You want more control
- ? You already have BFG downloaded

---

## ?? WHAT HAPPENS:

**Before:**
- Git history contains large files (180MB+ .bat, 70MB+ .exe)
- Push to GitHub fails with "file size limit exceeded"

**After:**
- Git history cleaned (only code and small files)
- Repository size reduced by ~150-200 MB
- Push to GitHub succeeds ?

---

## ?? HOW LONG DOES IT TAKE?

- **Download BFG:** 5 seconds
- **Run BFG:** 30-60 seconds
- **Clean up git:** 1-2 minutes
- **Push to GitHub:** 2-5 minutes

**Total: ~5 minutes**

---

## ?? IMPORTANT NOTES:

1. **Backup Created Automatically** (with script)
   - Location: `ItemManager_BACKUP_[timestamp]`
   - Safe to delete after successful push

2. **History Rewrite**
   - Large files removed from ALL commits
   - Your current files remain intact
   - Must use `--force` when pushing

3. **No Risk to Code**
   - Only removes large binary files from history
   - All your code changes are preserved
   - `.gitignore` prevents re-adding large files

---

## ? VERIFICATION:

After running, verify success:

```powershell
# Check repository size (should be much smaller)
$size = (Get-ChildItem -Path .git -Recurse -File | Measure-Object -Property Length -Sum).Sum / 1MB
Write-Host "Repository size: $([math]::Round($size, 2)) MB"

# Check for large files in history (should show nothing)
git rev-list --objects --all | `
  git cat-file --batch-check='%(objecttype) %(objectname) %(objectsize) %(rest)' | `
  Where-Object { $_ -match '^blob' -and [int]($_.Split()[2]) -gt 50MB }
```

If no output from second command: **? All large files removed!**

---

## ?? TROUBLESHOOTING:

### "Java not found"
```powershell
winget install Oracle.JavaRuntimeEnvironment
# Or download from: https://www.java.com/en/download/
```

### "Push still fails"
```powershell
# Run BFG with lower size limit
java -jar C:\Tools\bfg.jar --strip-blobs-bigger-than 30M .
git reflog expire --expire=now --all
git gc --prune=now --aggressive
git push origin UI_Improvements --force
```

### "Need to restore backup"
```powershell
# Find your backup
Get-ChildItem "C:\Users\vigil\OneDrive\Projects" | Where-Object { $_.Name -like "*ItemManager_BACKUP*" }

# Restore by renaming
cd "C:\Users\vigil\OneDrive\Projects"
mv ItemManager ItemManager_FAILED
mv ItemManager_BACKUP_[timestamp] ItemManager
```

---

## ?? READY TO START?

### Recommended: Run the automated script
```powershell
cd "C:\Users\vigil\OneDrive\Projects\ItemManager"
.\CleanRepoWithBFG.ps1
```

### After successful push:
1. ? Create Pull Request on GitHub
2. ? Review changes
3. ? Merge to main
4. ? Continue development!

---

**Let's clean that repository! ??**
