# CreateModelInstaller.ps1
# Creates model-only installer using WiX Toolset (handles large files)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Build Model-Only Installer v1.1.0" -ForegroundColor Cyan
Write-Host "  WiX Toolset - Llama 11B Vision" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$outputPath = ".\Installers\Model"
$modelSource = "ItemManager\Resources\LlamaModel"

# Check WiX installed - support both v3.11 and v3.14
$wixPath = $null
if (Test-Path "C:\Program Files (x86)\WiX Toolset v3.14\bin") {
    $wixPath = "C:\Program Files (x86)\WiX Toolset v3.14\bin"
    Write-Host "? Using WiX Toolset v3.14" -ForegroundColor Green
} elseif (Test-Path "C:\Program Files (x86)\WiX Toolset v3.11\bin") {
    $wixPath = "C:\Program Files (x86)\WiX Toolset v3.11\bin"
    Write-Host "? Using WiX Toolset v3.11" -ForegroundColor Green
}

if (-not $wixPath) {
    Write-Host "? WiX Toolset not found!" -ForegroundColor Red
    Write-Host "`nInstall WiX Toolset:" -ForegroundColor Yellow
    Write-Host "  choco install wixtoolset" -ForegroundColor Gray
    Write-Host "  Or download: https://wixtoolset.org/releases/" -ForegroundColor Gray
    pause
    exit 1
}

# Check model exists
if (-not (Test-Path "$modelSource\config.json")) {
    Write-Host "? Model not found!" -ForegroundColor Red
    Write-Host "  Run: .\utilities\CopyLlamaToResources.ps1" -ForegroundColor Yellow
    pause
    exit 1
}

$modelFiles = Get-ChildItem "$modelSource\model-*.safetensors"
if ($modelFiles.Count -ne 5) {
    Write-Host "? Warning: Expected 5 model files, found $($modelFiles.Count)" -ForegroundColor Yellow
    $response = Read-Host "Continue? (y/n)"
    if ($response -ne 'y') { exit 0 }
}

$modelSize = [math]::Round(($modelFiles | Measure-Object -Property Length -Sum).Sum / 1GB, 2)
Write-Host "? Model found: $($modelFiles.Count) files, $modelSize GB`n" -ForegroundColor Green

# Create WiX source file
Write-Host "Creating WiX source file..." -ForegroundColor Yellow

# Get all model files
$allFiles = Get-ChildItem $modelSource -File -Recurse
$fileComponents = ""
$fileId = 1

foreach ($file in $allFiles) {
    $relativePath = $file.FullName.Substring($modelSource.Length + 1)
    $fileComponents += @"
        <Component Id="ModelFile$fileId" Guid="*">
          <File Id="File$fileId" Source="$($file.FullName)" KeyPath="yes" />
        </Component>

"@
    $fileId++
}

$wxsContent = @"
<?xml version="1.0" encoding="UTF-8"?>
<Wix xmlns="http://schemas.microsoft.com/wix/2006/wi">
  <Product Id="*" Name="ItemManager Llama Model" Language="1033" Version="1.1.0" 
           Manufacturer="ItemManager" UpgradeCode="12345678-1234-1234-1234-123456789012">
    
    <Package InstallerVersion="200" Compressed="yes" InstallScope="perUser" 
             Description="Llama 11B Vision Model for ItemManager" 
             Comments="~20 GB AI model for offline OCR" />

    <MajorUpgrade DowngradeErrorMessage="A newer version is already installed." />
    
    <MediaTemplate EmbedCab="yes" CompressionLevel="none" />

    <Directory Id="TARGETDIR" Name="SourceDir">
      <Directory Id="LocalAppDataFolder">
        <Directory Id="LLAMA_DIR" Name="llama">
          <Directory Id="LLAMAMODEL_DIR" Name="LlamaModel">
            $fileComponents
          </Directory>
        </Directory>
      </Directory>
    </Directory>

    <Feature Id="ProductFeature" Title="Llama 11B Vision Model" Level="1">
      $(for ($i = 1; $i -lt $fileId; $i++) { "<ComponentRef Id='ModelFile$i' />`r`n      " })
    </Feature>

    <UI>
      <UIRef Id="WixUI_Minimal" />
    </UI>
  </Product>
</Wix>
"@

$wxsFile = "$outputPath\ModelInstaller.wxs"
$wxsContent | Out-File -FilePath $wxsFile -Encoding UTF8

Write-Host "? WiX source created`n" -ForegroundColor Green

# Compile WiX
Write-Host "Compiling WiX installer (this will take several minutes for 20 GB)..." -ForegroundColor Yellow
Write-Host "Please be patient...`n" -ForegroundColor Gray

$candle = "$wixPath\candle.exe"
$light = "$wixPath\light.exe"

# Compile
& $candle -nologo $wxsFile -out "$outputPath\ModelInstaller.wixobj"

if ($LASTEXITCODE -ne 0) {
    Write-Host "`n? WiX compilation failed!" -ForegroundColor Red
    pause
    exit 1
}

# Link
& $light -nologo -ext WixUIExtension "$outputPath\ModelInstaller.wixobj" -out "$outputPath\ItemManager_Model_v1.1.0.msi"

if ($LASTEXITCODE -eq 0) {
    # Cleanup
    Remove-Item "$outputPath\*.wixobj" -Force -ErrorAction SilentlyContinue
    Remove-Item "$outputPath\*.wixpdb" -Force -ErrorAction SilentlyContinue
    
    $installer = "$outputPath\ItemManager_Model_v1.1.0.msi"
    $size = [math]::Round((Get-Item $installer).Length / 1GB, 2)
    
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "  ? Model Installer Created!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "`nFile: ItemManager_Model_v1.1.0.msi" -ForegroundColor Cyan
    Write-Host "Size: $size GB" -ForegroundColor Cyan
    Write-Host "Location: $outputPath" -ForegroundColor Cyan
    Write-Host "`nContents:" -ForegroundColor Yellow
    Write-Host "  • Llama 11B Vision Model" -ForegroundColor Green
    Write-Host "  • $($modelFiles.Count) model files" -ForegroundColor Green
    Write-Host "  • Installs to: C:\Users\{User}\AppData\Local\llama\LlamaModel\" -ForegroundColor Green
} else {
    Write-Host "`n? WiX linking failed!" -ForegroundColor Red
}

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
