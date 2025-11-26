# ?? BFG REPO-CLEANER - STEP BY STEP GUIDE

## ? UPDATED .GITIGNORE

Your `.gitignore` now excludes:
- ? `PortableInstaller/`
- ? `SimpleNSIS/`
- ? `InstallerTransferPackage/`
- ? `NSISInstaller/`
- ? All `Prerequisites/*.exe` files (any location)
- ? All `.traineddata` files
- ? All `*_Setup_*.exe` files
- ? All large `.bat` files

---

## ?? STEP 1: DOWNLOAD BFG

### Option A: Direct Download
```powershell
# Create tools directory
mkdir C:\Tools -ErrorAction SilentlyContinue

# Download BFG (using PowerShell)
$url = "https://repo1.maven.org/maven2/com/madgag/bfg/1.14.0/bfg-1.14.0.jar"
$output = "C:\Tools\bfg.jar"
Invoke-WebRequest -Uri $url -OutFile $output

# Verify download
if (Test-Path $output) {
    Write-Host "? BFG downloaded successfully to: $output" -ForegroundColor Green
    $size = (Get-Item $output).Length / 1MB
    Write-Host "   File size: $([math]::Round($size, 2)) MB" -ForegroundColor Cyan
} else {
    Write-Host "? Download failed!" -ForegroundColor Red
}
```

### Option B: Manual Download
1. Go to: https://rtyley.github.io/bfg-repo-cleaner/
2. Click "Download bfg-1.14.0.jar"
3. Save to: `C:\Tools\bfg.jar`

**Verify Java is installed:**
```powershell
java -version
```

If Java is not installed:
- Download from: https://www.java.com/en/download/
- Or use: `winget install Oracle.JavaRuntimeEnvironment`

---

## ?? STEP 2: BACKUP YOUR REPOSITORY

**CRITICAL: Always backup before running BFG!**

```powershell
# Create backup
$source = "C:\Users\vigil\OneDrive\Projects\ItemManager"
$backup = "C:\Users\vigil\OneDrive\Projects\ItemManager_BACKUP_$(Get-Date -Format 'yyyyMMdd_HHmmss')"

Write-Host "?? Creating backup..." -ForegroundColor Yellow
Copy-Item -Path $source -Destination $backup -Recurse -Force
Write-Host "? Backup created at: $backup" -ForegroundColor Green
```

---

## ??? STEP 3: RUN BFG TO REMOVE LARGE FILES

```powershell
cd "C:\Users\vigil\OneDrive\Projects\ItemManager"

# Remove all files larger than 50MB from git history
Write-Host "?? Scanning for files larger than 50MB..." -ForegroundColor Yellow
java -jar C:\Tools\bfg.jar --strip-blobs-bigger-than 50M .

# The output will show:
# - Found X blob(s) to delete
# - Protected commits (HEAD is always protected)
# - Changed commits
```

**What BFG does:**
- ? Removes large files from ALL commit history
- ? Keeps your current working directory intact
- ? Protects the latest commit (HEAD)
- ? Rewrites git history to remove the blobs

---

## ?? STEP 4: CLEAN UP GIT REFERENCES

After BFG removes the large files, you need to clean up git references:

```powershell
# Expire all reflog entries
Write-Host "?? Cleaning up git references..." -ForegroundColor Yellow
git reflog expire --expire=now --all

# Run garbage collection
Write-Host "??? Running garbage collection..." -ForegroundColor Yellow
git gc --prune=now --aggressive

Write-Host "? Repository cleaned!" -ForegroundColor Green
```

**What this does:**
- Removes references to deleted commits
- Prunes unreachable objects
- Compacts the repository
- Reduces repository size significantly

---

## ?? STEP 5: PUSH TO GITHUB

```powershell
# Check current branch
git branch --show-current

# Push with force (required after history rewrite)
Write-Host "?? Pushing to GitHub..." -ForegroundColor Yellow
git push origin UI_Improvements --force

# Or push all branches
# git push origin --all --force
```

**?? Why `--force`?**
- Git history was rewritten
- Remote needs to be overwritten
- This is safe for your feature branch

---

## ? STEP 6: VERIFY SUCCESS

```powershell
# Check repository size
$repoSize = (Get-ChildItem -Path .git -Recurse -File | Measure-Object -Property Length -Sum).Sum / 1MB
Write-Host "?? Repository size: $([math]::Round($repoSize, 2)) MB" -ForegroundColor Cyan

# List remaining large files (should be none)
Write-Host "`n?? Checking for large files in history..." -ForegroundColor Yellow
git rev-list --objects --all | `
  git cat-file --batch-check='%(objecttype) %(objectname) %(objectsize) %(rest)' | `
  Where-Object { $_ -match '^blob' -and [int]($_.Split()[2]) -gt 50MB } | `
  ForEach-Object { $_.Split()[2..3] -join ' - ' }

Write-Host "? If no output above, all large files removed!" -ForegroundColor Green
```

---

## ?? COMPLETE SCRIPT (ALL IN ONE)

Save this as `CleanRepoWithBFG.ps1`:

