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
    Write-Host "   Install with: winget install Oracle.JavaRuntimeEnvironment" -ForegroundColor Yellow
    exit 1
}

# Check BFG
Write-Host "`n2?? Checking BFG..." -ForegroundColor Yellow
if (Test-Path $BfgPath) {
    Write-Host "   ? BFG found at: $BfgPath" -ForegroundColor Green
} else {
    Write-Host "   ?? BFG not found. Downloading..." -ForegroundColor Yellow
    
    $bfgDir = Split-Path $BfgPath
    if (-not (Test-Path $bfgDir)) {
        mkdir $bfgDir -Force | Out-Null
    }
    
    $url = "https://repo1.maven.org/maven2/com/madgag/bfg/1.14.0/bfg-1.14.0.jar"
    try {
        Invoke-WebRequest -Uri $url -OutFile $BfgPath -UseBasicParsing
        
        if (Test-Path $BfgPath) {
            $size = (Get-Item $BfgPath).Length / 1MB
            Write-Host "   ? BFG downloaded successfully ($([math]::Round($size, 2)) MB)" -ForegroundColor Green
        } else {
            throw "Download completed but file not found"
        }
    } catch {
        Write-Host "   ? Download failed: $_" -ForegroundColor Red
        Write-Host "   Please download manually from: https://rtyley.github.io/bfg-repo-cleaner/" -ForegroundColor Yellow
        exit 1
    }
}

# Check repository exists
Write-Host "`n3?? Checking repository..." -ForegroundColor Yellow
if (-not (Test-Path $RepoPath)) {
    Write-Host "   ? Repository not found at: $RepoPath" -ForegroundColor Red
    exit 1
}
Write-Host "   ? Repository found" -ForegroundColor Green

# Calculate current size
$currentSize = (Get-ChildItem -Path "$RepoPath\.git" -Recurse -File -ErrorAction SilentlyContinue | 
                Measure-Object -Property Length -Sum).Sum / 1MB
Write-Host "   ?? Current repository size: $([math]::Round($currentSize, 2)) MB" -ForegroundColor Cyan

# Backup
Write-Host "`n4?? Creating backup..." -ForegroundColor Yellow
$backupPath = "${RepoPath}_BACKUP_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
try {
    Copy-Item -Path $RepoPath -Destination $backupPath -Recurse -Force
    Write-Host "   ? Backup created at: $backupPath" -ForegroundColor Green
} catch {
    Write-Host "   ? Backup failed: $_" -ForegroundColor Red
    Write-Host "   Continue anyway? (y/n)" -ForegroundColor Yellow
    $response = Read-Host
    if ($response -ne 'y') {
        exit 1
    }
}

# Navigate to repo
Set-Location $RepoPath

