# ========================================
#  ItemManager Simple Self-Extracting Installer
#  (Uses IExpress - Built into Windows!)
# ========================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ItemManager Self-Extracting Installer" -ForegroundColor Cyan
Write-Host "  (Using Windows IExpress)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Configuration
$version = "1.0.0"
$packageName = "ItemManager_Setup_v$version"
$OutputPath = ".\PortableInstaller"
$packagePath = "$OutputPath\$packageName"

Write-Host "?? Package: $packageName" -ForegroundColor Cyan
Write-Host "?? Version: $version" -ForegroundColor Yellow
Write-Host ""

# Step 1: Build ItemManager
Write-Host "[1/7] Building ItemManager..." -ForegroundColor Cyan

$buildOutput = & dotnet build ItemManager\ItemManager.csproj -c Release 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "  ? Build failed!" -ForegroundColor Red
    Write-Host $buildOutput
    exit 1
}

Write-Host "  ? Build successful" -ForegroundColor Green

# Step 2: Create package structure
Write-Host "[2/7] Creating package structure..." -ForegroundColor Cyan

if (Test-Path $OutputPath) {
    Remove-Item -Path $OutputPath -Recurse -Force -ErrorAction SilentlyContinue
}

New-Item -Path $packagePath -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\ItemManager" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Prerequisites" -ItemType Directory -Force | Out-Null
New-Item -Path "$packagePath\Documentation" -ItemType Directory -Force | Out-Null

Write-Host "  ? Package structure created" -ForegroundColor Green

# Step 3: Copy application files
Write-Host "[3/7] Copying application files..." -ForegroundColor Cyan

$sourceDir = "ItemManager\bin\Release\net8.0-windows"
if (-not (Test-Path $sourceDir)) {
    Write-Host "  ? Build output not found at: $sourceDir" -ForegroundColor Red
    exit 1
}

Copy-Item -Path "$sourceDir\*" -Destination "$packagePath\ItemManager\" -Recurse -Force
Write-Host "  ? Application files copied" -ForegroundColor Green

# Step 4: Copy help documentation
Write-Host "[4/7] Copying help documentation..." -ForegroundColor Cyan

$helpDocs = @(
    "HELP_TAB_COMPLETE.md",
    "HELP_TAB_VISUAL_GUIDE.md",
    "OCR_QUICKSTART.md",
    "PORTABLE_OCR_COMPLETE_SOLUTION.md",
    "README.md"
)

$docsCopied = 0
foreach ($doc in $helpDocs) {
    if (Test-Path $doc) {
        Copy-Item -Path $doc -Destination "$packagePath\Documentation\" -Force
        $docsCopied++
    }
}

Write-Host "  ? Copied $docsCopied help documents" -ForegroundColor Green

# Step 5: Setup Tesseract OCR
Write-Host "[5/7] Setting up Tesseract OCR..." -ForegroundColor Cyan

$tessDataSource = "C:\Users\vigil\Pictures\Item manager\tessdata\eng.traineddata"
if (Test-Path $tessDataSource) {
    $tessDataDest = "$packagePath\ItemManager\tessdata"
    New-Item -Path $tessDataDest -ItemType Directory -Force | Out-Null
    Copy-Item -Path $tessDataSource -Destination $tessDataDest -Force
    Write-Host "  ? Tesseract data copied" -ForegroundColor Green
} else {
    Write-Host "  ??  Tesseract data not found at: $tessDataSource" -ForegroundColor Yellow
}

# Step 6: Download .NET 8 Runtime
Write-Host "[6/7] Checking for .NET 8 Desktop Runtime..." -ForegroundColor Cyan

$dotnetInstallerPattern = "windowsdesktop-runtime-8.0*.exe"
$dotnetInstallerPath = Get-ChildItem -Path . -Filter $dotnetInstallerPattern -File -ErrorAction SilentlyContinue | Select-Object -First 1

