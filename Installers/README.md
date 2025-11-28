# ItemManager Installers

## ?? Single Installer System

**We now have ONE installer that does everything!**

### ?? The Installer:

**File:** `Installers/App/ItemManager_App_v1.1.0.exe`

**What it includes:**
- ? ItemManager application
- ? .NET 8 Desktop Runtime
- ? OCR dependency checker (YOLO/EasyOCR setup)
- ? EasyOCR models (optional ~100 MB, if downloaded beforehand)

### ?? How to Build:

**Basic Installer (no models bundled):**
```powershell
.\Installers\App\CreateAppInstaller.ps1
```
- Installer size: ~65 MB
- Models download on first use

**With Bundled Models (recommended for offline):**
```powershell
# Step 1: Download models to Resources (one time)
.\utilities\DownloadEasyOcrModels.ps1

# Step 2: Build installer
.\Installers\App\CreateAppInstaller.ps1
```
- Installer size: ~165 MB
- No downloads needed on target machine
- Works completely offline

### ? What Was Removed:

**Old System (Complex):**
- ? Separate Model installer (~20 GB Llama)
- ? Combined launcher script
- ? BuildBothInstallers.ps1
- ? BuildAllInstallers.ps1
- ? CreateSinglePackage.ps1

**New System (Simple):**
- ? ONE installer for everything
- ? YOLO/EasyOCR instead of Llama
- ? Much smaller (~100 MB models vs 20 GB)
- ? Much faster (2-3 seconds vs 60+ seconds)
- ? Optional model bundling

### ?? Deployment:

**Offline Environment:**
1. Download EasyOCR models
2. Build installer with models
3. Deploy ~165 MB installer
4. Works completely offline

**Online Environment:**
1. Build basic installer
2. Deploy ~65 MB installer
3. Models download on first use

### ?? OCR System:

**Primary:** YOLO + EasyOCR
- Fast (2-3 seconds)
- Accurate (95%+)
- Offline capable
- Small models (~100 MB)

**Fallback:** Tesseract
- Always available
- Basic accuracy
- Completely offline

**Removed:** Llama 3.2 11B Vision
- Too slow (60+ seconds)
- Too large (20 GB)
- Timeout issues
- Not suitable for quick scans

### ?? Folder Structure:

```
Installers/
??? App/
    ??? CreateAppInstaller.ps1  ? Main build script
    ??? ItemManager_App_v1.1.0.exe  ? Generated installer
    ??? Temp/  ? Build artifacts (auto-deleted)
```

### ?? Utilities:

```
utilities/
??? DownloadEasyOcrModels.ps1  ? Download models to Resources
??? CheckAndInstallOcrDependencies.ps1  ? Included in installer
??? InstallOcrDependencies.ps1  ? Legacy (kept for reference)
```

### ? Benefits:

- **Simple:** One installer, one command
- **Fast:** YOLO OCR is 30x faster
- **Small:** 100 MB vs 20 GB models
- **Flexible:** With or without bundled models
- **Offline:** Works without internet (if models bundled)

---

**For more details, see:** `docs/EASYOCR_MODEL_BUNDLING_COMPLETE.md`