# Check for uncommitted changes
Write-Host "`n5?? Checking for uncommitted changes..." -ForegroundColor Yellow
$gitStatus = git status --porcelain
if ($gitStatus) {
    Write-Host "   ?? You have uncommitted changes:" -ForegroundColor Yellow
    Write-Host $gitStatus
    Write-Host "   Commit or stash them first? (y/n)" -ForegroundColor Yellow
    $response = Read-Host
    if ($response -eq 'y') {
        Write-Host "   Stashing changes..." -ForegroundColor Yellow
        git stash save "BFG cleanup backup - $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    }
}

# Run BFG
Write-Host "`n6?? Running BFG (removing files > ${SizeLimitMB}MB)..." -ForegroundColor Yellow
Write-Host "   This may take a few minutes..." -ForegroundColor Cyan

try {
    java -jar $BfgPath --strip-blobs-bigger-than ${SizeLimitMB}M .
    Write-Host "   ? BFG completed" -ForegroundColor Green
} catch {
    Write-Host "   ? BFG failed: $_" -ForegroundColor Red
    exit 1
}

# Clean up
Write-Host "`n7?? Cleaning up git references..." -ForegroundColor Yellow
Write-Host "   Expiring reflog..." -ForegroundColor Cyan
git reflog expire --expire=now --all

Write-Host "   Running garbage collection (this may take a while)..." -ForegroundColor Cyan
git gc --prune=now --aggressive

# Calculate new size
$newSize = (Get-ChildItem -Path ".git" -Recurse -File -ErrorAction SilentlyContinue | 
            Measure-Object -Property Length -Sum).Sum / 1MB
$savings = $currentSize - $newSize

Write-Host "`n? REPOSITORY CLEANED!" -ForegroundColor Green
Write-Host "   ?? Previous size: $([math]::Round($currentSize, 2)) MB" -ForegroundColor Cyan
Write-Host "   ?? New size: $([math]::Round($newSize, 2)) MB" -ForegroundColor Cyan
Write-Host "   ?? Space saved: $([math]::Round($savings, 2)) MB" -ForegroundColor Green

# Check for remaining large files
Write-Host "`n8?? Checking for remaining large files..." -ForegroundColor Yellow
$largeFiles = git rev-list --objects --all | `
    git cat-file --batch-check='%(objecttype) %(objectname) %(objectsize) %(rest)' | `
    Where-Object { $_ -match '^blob' -and [int]($_.Split()[2]) -gt (50 * 1024 * 1024) }

if ($largeFiles) {
    Write-Host "   ?? Some large files still exist:" -ForegroundColor Yellow
    $largeFiles | ForEach-Object {
        $parts = $_.Split()
        $sizeMB = [math]::Round([int]$parts[2] / 1MB, 2)
        $name = $parts[3]
        Write-Host "      - $name ($sizeMB MB)" -ForegroundColor Yellow
    }
    Write-Host "   You may want to run BFG again with a lower size limit." -ForegroundColor Yellow
} else {
    Write-Host "   ? No large files remaining in history!" -ForegroundColor Green
}

# Next steps
Write-Host "`n?? NEXT STEPS:" -ForegroundColor Cyan
Write-Host "   1. Review changes:" -ForegroundColor White
Write-Host "      git log --oneline -5" -ForegroundColor Gray
Write-Host "`n   2. Push to GitHub (REQUIRED):" -ForegroundColor White
Write-Host "      git push origin UI_Improvements --force" -ForegroundColor Gray
Write-Host "`n   3. Backup location:" -ForegroundColor White
Write-Host "      $backupPath" -ForegroundColor Gray

Write-Host "`n?? IMPORTANT:" -ForegroundColor Yellow
Write-Host "   - You MUST use --force when pushing (history was rewritten)" -ForegroundColor Yellow
Write-Host "   - Anyone else working on this branch will need to re-clone" -ForegroundColor Yellow
Write-Host "   - Your backup is safe at the location above" -ForegroundColor Yellow

Write-Host "`n?? Done! Ready to push." -ForegroundColor Green

# Ask if user wants to push now
Write-Host "`nWould you like to push to GitHub now? (y/n): " -ForegroundColor Cyan -NoNewline
$pushNow = Read-Host

if ($pushNow -eq 'y') {
    Write-Host "`n?? Pushing to GitHub..." -ForegroundColor Yellow
    $currentBranch = git branch --show-current
    Write-Host "   Branch: $currentBranch" -ForegroundColor Cyan
    
    try {
        git push origin $currentBranch --force
        Write-Host "`n? Successfully pushed to GitHub!" -ForegroundColor Green
        Write-Host "   You can now create a Pull Request." -ForegroundColor Cyan
    } catch {
        Write-Host "`n? Push failed: $_" -ForegroundColor Red
        Write-Host "   Try manually: git push origin $currentBranch --force" -ForegroundColor Yellow
    }
} else {
    Write-Host "`n?? OK. Push manually when ready:" -ForegroundColor Cyan
    Write-Host "   git push origin $(git branch --show-current) --force" -ForegroundColor Gray
}