if ($dotnetInstallerPath) {
    $fileSize = (Get-Item $dotnetInstallerPath.FullName).Length / 1MB
    Write-Host "  ? Found existing: $($dotnetInstallerPath.Name) ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
    Copy-Item -Path $dotnetInstallerPath.FullName -Destination "$packagePath\Prerequisites\" -Force
} else {
    Write-Host "  ??  .NET 8 installer not found locally" -ForegroundColor Yellow
    Write-Host "  ?? Attempting to download..." -ForegroundColor Cyan
    
    try {
        $url = "https://aka.ms/dotnet/8.0/windowsdesktop-runtime-win-x64.exe"
        $dotnetFile = "$packagePath\Prerequisites\windowsdesktop-runtime-8.0-win-x64.exe"
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $url -OutFile $dotnetFile -UseBasicParsing
        $ProgressPreference = 'Continue'
        
        if (Test-Path $dotnetFile) {
            $fileSize = (Get-Item $dotnetFile).Length / 1MB
            Write-Host "  ? Downloaded .NET 8 ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
        }
    } catch {
        Write-Host "  ? Download failed" -ForegroundColor Red
    }
}

# Copy AutoInstall.ps1
if (Test-Path "AutoInstall.ps1") {
    Copy-Item -Path "AutoInstall.ps1" -Destination "$packagePath\" -Force
    Write-Host "  ? Copied AutoInstall.ps1" -ForegroundColor Green
} else {
    Write-Host "  ? AutoInstall.ps1 not found!" -ForegroundColor Red
    exit 1
}

# Step 7: Create IExpress self-extracting installer
Write-Host ""
Write-Host "[7/7] Creating IExpress self-extracting installer..." -ForegroundColor Cyan

# Create IExpress configuration file
$sedContent = @"
[Version]
Class=IEXPRESS
SEDVersion=3
[Options]
PackagePurpose=InstallApp
ShowInstallProgramWindow=0
HideExtractAnimation=1
UseLongFileName=1
InsideCompressed=0
CAB_FixedSize=0
CAB_ResvCodeSigning=0
RebootMode=N
InstallPrompt=%InstallPrompt%
DisplayLicense=%DisplayLicense%
FinishMessage=%FinishMessage%
TargetName=%TargetName%
FriendlyName=%FriendlyName%
AppLaunched=%AppLaunched%
PostInstallCmd=%PostInstallCmd%
AdminQuietInstCmd=%AdminQuietInstCmd%
UserQuietInstCmd=%UserQuietInstCmd%
SourceFiles=SourceFiles
[Strings]
InstallPrompt=Install ItemManager v$version? This will automatically check for .NET 8, install the application, and create a desktop shortcut. Click Yes to continue.
DisplayLicense=
FinishMessage=ItemManager installation complete!
TargetName=$OutputPath\$packageName.exe
FriendlyName=ItemManager v$version Setup
AppLaunched=cmd /c powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -File AutoInstall.ps1
PostInstallCmd=<None>
AdminQuietInstCmd=
UserQuietInstCmd=
FILE0="AutoInstall.ps1"
[SourceFiles]
SourceFiles0=$packagePath
[SourceFiles0]
%FILE0%=
"@

# Get all files in package
$allFiles = Get-ChildItem -Path $packagePath -Recurse -File
$fileIndex = 1
foreach ($file in $allFiles) {
    $relativePath = $file.FullName.Substring($packagePath.Length + 1)
    $sedContent += "`nFILE$fileIndex=`"$relativePath`""
    $fileIndex++
}

$sedPath = "$OutputPath\config.sed"
Set-Content -Path $sedPath -Value $sedContent -Encoding ASCII

# Run IExpress
Write-Host "  Running IExpress..." -ForegroundColor Cyan
$iexpressPath = "$env:SystemRoot\System32\iexpress.exe"

if (Test-Path $iexpressPath) {
    & $iexpressPath /N $sedPath | Out-Null
    
    $exePath = "$OutputPath\$packageName.exe"
    if (Test-Path $exePath) {
        $exeSize = (Get-Item $exePath).Length / 1MB
        Write-Host "  ? Self-extracting EXE created: $([math]::Round($exeSize, 2)) MB" -ForegroundColor Green
        Write-Host "     Location: $exePath" -ForegroundColor Cyan
    } else {
        Write-Host "  ? IExpress failed to create EXE" -ForegroundColor Red
    }
    
    Remove-Item $sedPath -Force -ErrorAction SilentlyContinue
} else {
    Write-Host "  ? IExpress not found" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Package Created Successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

Write-Host "Opening output folder..." -ForegroundColor Cyan
Start-Process explorer.exe -ArgumentList "$OutputPath"

Write-Host ""
Write-Host "Done! ??" -ForegroundColor Green