```powershell
# BFG Repository Cleaner - Complete Script
# Removes large files from git history

param(
    [string]$RepoPath = "C:\Users\vigil\OneDrive\Projects\ItemManager",
    [string]$BfgPath = "C:\Tools\bfg.jar",
    [int]$SizeLimitMB = 50
)

Write-Host "?? BFG Repository Cleaner" -ForegroundColor Cyan
Write-Host "=========================" -ForegroundColor Cyan

# Check Java
Write-Host "`n1?? Checking Java..." -ForegroundColor Yellow
try {
    $javaVersion = java -version 2>&1 | Select-Object -First 1
    Write-Host "   ? Java found: $javaVersion" -ForegroundColor Green
} catch {
    Write-Host "   ? Java not found! Please install Java." -ForegroundColor Red
    exit 1
}

# Check BFG
Write-Host "`n2?? Checking BFG..." -ForegroundColor Yellow
if (Test-Path $BfgPath) {
    Write-Host "   ? BFG found at: $BfgPath" -ForegroundColor Green
} else {
    Write-Host "   ? BFG not found at: $BfgPath" -ForegroundColor Red
    Write-Host "   Downloading BFG..." -ForegroundColor Yellow
    
    mkdir (Split-Path $BfgPath) -ErrorAction SilentlyContinue
    $url = "https://repo1.maven.org/maven2/com/madgag/bfg/1.14.0/bfg-1.14.0.jar"
    Invoke-WebRequest -Uri $url -OutFile $BfgPath
    
    if (Test-Path $BfgPath) {
        Write-Host "   ? BFG downloaded successfully" -ForegroundColor Green
    } else {
        Write-Host "   ? Download failed!" -ForegroundColor Red
        exit 1
    }
}

# Backup
Write-Host "`n3?? Creating backup..." -ForegroundColor Yellow
$backupPath = "${RepoPath}_BACKUP_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
Copy-Item -Path $RepoPath -Destination $backupPath -Recurse -Force
Write-Host "   ? Backup created: $backupPath" -ForegroundColor Green

# Navigate to repo
Set-Location $RepoPath

# Run BFG
Write-Host "`n4?? Running BFG (removing files > ${SizeLimitMB}MB)..." -ForegroundColor Yellow
java -jar $BfgPath --strip-blobs-bigger-than ${SizeLimitMB}M .

# Clean up
Write-Host "`n5?? Cleaning up git references..." -ForegroundColor Yellow
git reflog expire --expire=now --all
git gc --prune=now --aggressive

# Report
Write-Host "`n6?? Repository cleaned!" -ForegroundColor Green
$repoSize = (Get-ChildItem -Path .git -Recurse -File | Measure-Object -Property Length -Sum).Sum / 1MB
Write-Host "   ?? New repository size: $([math]::Round($repoSize, 2)) MB" -ForegroundColor Cyan

# Next steps
Write-Host "`n? NEXT STEPS:" -ForegroundColor Cyan
Write-Host "   1. Review changes: git status" -ForegroundColor White
Write-Host "   2. Push to GitHub: git push origin UI_Improvements --force" -ForegroundColor White
Write-Host "   3. Backup is at: $backupPath" -ForegroundColor White

Write-Host "`n?? Done!" -ForegroundColor Green
```

---

## ?? TROUBLESHOOTING

### Error: "Java not found"
```powershell
# Install Java
winget install Oracle.JavaRuntimeEnvironment

# Or download from: https://www.java.com/en/download/
```

### Error: "Protected commits"
This is normal! BFG protects your current HEAD commit. The large files are removed from history, not from your current working directory.

### Error: "Failed to push"
```powershell
# If push still fails, check what large files remain
git rev-list --objects --all | `
  git cat-file --batch-check='%(objecttype) %(objectname) %(objectsize) %(rest)' | `
  Where-Object { $_ -match '^blob' -and [int]($_.Split()[2]) -gt 50MB }

# Run BFG again with lower size limit
java -jar C:\Tools\bfg.jar --strip-blobs-bigger-than 30M .
git reflog expire --expire=now --all
git gc --prune=now --aggressive
```

---

## ?? EXPECTED RESULTS

**Before BFG:**
- Repository size: ~250+ MB
- Push fails with "File exceeds 100MB limit"

**After BFG:**
- Repository size: ~50-100 MB (depends on code only)
- Push succeeds
- Git history cleaned
- All large installer files removed from history

---

## ? VERIFICATION CHECKLIST

After running BFG and cleaning up:

- [ ] Java is installed and working
- [ ] BFG jar file downloaded
- [ ] Backup created
- [ ] BFG executed successfully
- [ ] Git reflog expired
- [ ] Git gc completed
- [ ] Repository size reduced
- [ ] No files > 50MB in history
- [ ] Push to GitHub succeeds
- [ ] All code changes intact

---

## ?? QUICK COMMANDS

```powershell
# Download BFG
Invoke-WebRequest -Uri "https://repo1.maven.org/maven2/com/madgag/bfg/1.14.0/bfg-1.14.0.jar" -OutFile "C:\Tools\bfg.jar"

# Run BFG
cd "C:\Users\vigil\OneDrive\Projects\ItemManager"
java -jar C:\Tools\bfg.jar --strip-blobs-bigger-than 50M .

# Clean up
git reflog expire --expire=now --all
git gc --prune=now --aggressive

# Push
git push origin UI_Improvements --force
```

---

**Ready to run! Start with Step 1 (Download BFG).** ??
