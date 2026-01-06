# Cleanup-GitWorkflowDocs.ps1
# Removes temporary Git workflow documentation that's already in Git history

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Git Workflow Documentation Cleanup" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Define Git workflow files to remove (already in Git history)
$filesToRemove = @(
    ".\docs\Maintenance\MERGE_COMPLETE.md",
    ".\docs\Maintenance\PULL_REQUEST_CREATED.md"
)

# Files to keep (still useful for development reference)
$filesToKeep = @(
    ".\docs\Maintenance\CHANGELOG.md",
    ".\docs\Maintenance\DOCS_ORGANIZATION_PLAN.md"
)

Write-Host "Files to be removed (already in Git history):" -ForegroundColor Yellow
$removedCount = 0
$notFoundCount = 0

foreach ($file in $filesToRemove) {
    if (Test-Path $file) {
        Write-Host "  ? Removing: $file" -ForegroundColor Red
        try {
            Remove-Item -Path $file -Force
            $removedCount++
            Write-Host "    ? Deleted successfully" -ForegroundColor Green
        }
        catch {
            Write-Host "    ? Error: $_" -ForegroundColor Red
        }
    }
    else {
        Write-Host "  ? Not found: $file (already removed)" -ForegroundColor Gray
        $notFoundCount++
    }
}

Write-Host "`n----------------------------------------" -ForegroundColor Cyan
Write-Host "Files kept (still useful):" -ForegroundColor Yellow

foreach ($file in $filesToKeep) {
    if (Test-Path $file) {
        Write-Host "  ? Keeping: $file" -ForegroundColor Green
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Files removed: $removedCount" -ForegroundColor Green
Write-Host "  Files not found: $notFoundCount" -ForegroundColor Yellow
Write-Host "`nGit workflow documentation cleanup complete!" -ForegroundColor Green

Write-Host "`nWhy these were removed:" -ForegroundColor Cyan
Write-Host "  ? MERGE_COMPLETE.md - Merge already in Git history" -ForegroundColor Gray
Write-Host "  ? PULL_REQUEST_CREATED.md - PR already merged" -ForegroundColor Gray
Write-Host "`nAll this information is preserved in Git commits and GitHub." -ForegroundColor Gray
Write-Host ""
