# Cleanup-GitMessageFiles.ps1
# Removes temporary Git commit message files that are already in Git history

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Git Message Files Cleanup" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

Write-Host "These are temporary Git commit message files." -ForegroundColor Yellow
Write-Host "All commits are already in Git history, so these files are no longer needed.`n" -ForegroundColor Gray

# Find all *_msg.txt and similar Git-related .txt files
$rootMsgFiles = Get-ChildItem -Path . -Filter "*_msg.txt" -File -ErrorAction SilentlyContinue
$rootPrFiles = Get-ChildItem -Path . -Filter "pr_*.txt" -File -ErrorAction SilentlyContinue
$docsMsgFiles = Get-ChildItem -Path ".\docs" -Filter "*_msg.txt" -File -ErrorAction SilentlyContinue

# Combine all message files
$allMsgFiles = @()
$allMsgFiles += $rootMsgFiles
$allMsgFiles += $rootPrFiles
$allMsgFiles += $docsMsgFiles

# Count by location
$rootCount = ($rootMsgFiles.Count + $rootPrFiles.Count)
$docsCount = $docsMsgFiles.Count
$totalCount = $allMsgFiles.Count

Write-Host "Found Git message files:" -ForegroundColor Yellow
Write-Host "  Root directory: $rootCount files" -ForegroundColor White
Write-Host "  docs/ folder: $docsCount files" -ForegroundColor White
Write-Host "  Total: $totalCount files`n" -ForegroundColor Cyan

# Ask for confirmation
Write-Host "These files will be DELETED:" -ForegroundColor Red
Write-Host "  ? All information is preserved in Git commit history" -ForegroundColor Gray
Write-Host "  ? You can view commits with: git log" -ForegroundColor Gray
Write-Host ""

$confirmation = Read-Host "Do you want to delete all $totalCount Git message files? (y/n)"

if ($confirmation -ne 'y') {
    Write-Host "`nCancelled. No files were deleted." -ForegroundColor Yellow
    exit 0
}

Write-Host "`nDeleting files..." -ForegroundColor Yellow

$deletedCount = 0
$failedCount = 0

foreach ($file in $allMsgFiles) {
    try {
        $relativePath = $file.FullName.Replace((Get-Location).Path, ".")
        Remove-Item -Path $file.FullName -Force
        Write-Host "  ? Deleted: $relativePath" -ForegroundColor Green
        $deletedCount++
    }
    catch {
        Write-Host "  ? Failed: $($file.Name) - $_" -ForegroundColor Red
        $failedCount++
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Files deleted: $deletedCount" -ForegroundColor Green
Write-Host "  Files failed: $failedCount" -ForegroundColor $(if ($failedCount -gt 0) { "Red" } else { "Green" })
Write-Host "`nGit message files cleanup complete!" -ForegroundColor Green

Write-Host "`nNote: All commit messages are preserved in Git history" -ForegroundColor Cyan
Write-Host "  View commits: git log --oneline" -ForegroundColor Gray
Write-Host "  View specific commit: git show <commit-hash>" -ForegroundColor Gray
Write-Host ""
