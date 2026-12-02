$ErrorActionPreference = "Stop"

Write-Host "AETHER OG - AutoWartPlanter path guard v2" -ForegroundColor Cyan
Write-Host "This creates a patched copy and leaves your original untouched."

$defaultPath = Join-Path $env:USERPROFILE "Downloads\Aether_1.12.2_OG_Farming_Restored.html"
$path = Read-Host "Full path to the ORIGINAL AETHER HTML (Enter uses $defaultPath)"
if ([string]::IsNullOrWhiteSpace($path)) { $path = $defaultPath }
if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "File not found: $path" }

$source = [System.IO.File]::ReadAllText($path)
$needle = 'p=$z;if(Math.abs(p.n-a.wartAnchor.x)'
$replacement = 'p=$z;if(p===null||p===undefined||a.wartAnchor===null||a.wartAnchor===undefined||a.wartRadius===null||a.wartRadius===undefined){n=n+1|0;if(n<l.length){o=l[n];continue _;}$p=7;continue _;}if(Math.abs(p.n-a.wartAnchor.x)'

$count = ([regex]::Matches($source, [regex]::Escape($needle))).Count
if ($count -ne 1) { throw "Expected exactly one original pathfinder insertion point, found $count. Nothing changed." }

$patched = $source.Replace($needle, $replacement)
if ($patched -eq $source) { throw "Patch did not modify the source. Nothing was written." }

$directory = Split-Path -Parent $path
$outputPath = Join-Path $directory "AETHER_OG_WartPathGuard_v2.html"
if (Test-Path -LiteralPath $outputPath) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $outputPath = Join-Path $directory "AETHER_OG_WartPathGuard_v2-$stamp.html"
}
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($outputPath, $patched, $utf8NoBom)

Write-Host ""
Write-Host "Patched copy created; original was not changed." -ForegroundColor Green
Write-Host "Output: $outputPath" -ForegroundColor Green
Write-Host "First test: open the patched HTML and confirm it reaches the title screen. Only then test AutoWartPlanter."
