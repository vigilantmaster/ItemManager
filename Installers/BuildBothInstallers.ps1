# BuildBothInstallers.ps1
# Master script to build both standalone installers

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Build Both Standalone Installers" -ForegroundColor Cyan
Write-Host "  v1.1.0" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$ErrorActionPreference = "Continue"

# Check prerequisites
Write-Host "Checking prerequisites..." -ForegroundColor Yellow

# Check NSIS
$nsisFound = Test-Path "C:\Program Files (x86)\NSIS\makensis.exe"
if ($nsisFound) {
    Write-Host "? NSIS found" -ForegroundColor Green
} else {
    Write-Host "? NSIS not found!" -ForegroundColor Red
    Write-Host "  Install: https://nsis.sourceforge.io/" -ForegroundColor Gray
}

# Check WiX
$wixFound = $false
if (Test-Path "C:\Program Files (x86)\WiX Toolset v3.14\bin") {
    Write-Host "? WiX Toolset v3.14 found" -ForegroundColor Green
    $wixFound = $true
} elseif (Test-Path "C:\Program Files (x86)\WiX Toolset v3.11\bin") {
    Write-Host "? WiX Toolset v3.11 found" -ForegroundColor Green
    $wixFound = $true
} else {
    Write-Host "? WiX Toolset not found!" -ForegroundColor Red
    Write-Host "  Install: choco install wixtoolset" -ForegroundColor Gray
}

# Check model
$modelFound = Test-Path "ItemManager\Resources\LlamaModel\config.json"
if ($modelFound) {
    $modelFiles = Get-ChildItem "ItemManager\Resources\LlamaModel\model-*.safetensors"
    $modelSize = [math]::Round(($modelFiles | Measure-Object -Property Length -Sum).Sum / 1GB, 2)
    Write-Host "? Model found: $($modelFiles.Count) files, $modelSize GB" -ForegroundColor Green
} else {
    Write-Host "? Model not found (model installer will be skipped)" -ForegroundColor Yellow
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Building Installers" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$results = @{
    AppInstaller = $null
    ModelInstaller = $null
}

# Build App Installer (NSIS)
if ($nsisFound) {
    Write-Host "Building App Installer (NSIS)..." -ForegroundColor Yellow
    Write-Host "This will take ~5 seconds`n" -ForegroundColor Gray
    
    try {
        & ".\Installers\App\CreateAppInstaller.ps1"
        
        if (Test-Path ".\Installers\App\ItemManager_App_v1.1.0.exe") {
            $appSize = [math]::Round((Get-Item ".\Installers\App\ItemManager_App_v1.1.0.exe").Length / 1MB, 2)
            $results.AppInstaller = @{
                Success = $true
                File = "Installers\App\ItemManager_App_v1.1.0.exe"
                Size = "$appSize MB"
            }
            Write-Host "`n? App installer built successfully" -ForegroundColor Green
        } else {
            $results.AppInstaller = @{ Success = $false }
            Write-Host "`n? App installer build failed" -ForegroundColor Red
        }
    } catch {
        $results.AppInstaller = @{ Success = $false }
        Write-Host "`n? App installer build error: $_" -ForegroundColor Red
    }
} else {
    Write-Host "? Skipping app installer (NSIS not found)" -ForegroundColor Yellow
    $results.AppInstaller = @{ Success = $false; Reason = "NSIS not installed" }
}

# Build Model Installer (7-Zip SFX - bypasses WiX 2GB limit)
if ($modelFound) {
    # Check 7-Zip
    $7zipFound = Test-Path "C:\Program Files\7-Zip\7z.exe"
    
    if ($7zipFound) {
        Write-Host "`n========================================" -ForegroundColor Cyan
        Write-Host "Building Model Installer (7-Zip SFX)..." -ForegroundColor Yellow
        Write-Host "This will take 2-5 minutes (20 GB model)`n" -ForegroundColor Gray
        Write-Host "Note: Using 7-Zip SFX instead of WiX (bypasses 2GB file limit)" -ForegroundColor Gray
        
        $buildModel = Read-Host "`nBuild model installer? (y/n)"
        
        if ($buildModel -eq 'y') {
            try {
                & ".\Installers\Model\CreateModelSFX.ps1"
                
                if (Test-Path ".\Installers\Model\ItemManager_Model_v1.1.0.exe") {
                    $modelSize = [math]::Round((Get-Item ".\Installers\Model\ItemManager_Model_v1.1.0.exe").Length / 1GB, 2)
                    $results.ModelInstaller = @{
                        Success = $true
                        File = "Installers\Model\ItemManager_Model_v1.1.0.exe"
                        Size = "$modelSize GB"
                        Type = "7-Zip SFX"
                    }
                    Write-Host "`n? Model installer built successfully" -ForegroundColor Green
                } else {
                    $results.ModelInstaller = @{ Success = $false }
                    Write-Host "`n? Model installer build failed" -ForegroundColor Red
                }
            } catch {
                $results.ModelInstaller = @{ Success = $false }
                Write-Host "`n? Model installer build error: $_" -ForegroundColor Red
            }
        } else {
            Write-Host "? Model installer build skipped by user" -ForegroundColor Yellow
            $results.ModelInstaller = @{ Success = $false; Reason = "Skipped by user" }
        }
    } else {
        Write-Host "`n? Skipping model installer (7-Zip not found)" -ForegroundColor Yellow
        Write-Host "  Install: choco install 7zip" -ForegroundColor Gray
        $results.ModelInstaller = @{ Success = $false; Reason = "7-Zip not installed" }
    }
} else {
    Write-Host "`n? Skipping model installer (model not found)" -ForegroundColor Yellow
    $results.ModelInstaller = @{ Success = $false; Reason = "Model not found" }
}

