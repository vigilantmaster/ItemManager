# Create-DocsIndex.ps1
# Creates a master index/README for the docs folder

Write-Host "Creating documentation index..." -ForegroundColor Cyan

$indexContent = @"
# ItemManager Documentation

**Version 1.6.0** | **Complete Documentation Index**

Welcome to the ItemManager documentation! This index provides quick access to all documentation organized by category.

---

## ?? Quick Links

- **[Getting Started](#-getting-started)** - New user guides and quick starts
- **[Installation](#-installation)** - Installer creation and deployment
- **[Features](#-features)** - Feature-specific documentation
- **[Fixes](#-fixes)** - Bug fixes and problem resolutions
- **[Releases](#-releases)** - Version releases and changelogs
- **[Maintenance](#-maintenance)** - Development and maintenance
- **[Reference](#-reference)** - Technical references

---

## ?? Getting Started

Quick start guides and tutorials for new users.

"@

# Function to add directory contents to index
function Add-DirectoryToIndex {
    param(
        [string]$Path,
        [string]$Title,
        [string]$Icon,
        [string]$Description
    )
    
    $script:indexContent += "`n### $Icon $Title`n`n"
    $script:indexContent += "$Description`n`n"
    
    if (Test-Path $Path) {
        $files = Get-ChildItem -Path $Path -Filter "*.md" -File -ErrorAction SilentlyContinue
        
        if ($files.Count -gt 0) {
            foreach ($file in $files | Sort-Object Name) {
                $relativePath = $file.FullName.Replace((Get-Location).Path + "\docs\", "").Replace("\", "/")
                $script:indexContent += "- [$($file.BaseName)](./$relativePath)`n"
            }
        }
        else {
            $script:indexContent += "*No documents in this category yet.*`n"
        }
    }
    else {
        $script:indexContent += "*Category directory not found.*`n"
    }
    
    $script:indexContent += "`n---`n"
}

# Add each category
Add-DirectoryToIndex -Path ".\docs\Getting-Started" -Icon "??" -Title "Getting Started" `
    -Description "Quick start guides, tutorials, and initial setup instructions."

Add-DirectoryToIndex -Path ".\docs\Installation" -Icon "??" -Title "Installation" `
    -Description "Installer creation, deployment guides, and installation troubleshooting."

$indexContent += @"

## ?? Features

Feature-specific documentation organized by area.

### Gemini Value Search

"@

if (Test-Path ".\docs\Features\Gemini") {
    $files = Get-ChildItem -Path ".\docs\Features\Gemini" -Filter "*.md" -File -ErrorAction SilentlyContinue
    foreach ($file in $files | Sort-Object Name) {
        $relativePath = $file.FullName.Replace((Get-Location).Path + "\docs\", "").Replace("\", "/")
        $indexContent += "- [$($file.BaseName)](./$relativePath)`n"
    }
}

$indexContent += @"

### Image Cropping

"@

if (Test-Path ".\docs\Features\Cropping") {
    $files = Get-ChildItem -Path ".\docs\Features\Cropping" -Filter "*.md" -File -ErrorAction SilentlyContinue
    foreach ($file in $files | Sort-Object Name) {
        $relativePath = $file.FullName.Replace((Get-Location).Path + "\docs\", "").Replace("\", "/")
        $indexContent += "- [$($file.BaseName)](./$relativePath)`n"
    }
}

$indexContent += @"

### OCR & Text Recognition

"@

if (Test-Path ".\docs\Features\OCR") {
    $files = Get-ChildItem -Path ".\docs\Features\OCR" -Filter "*.md" -File -ErrorAction SilentlyContinue
    if ($files.Count -gt 0) {
        foreach ($file in $files | Sort-Object Name) {
            $relativePath = $file.FullName.Replace((Get-Location).Path + "\docs\", "").Replace("\", "/")
            $indexContent += "- [$($file.BaseName)](./$relativePath)`n"
        }
    }
    else {
        $indexContent += "*See main docs folder for OCR-related documentation.*`n"
    }
}

$indexContent += @"

### Webcam Integration

"@

if (Test-Path ".\docs\Features\Webcam") {
    $files = Get-ChildItem -Path ".\docs\Features\Webcam" -Filter "*.md" -File -ErrorAction SilentlyContinue
    if ($files.Count -gt 0) {
        foreach ($file in $files | Sort-Object Name) {
            $relativePath = $file.FullName.Replace((Get-Location).Path + "\docs\", "").Replace("\", "/")
            $indexContent += "- [$($file.BaseName)](./$relativePath)`n"
        }
    }
    else {
        $indexContent += "*See main docs folder for webcam-related documentation.*`n"
    }
}

$indexContent += "`n---`n"

Add-DirectoryToIndex -Path ".\docs\Fixes" -Icon "??" -Title "Fixes" `
    -Description "Bug fixes, problem resolutions, and issue documentation."

Add-DirectoryToIndex -Path ".\docs\Releases" -Icon "??" -Title "Releases" `
    -Description "Version release notes, changelogs, and version comparisons."

Add-DirectoryToIndex -Path ".\docs\Maintenance" -Icon "??" -Title "Maintenance" `
    -Description "Development workflows, maintenance guides, and project management."

Add-DirectoryToIndex -Path ".\docs\Reference" -Icon "??" -Title "Reference" `
    -Description "Technical references, API documentation, and troubleshooting guides."

$indexContent += @"

## ?? Additional Documentation

### In Main docs/ Folder

The main docs folder contains extensive historical and feature documentation. Key topics include:

- **OCR & YOLO Integration** - Text recognition and object detection
- **Offline Features** - Offline installation and deployment guides
- **Installer Development** - Historical installer development documentation
- **UI Improvements** - User interface enhancement documentation
- **Webcam Features** - Camera integration and troubleshooting

*Note: Many of these documents are being gradually organized into the category structure above.*

---

## ?? Recommended Reading Path

### New Users
1. [Getting Started](#-getting-started) section
2. [Installation](#-installation) guides
3. Feature documentation for specific needs

### Developers
1. [Maintenance](#-maintenance) section
2. [Reference](#-reference) documentation
3. [Fixes](#-fixes) for problem-solving examples

### Administrators
1. [Installation](#-installation) guides
2. [Releases](#-releases) for version information
3. Feature documentation for deployment planning

---

## ?? Documentation Standards

All documentation in this project follows these standards:
- Markdown format (.md)
- Clear headers and table of contents
- Code examples where applicable
- Version information included
- Last updated dates

---

## ?? Contributing

When adding new documentation:
1. Place in appropriate category folder
2. Use descriptive filenames
3. Include version information
4. Update this index if needed

---

## ?? Support

For issues or questions not covered in documentation:
- Check [Fixes](#-fixes) section for known issues
- Review [Reference](#-reference) for troubleshooting
- See main project README for contact information

---

**Last Updated:** January 2025  
**Documentation Version:** 1.6.0  
**Status:** ? Organized and indexed
"@

# Write the index file
Set-Content -Path ".\docs\README.md" -Value $indexContent -Encoding UTF8

Write-Host "? Documentation index created: .\docs\README.md" -ForegroundColor Green
Write-Host "`nYou can now browse documentation from: .\docs\README.md" -ForegroundColor Cyan
