# ?? CHANGELOG

All notable changes to ItemManager will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.4.1] - 2025-01-XX

### Fixed
- **Image Update File Locking** - Fixed "file in use" error when updating item images with webcam
  - Images are now properly released before saving new ones
  - Added garbage collection to ensure file handles are freed
  - Improved error handling with user feedback
- **Thumbnail Refresh** - DataGrid thumbnails now update immediately after saving
  - Force refresh of DataGrid items after image updates
  - Ensures users see the latest image without manual refresh
- **Image Loading** - Improved bitmap loading to prevent file locks
  - All images now use BitmapCacheOption.OnLoad
  - Bitmaps are frozen to ensure thread-safety
  - Proper cleanup of image sources before loading new ones

### Improved
- **Memory Management** - Better cleanup of image resources prevents memory leaks
- **Error Handling** - Clear user feedback when image saving fails

---

## [1.4.0] - 2025-01-XX

### Added
- **Autocomplete Search Feature** - Smart suggestions for Name, Company, Location, and Category fields
  - Suggestions appear as you type (after 1 character)
  - Press Tab to complete with highlighted suggestion
  - Navigate with Up/Down arrow keys
  - Press Enter or click to select
  - Shows up to 10 relevant suggestions from existing inventory
- **No-OCR Installer Option** - New lightweight installer without OCR functionality
  - CreateInstallerWithoutOCR.ps1 script
  - Significantly smaller installer size (~3.78 MB vs ~150-250 MB)
  - Faster installation with no OCR setup required
  - Perfect for users who don't need text scanning
- **Installer Documentation** - Comprehensive README.md in Installers/App folder
  - Comparison of both installer options
  - Feature comparison table
  - Installation instructions
  - Troubleshooting guide

### Changed
- **Version Number** - Updated from 1.3.1 to 1.4.0
- **Installer Filenames** - Updated to reflect new version
  - ItemManager_App_v1.4.0.exe (Standard with OCR)
  - ItemManager_NoOCR_v1.4.0.exe (Lightweight without OCR)

### Improved
- **User Experience** - Autocomplete reduces typing and ensures consistency
- **Data Entry Speed** - Quick completion of common values
- **Deployment Options** - Two installer variants for different user needs

---

## [1.1.0] - 2025-11-26

### Added
- **Llama 11B Vision OCR** - Switched from 90B to 11B model for laptop compatibility (16GB RAM)
- **Offline Model Support** - Local model loading from C:\llama\LlamaModel
- **Auto-Download Capability** - Model automatically downloads from HuggingFace if not found locally
- **Multi-Path Detection** - Checks multiple locations for model (env variable, C:\llama, Resources folder)
- **Model Status Testing** - Scripts to test and verify local model works
- **Workspace Organization** - Moved 153 docs to docs/ folder, utilities to utilities/, python to python/
- **Download Utilities** - Added DownloadLlamaModel.ps1 and TestLocalModel.ps1
- **Offline Setup Guide** - Complete documentation for offline device setup

### Changed
- **OCR Provider Name** - Updated from "Llama 90B (Python)" to "Llama 11B Vision"
- **Default Model Path** - Changed from C:\llama\Llama-3.2-90B-Vision-Instruct to C:\llama\LlamaModel
- **Installer Output** - Now creates ItemManager_Setup_v1.1.0.exe
- **Copyright Year** - Updated to 2025
- **Git Line Endings** - Configured .gitattributes for proper CRLF/LF handling

### Fixed
- **Installer Checkbox Text** - Shortened model download message to fit without cutoff
- **Model Path Detection** - Fixed path construction logic in extract_text.py
- **Git Warnings** - Eliminated "LF will be replaced by CRLF" warnings
- **Large File Handling** - Added LlamaModel folder to .gitignore

### Documentation
- Created 10+ new documentation files
- Organized all docs into docs/ folder
- Added README files for python/, utilities/, and old_installers/ folders
- Comprehensive offline model setup guide
- Model path fix documentation

---

## [1.0.0] - 2025-11-XX

### Initial Release
- Inventory management system
- Excel-based data storage
- Image management and display
- Webcam integration
- OCR text extraction with Tesseract
- Category management
- Item editing and deletion
- Search and filter capabilities
- Dark/Light theme support
- Help tab with documentation
- NSIS installer

---

## Version Numbering

**Format:** MAJOR.MINOR.PATCH

- **MAJOR** version: Incompatible API changes or major feature overhaul
- **MINOR** version: New features added in backward-compatible manner
- **PATCH** version: Backward-compatible bug fixes

### When to Increment:

**MAJOR (X.0.0):**
- Complete UI redesign
- Breaking changes to data format
- Major architecture changes
- Removal of major features

**MINOR (1.X.0):**
- New OCR providers
- New major features
- Significant improvements
- New integrations

**PATCH (1.1.X):**
- Bug fixes
- Performance improvements
- Minor UI tweaks
- Documentation updates

---

## Planned for Future Versions

### [1.2.0] - Potential Features
- [ ] Remove OCR provider dropdown (use single Llama provider)
- [ ] Model status indicator with test button
- [ ] Automatic model testing on startup
- [ ] Enhanced error messages
- [ ] Model download progress indicator

### [1.1.1] - Potential Bug Fixes
- [ ] Any reported issues from 1.1.0
- [ ] Performance optimizations
- [ ] Minor UI improvements

---

## Links

- [GitHub Repository](https://github.com/vigilantmaster/ItemManager)
- [Documentation](docs/README.md)
- [Installation Guide](docs/NSIS_QUICK_START.md)
- [OCR Setup Guide](docs/LLAMA_11B_LAPTOP_SWITCH.md)

---

**Last Updated:** November 26, 2025