# Final Summary
Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  Build Complete!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "Results:" -ForegroundColor Yellow

# App Installer
if ($results.AppInstaller.Success) {
    Write-Host "`n? App Installer (NSIS):" -ForegroundColor Green
    Write-Host "  File: $($results.AppInstaller.File)" -ForegroundColor Cyan
    Write-Host "  Size: $($results.AppInstaller.Size)" -ForegroundColor Cyan
    Write-Host "  Use: Copy this ONE file for app-only deployment" -ForegroundColor Gray
} else {
    Write-Host "`n? App Installer:" -ForegroundColor Red
    if ($results.AppInstaller.Reason) {
        Write-Host "  Reason: $($results.AppInstaller.Reason)" -ForegroundColor Gray
    }
}

# Model Installer
if ($results.ModelInstaller.Success) {
    Write-Host "`n? Model Installer ($($results.ModelInstaller.Type)):" -ForegroundColor Green
    Write-Host "  File: $($results.ModelInstaller.File)" -ForegroundColor Cyan
    Write-Host "  Size: $($results.ModelInstaller.Size)" -ForegroundColor Cyan
    Write-Host "  Type: Self-extracting EXE (bypasses WiX 2GB limit)" -ForegroundColor Cyan
    Write-Host "  Use: Copy this ONE file for model deployment" -ForegroundColor Gray
} else {
    Write-Host "`n? Model Installer:" -ForegroundColor Yellow
    if ($results.ModelInstaller.Reason) {
        Write-Host "  Reason: $($results.ModelInstaller.Reason)" -ForegroundColor Gray
    }
}

# Usage Guide
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Deployment Guide" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

if ($results.AppInstaller.Success) {
    Write-Host "Scenario 1: Quick App Deployment" -ForegroundColor Yellow
    Write-Host "  Copy: $($results.AppInstaller.File)" -ForegroundColor Gray
    Write-Host "  Size: $($results.AppInstaller.Size)" -ForegroundColor Gray
    Write-Host "  Time: ~2 minutes to install" -ForegroundColor Gray
    Write-Host "  Use: Fast deployment, model added later" -ForegroundColor Gray
}

if ($results.ModelInstaller.Success) {
    Write-Host "`nScenario 2: Model Deployment" -ForegroundColor Yellow
    Write-Host "  Copy: $($results.ModelInstaller.File)" -ForegroundColor Gray
    Write-Host "  Size: $($results.ModelInstaller.Size)" -ForegroundColor Gray
    Write-Host "  Time: ~5 minutes to install" -ForegroundColor Gray
    Write-Host "  Use: Add model to machines that have app" -ForegroundColor Gray
}

if ($results.AppInstaller.Success -and $results.ModelInstaller.Success) {
    Write-Host "`nScenario 3: Complete Deployment" -ForegroundColor Yellow
    Write-Host "  Copy: Both files" -ForegroundColor Gray
    Write-Host "  Total: ~20 GB" -ForegroundColor Gray
    Write-Host "  Install: App first, then model" -ForegroundColor Gray
    Write-Host "  Time: ~15 minutes total" -ForegroundColor Gray
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Key Benefits" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

Write-Host "? Two separate single-file installers" -ForegroundColor Green
Write-Host "? App installer (NSIS): ~65 MB" -ForegroundColor Green
Write-Host "? Model installer (7-Zip SFX): ~20 GB" -ForegroundColor Green
Write-Host "? Each is ONE FILE to copy" -ForegroundColor Green
Write-Host "? No file size limits (bypasses NSIS/WiX limitations)" -ForegroundColor Green
Write-Host "? Install independently or together" -ForegroundColor Green
Write-Host "? No folders, no dependencies" -ForegroundColor Green
Write-Host "? Self-extracting (no tools needed on target)" -ForegroundColor Green

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
