# Documentation Organization Plan

## Overview
This document describes the organization of all documentation files into the `docs` folder with a clear category structure.

---

## ?? Proposed Directory Structure

```
docs/
??? ?? README.md (Index of all documentation)
??? ?? Getting-Started/
?   ??? QUICK_START_VALUE_SEARCH.md
?   ??? Quick guides and tutorials
?   ??? Installation guides
??? ?? Installation/
?   ??? INSTALLER_DOCUMENTATION.md
?   ??? INSTALLER_QUICK_GUIDE.md
?   ??? INSTALLER_ORGANIZATION_SUMMARY.md
?   ??? Installation-specific guides
??? ?? Features/
?   ??? Gemini/
?   ?   ??? GEMINI_VALUE_SEARCH_FEATURE.md
?   ?   ??? GEMINI_API_KEY_MANAGEMENT.md
?   ?   ??? Related Gemini docs
?   ??? OCR/
?   ?   ??? OCR and YOLO documentation
?   ?   ??? Scan workflow guides
?   ??? Cropping/
?   ?   ??? CROP_SELECTION_KEEP_FEATURE.md
?   ?   ??? Cropping-related docs
?   ??? Webcam/
?       ??? Webcam-related documentation
??? ?? Fixes/
?   ??? FIND_VALUE_IMAGE_DISPLAY_FIX.md
?   ??? ENCODING_ISSUES_FIXED.md
?   ??? UI_ENCODING_ISSUES_FIXED.md
?   ??? Other bug fix documentation
??? ?? Releases/
?   ??? VERSION_1.6.0_RELEASE_NOTES.md
?   ??? VERSION_1.6.0_RELEASE_SUMMARY.md
?   ??? RELEASE_CHECKLIST_v1.6.0.md
?   ??? Other version documentation
??? ?? Maintenance/
?   ??? CHANGELOG.md
?   ??? VERSION_MANAGEMENT.md
?   ??? Maintenance guides
??? ?? Reference/
    ??? Technical references
    ??? Troubleshooting guides
```

---

## ?? Category Descriptions

### ?? Getting-Started/
**Purpose:** Quick start guides and initial setup documentation
- New user tutorials
- Quick reference guides
- First-time setup instructions

### ?? Installation/
**Purpose:** Installer creation and deployment documentation
- Installer build scripts documentation
- Deployment guides
- Installation troubleshooting

### ?? Features/
**Purpose:** Feature-specific documentation organized by feature area
- **Gemini/** - Value search and API key management
- **OCR/** - Text recognition and YOLO integration
- **Cropping/** - Image cropping features
- **Webcam/** - Camera integration

### ?? Fixes/
**Purpose:** Bug fix documentation and problem resolutions
- Issue descriptions
- Fix implementations
- Before/after comparisons

### ?? Releases/
**Purpose:** Version releases and changelogs
- Release notes
- Version comparison documents
- Release checklists

### ?? Maintenance/
**Purpose:** Ongoing maintenance and development documentation
- Changelog
- Version management
- Development workflows

### ?? Reference/
**Purpose:** Technical reference and troubleshooting
- API references
- Troubleshooting guides
- Technical deep-dives

---

## ?? File Categorization

### Root ? docs/Getting-Started/
- QUICK_START_VALUE_SEARCH.md
- EMAIL_CONTACT_QUICK_REF.md
- VERSION_UPDATE_QUICKSTART.md

### Root ? docs/Installation/
- INSTALLER_DOCUMENTATION.md
- INSTALLER_QUICK_GUIDE.md
- INSTALLER_ORGANIZATION_SUMMARY.md
- INSTALLER_TEST_OPTIONS.md
- FULLY_OFFLINE_INSTALLER_COMPLETE.md
- DOWNLOAD_READY_NOW.md
- OCR_INSTALLER_FIX_TEST_GUIDE.md
- OFFLINE_OCR_QUICK_ANSWER.md

### Root ? docs/Features/Gemini/
- GEMINI_VALUE_SEARCH_FEATURE.md
- GEMINI_API_KEY_MANAGEMENT.md

### Root ? docs/Features/Cropping/
- CROP_SELECTION_KEEP_FEATURE.md
- CROP_COORDINATE_FIX_COMPLETE.md

### Root ? docs/Fixes/
- FIND_VALUE_IMAGE_DISPLAY_FIX.md
- ENCODING_ISSUES_FIXED.md
- UI_ENCODING_ISSUES_FIXED.md
- COMBOBOX_SELECTION_BG_FIX_COMPLETE.md
- RESET_BUTTONS_COMPLETE.md
- TEXT_COLOR_VISIBILITY_FIX_COMPLETE.md
- TROUBLESHOOTING_IMAGE_ISSUE.md

### Root ? docs/Releases/
- VERSION_1.6.0_RELEASE_NOTES.md
- VERSION_1.6.0_RELEASE_SUMMARY.md
- VERSION_1.6.0_UPDATE_SUMMARY.md
- RELEASE_CHECKLIST_v1.6.0.md
- VERSION_BUMP_1.5.0_TO_1.6.0.md
- VERSION_COMPARISON_1.4.1_TO_1.6.0.md

### Root ? docs/Maintenance/
- CHANGELOG.md
- MERGE_COMPLETE.md
- PULL_REQUEST_CREATED.md

---

## ?? Implementation Steps

1. Create category subdirectories in `docs/`
2. Move files from root to appropriate categories
3. Update internal links in documentation
4. Create master README.md index in docs/
5. Keep critical files in root (README.md if exists)
6. Verify all moves were successful

---

## ?? Files to Keep in Root

- `Directory.Build.props` (build configuration)
- `README.md` (main project readme - if exists)
- `LICENSE` (if exists)
- `.gitignore`
- Build scripts (*.ps1 in Installers/App/)

---

## ? Verification Checklist

- [ ] All .md files organized by category
- [ ] No broken internal links
- [ ] Master index created in docs/README.md
- [ ] Root directory clean of misc documentation
- [ ] Quick reference maintained for common tasks
- [ ] Historical documentation preserved

---

**Created:** January 2025  
**Purpose:** Organization of ItemManager documentation
