# Fix Encoding Issues in Markdown Files
# Replaces ? (replacement character) with appropriate emojis

Write-Host "`nScanning for encoding issues..." -ForegroundColor Cyan

$files = Get-ChildItem -Path "." -Filter "*.md" -Recurse | 
    Where-Object { 
        $_.FullName -notlike "*\node_modules\*" -and 
        $_.FullName -notlike "*\.git\*" -and
        $_.FullName -notlike "*\old_*" 
    }

# Replacement character (?) patterns
$replacements = @(
    @{ Pattern = "## ?? What's"; Replacement = "## ?? What's" }
    @{ Pattern = "#### ?? "; Replacement = "#### ?? " }
    @{ Pattern = "#### ? "; Replacement = "#### ? " }
    @{ Pattern = "- ?? "; Replacement = "- ?? " }
    @{ Pattern = "- ? "; Replacement = "- ? " }
    @{ Pattern = "## ?? Version"; Replacement = "## ?? Version" }
    @{ Pattern = "## ?? Installers"; Replacement = "## ?? Installers" }
    @{ Pattern = "## ?? Technical"; Replacement = "## ?? Technical" }
    @{ Pattern = "## ?? Bugs"; Replacement = "## ?? Bugs" }
    @{ Pattern = "## ?? Upgrade"; Replacement = "## ?? Upgrade" }
    @{ Pattern = "## ?? Usage"; Replacement = "## ?? Usage" }
    @{ Pattern = "## ?? Future"; Replacement = "## ?? Future" }
    @{ Pattern = "## ?? Support"; Replacement = "## ?? Support" }
    @{ Pattern = "## ?? License"; Replacement = "## ?? License" }
    @{ Pattern = "## ? Verification"; Replacement = "## ? Verification" }
    @{ Pattern = "? Complete"; Replacement = "? Complete" }
    @{ Pattern = "? Both variants"; Replacement = "? Both variants" }
    @{ Pattern = '"?? Find Value"'; Replacement = '"?? Find Value"' }
    @{ Pattern = "?? Find Value"; Replacement = "?? Find Value" }
    @{ Pattern = "? **Connection Testing"; Replacement = "? **Connection Testing" }
    @{ Pattern = "? **Category"; Replacement = "? **Category" }
    @{ Pattern = "? Automatically"; Replacement = "? Automatically" }
    @{ Pattern = "??? Enhanced"; Replacement = "??? Enhanced" }
    @{ Pattern = "  ? "; Replacement = "  ? " }
    @{ Pattern = "? Remembers"; Replacement = "?? Remembers" }
    @{ Pattern = "? Persists"; Replacement = "?? Persists" }
    @{ Pattern = "? Works"; Replacement = "?? Works" }
    @{ Pattern = "?? EasyOCR"; Replacement = "???? EasyOCR" }
    @{ Pattern = "- ?"; Replacement = "- ?" }
)

$totalFixed = 0
$filesModified = 0

foreach ($file in $files) {
    try {
        $content = Get-Content $file.FullName -Raw -Encoding UTF8
        $originalContent = $content
        $fileFixed = 0
        
        # Check if file has replacement characters
        if ($content -match "?") {
            foreach ($rep in $replacements) {
                $pattern = [regex]::Escape($rep.Pattern)
                $matches = [regex]::Matches($content, $pattern)
                if ($matches.Count -gt 0) {
                    $content = $content -replace $pattern, $rep.Replacement
                    $fileFixed += $matches.Count
                }
            }
            
            if ($content -ne $originalContent) {
                Set-Content -Path $file.FullName -Value $content -Encoding UTF8 -NoNewline
                $filesModified++
                $totalFixed += $fileFixed
                Write-Host "  ? Fixed $fileFixed occurrences in: $($file.Name)" -ForegroundColor Green
            }
        }
    }
    catch {
        Write-Host "  ??  Error processing $($file.Name): $_" -ForegroundColor Yellow
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Files scanned: $($files.Count)" -ForegroundColor White
Write-Host "  Files modified: $filesModified" -ForegroundColor Green
Write-Host "  Total fixes: $totalFixed" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan
