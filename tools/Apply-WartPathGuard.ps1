$ErrorActionPreference = "Stop"

Write-Host "AETHER OG - AutoWartPlanter path guard" -ForegroundColor Cyan
Write-Host "This creates a patched copy and keeps your original untouched."

$defaultPath = Join-Path $env:USERPROFILE "Downloads\Aether_1.12.2_OG_Farming_Restored.html"
$path = Read-Host "Enter the full path to your original AETHER HTML (press Enter to use $defaultPath)"
if ([string]::IsNullOrWhiteSpace($path)) { $path = $defaultPath }

if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    throw "File not found: $path"
}

$source = [System.IO.File]::ReadAllText($path)
$needle = 'p=$z;if(Math.abs(p.n-a.wartAnchor.x)'
$replacement = 'p=$z;if(p===null||p===undefined){n=n+1|0;if(n<l.length){o=l[n];continue _;}$p=7;continue _;}if(Math.abs(p.n-a.wartAnchor.x)'

$count = ([regex]::Matches($source, [regex]::Escape($needle))).Count
if ($count -ne 1) {
    throw "Expected exactly one pathfinder patch point, found $count. Nothing was changed. This may be a different client build."
}

$patched = $source.Replace($needle, $replacement)
if ($patched -eq $source) {
    throw "Patch did not change the file. Nothing was written."
}

$directory = Split-Path -Parent $path
$outputPath = Join-Path $directory "AETHER_OG_WartPathGuard.html"
if (Test-Path -LiteralPath $outputPath) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $outputPath = Join-Path $directory "AETHER_OG_WartPathGuard-$stamp.html"
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($outputPath, $patched, $utf8NoBom)

Write-Host ""
Write-Host "Patch applied. Original file was not modified." -ForegroundColor Green
Write-Host "Patched client: $outputPath" -ForegroundColor Green
Write-Host "Open the patched HTML in Chrome and test startup before enabling AutoWartPlanter."
