# Organize-Documentation.ps1
# Organizes all documentation files into the docs folder with proper categories

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Documentation Organization Script" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Create directory structure
Write-Host "Creating directory structure..." -ForegroundColor Yellow

$directories = @(
    ".\docs\Getting-Started",
    ".\docs\Installation",
    ".\docs\Features\Gemini",
    ".\docs\Features\OCR",
    ".\docs\Features\Cropping",
    ".\docs\Features\Webcam",
    ".\docs\Fixes",
    ".\docs\Releases",
    ".\docs\Maintenance",
    ".\docs\Reference"
)

foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -Path $dir -ItemType Directory -Force | Out-Null
        Write-Host "  Created: $dir" -ForegroundColor Green
    }
}

Write-Host "`nMoving documentation files..." -ForegroundColor Yellow

# Define file movements (Source -> Destination)
$fileMoves = @{
    # Getting Started
    "QUICK_START_VALUE_SEARCH.md" = ".\docs\Getting-Started\"
    "EMAIL_CONTACT_QUICK_REF.md" = ".\docs\Getting-Started\"
    "VERSION_UPDATE_QUICKSTART.md" = ".\docs\Getting-Started\"
    
    # Installation
    "INSTALLER_DOCUMENTATION.md" = ".\docs\Installation\"
    "INSTALLER_QUICK_GUIDE.md" = ".\docs\Installation\"
    "INSTALLER_ORGANIZATION_SUMMARY.md" = ".\docs\Installation\"
    "INSTALLER_TEST_OPTIONS.md" = ".\docs\Installation\"
    "FULLY_OFFLINE_INSTALLER_COMPLETE.md" = ".\docs\Installation\"
    "DOWNLOAD_READY_NOW.md" = ".\docs\Installation\"
    "OCR_INSTALLER_FIX_TEST_GUIDE.md" = ".\docs\Installation\"
    "OFFLINE_OCR_QUICK_ANSWER.md" = ".\docs\Installation\"
    
    # Features - Gemini
    "GEMINI_VALUE_SEARCH_FEATURE.md" = ".\docs\Features\Gemini\"
    "GEMINI_API_KEY_MANAGEMENT.md" = ".\docs\Features\Gemini\"
    
    # Features - Cropping
    "CROP_SELECTION_KEEP_FEATURE.md" = ".\docs\Features\Cropping\"
    "CROP_COORDINATE_FIX_COMPLETE.md" = ".\docs\Features\Cropping\"
    
    # Fixes
    "FIND_VALUE_IMAGE_DISPLAY_FIX.md" = ".\docs\Fixes\"
    "ENCODING_ISSUES_FIXED.md" = ".\docs\Fixes\"
    "UI_ENCODING_ISSUES_FIXED.md" = ".\docs\Fixes\"
    "COMBOBOX_SELECTION_BG_FIX_COMPLETE.md" = ".\docs\Fixes\"
    "RESET_BUTTONS_COMPLETE.md" = ".\docs\Fixes\"
    "TEXT_COLOR_VISIBILITY_FIX_COMPLETE.md" = ".\docs\Fixes\"
    "TROUBLESHOOTING_IMAGE_ISSUE.md" = ".\docs\Fixes\"
    
    # Releases
    "VERSION_1.6.0_RELEASE_NOTES.md" = ".\docs\Releases\"
    "VERSION_1.6.0_RELEASE_SUMMARY.md" = ".\docs\Releases\"
    "VERSION_1.6.0_UPDATE_SUMMARY.md" = ".\docs\Releases\"
    "RELEASE_CHECKLIST_v1.6.0.md" = ".\docs\Releases\"
    "VERSION_BUMP_1.5.0_TO_1.6.0.md" = ".\docs\Releases\"
    "VERSION_COMPARISON_1.4.1_TO_1.6.0.md" = ".\docs\Releases\"
    
    # Maintenance
    "CHANGELOG.md" = ".\docs\Maintenance\"
    "MERGE_COMPLETE.md" = ".\docs\Maintenance\"
    "PULL_REQUEST_CREATED.md" = ".\docs\Maintenance\"
    "DOCS_ORGANIZATION_PLAN.md" = ".\docs\Maintenance\"
}

$movedCount = 0
$skippedCount = 0

foreach ($file in $fileMoves.Keys) {
    $source = ".\$file"
    $destination = $fileMoves[$file]
    
    if (Test-Path $source) {
        try {
            Move-Item -Path $source -Destination $destination -Force
            Write-Host "  Moved: $file" -ForegroundColor Green
            $movedCount++
        }
        catch {
            Write-Host "  ERROR: Failed to move $file - $_" -ForegroundColor Red
        }
    }
    else {
        Write-Host "  Skipped: $file (not found in root)" -ForegroundColor Gray
        $skippedCount++
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Files moved: $movedCount" -ForegroundColor Green
Write-Host "  Files skipped: $skippedCount" -ForegroundColor Yellow
Write-Host "`nDocumentation organization complete!" -ForegroundColor Green
Write-Host "`nNext step: Run .\Create-DocsIndex.ps1 to create master index" -ForegroundColor Cyan
Write-Host ""
