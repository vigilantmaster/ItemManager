# Three-Installer System Implementation Plan

## Architecture:

```
Installers\
??? App\                    (NSIS - 75 MB)
?   ??? ItemManager_App_v1.1.0.exe
?   ??? CreateAppInstaller.ps1
?
??? Model\                  (WiX - 20 GB)
?   ??? ItemManager_Model_v1.1.0.msi
?   ??? CreateModelInstaller.ps1
?
??? Combined\              (Launcher)
    ??? ItemManager_Complete_Setup_v1.1.0.exe
    ??? CreateCombinedLauncher.ps1
```

## Benefits:

1. **App Installer (NSIS):**
   - Quick transfer (75 MB)
   - Fast app updates
   - No model included

2. **Model Installer (WiX):**
   - Handles large files (no 4GB limit)
   - Professional MSI
   - Can be installed separately
   - Reusable across machines

3. **Combined Launcher:**
   - One-click full setup
   - Can skip model if already installed
   - Smart detection
   - Progress tracking

## Deployment Scenarios:

**Scenario 1: Complete Setup**
- Run combined launcher
- Installs app + model automatically

**Scenario 2: App Only**
- Run app installer
- User copies model manually or uses network share

**Scenario 3: Update App**
- Run app installer only
- Model remains untouched

**Scenario 4: Multiple Machines**
- Install app on each
- Install model once on network share
- Set LLAMA_MODEL_PATH environment variable

## Implementation Steps:

1. Create app-only NSIS installer
2. Create WiX project for model
3. Create combined launcher
4. Test all scenarios
5. Update documentation
