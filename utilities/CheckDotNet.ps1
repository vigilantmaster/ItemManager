# ? OFFLINE .NET 8 INSTALLER - COMPLETE SOLUTION

## ?? Goal

Make ItemManager **completely portable** by:
1. Including .NET 8 Runtime in the installer
2. Auto-detecting if .NET 8 is installed
3. Auto-installing .NET 8 if missing
4. All without requiring internet access

---

## ?? What We'll Include

### 1. .NET 8 Desktop Runtime (Offline Installer)

**File:** `windowsdesktop-runtime-8.0.x-win-x64.exe`  
**Size:** ~55 MB  
**Type:** Offline installer (includes all components)  
**Download from:** https://dotnet.microsoft.com/download/dotnet/8.0

---

## ?? Enhanced Installer Structure

### New Package Structure:

```
ItemManager_Portable_vX.X.X/
??? ItemManager/                    # Your app files
?   ??? ItemManager.exe
?   ??? ItemManager.dll
?   ??? (all other files...)
?   ??? tessdata/
?       ??? eng.traineddata
??? Prerequisites/                  # NEW! .NET runtime
?   ??? windowsdesktop-runtime-8.0.x-win-x64.exe
??? Install.bat                     # Enhanced installer
??? CheckDotNet.ps1                 # .NET detection script
??? README.txt
```

---

## ?? Step-by-Step Implementation

### Step 1: Download .NET 8 Runtime

1. **Go to:** https://dotnet.microsoft.com/download/dotnet/8.0

2. **Download:** "Desktop Runtime x64" installer
   - File: `windowsdesktop-runtime-8.0.x-win-x64.exe`
   - Size: ~55 MB
   - This is the OFFLINE installer (no internet needed during install)

3. **Save to:** Your project folder temporarily

---

### Step 2: Create .NET Detection Script

<function_calls>
<invoke name="create_file">
<parameter name="content"># CheckDotNet.ps1 - Detects if .NET 8 is installed

Write-Host "Checking for .NET 8 Runtime..." -ForegroundColor Cyan

try {
    # Try to get .NET 8 installations
    $dotnet8Installed = $false
    
    # Method 1: Check using dotnet --list-runtimes
    try {
        $runtimes = & dotnet --list-runtimes 2>$null
        if ($runtimes) {
            $dotnet8Runtime = $runtimes | Where-Object { $_ -match "Microsoft\.WindowsDesktop\.App 8\." }
            if ($dotnet8Runtime) {
                $dotnet8Installed = $true
                Write-Host "? .NET 8 Desktop Runtime found: $($dotnet8Runtime[0])" -ForegroundColor Green
            }
        }
    } catch {
        # dotnet command not available, check registry
    }
    
    # Method 2: Check registry if dotnet command failed
    if (-not $dotnet8Installed) {
        $registryPaths = @(
            "HKLM:\SOFTWARE\dotnet\Setup\InstalledVersions\x64\sharedhost",
            "HKLM:\SOFTWARE\WOW6432Node\dotnet\Setup\InstalledVersions\x64\sharedhost"
        )
        
        foreach ($path in $registryPaths) {
            if (Test-Path $path) {
                $version = (Get-ItemProperty -Path $path -ErrorAction SilentlyContinue).Version
                if ($version -and $version -match "^8\.") {
                    $dotnet8Installed = $true
                    Write-Host "? .NET 8 found in registry: $version" -ForegroundColor Green
                    break
                }
            }
        }
    }
    
    # Method 3: Check installation folders
    if (-not $dotnet8Installed) {
        $installPaths = @(
            "$env:ProgramFiles\dotnet\shared\Microsoft.WindowsDesktop.App",
            "${env:ProgramFiles(x86)}\dotnet\shared\Microsoft.WindowsDesktop.App"
        )
        
        foreach ($path in $installPaths) {
            if (Test-Path $path) {
                $dotnet8Folders = Get-ChildItem -Path $path -Directory | Where-Object { $_.Name -match "^8\." }
                if ($dotnet8Folders) {
                    $dotnet8Installed = $true
                    Write-Host "? .NET 8 found in: $path\$($dotnet8Folders[0].Name)" -ForegroundColor Green
                    break
                }
            }
        }
    }
    
    if ($dotnet8Installed) {
        Write-Host "SUCCESS" -ForegroundColor Green
        exit 0
    } else {
        Write-Host "NOT_FOUND" -ForegroundColor Yellow
        exit 1
    }
    
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "NOT_FOUND" -ForegroundColor Yellow
    exit 1
}
