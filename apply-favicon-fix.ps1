# ============================================================
# apply-favicon-fix.ps1 - Favicon + robots.txt + HTML-Patch
# ============================================================
# Idempotent: kann mehrfach laufen, dupliziert nichts.
# ============================================================

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

# --- 1) favicon.ico aus Base64 schreiben ---------------------
$icoB64 = 'AAABAAEAEBAAAAAAIAA7AQAAFgAAAIlQTkcNChoKAAAADUlIRFIAAAAQAAAAEAgGAAAAH/P/YQAAAQJJREFUeJytkT9LQmEUh5/3aAnSYARCtyFQUlyiqaGtQGjvE4QfoLG9b+HS0GSzkw4KQrg2NBYuUUEEGSXaff801FL3vnVNn/Gc83vOgaOC8n4ZZ06BbSBNMjTQFcyhCkrVC2AnYfA7jpZ8bf4fil3Bc3Y+B5tFIZv5VbEQCVfWhaODNPkcjENYTMHNveW4rmMN8rOwvPS5HeD51SECG2uRMb9gWiKC4Vt06CWm5hUMHiyjCdw9OS6vLZN3uBrY5ILRGM47mmBFUVgVjING13gFsS9s9i1KDHtbwslZyO2j8wpUUKr6u3/j5vKFcIa8FhydGQR9EWVqKNpTXqKBnhipfQCFbEhDTMccDgAAAABJRU5ErkJggg=='
[IO.File]::WriteAllBytes("$PSScriptRoot\favicon.ico", [Convert]::FromBase64String($icoB64))
Write-Host "OK   favicon.ico ($(([IO.FileInfo]"$PSScriptRoot\favicon.ico").Length) Bytes)" -ForegroundColor Green

# --- 2) favicon.png aus Base64 schreiben ---------------------
$pngB64 = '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'
[IO.File]::WriteAllBytes("$PSScriptRoot\favicon.png", [Convert]::FromBase64String($pngB64))
Write-Host "OK   favicon.png ($(([IO.FileInfo]"$PSScriptRoot\favicon.png").Length) Bytes)" -ForegroundColor Green

# --- 3) robots.txt schreiben ---------------------------------
$robots = @"
User-agent: *
Allow: /

Sitemap: https://schildstattschwert.de/sitemap.xml
"@
[IO.File]::WriteAllText("$PSScriptRoot\robots.txt", $robots, [Text.UTF8Encoding]::new($false))
Write-Host "OK   robots.txt" -ForegroundColor Green

# --- 4) HTML-Dateien patchen ---------------------------------
$oldLine = '  <link rel="icon" type="image/svg+xml" href="project/assets/shield-mark.svg">'
$newBlock = @'
  <link rel="icon" type="image/svg+xml" href="project/assets/shield-mark.svg">
  <link rel="icon" type="image/x-icon" href="/favicon.ico">
  <link rel="icon" type="image/png" sizes="192x192" href="/favicon.png">
  <link rel="apple-touch-icon" sizes="192x192" href="/favicon.png">
'@

$htmlFiles = @('index.html','sofort.html','verstehen.html','datenschutz.html','impressum.html')
foreach ($f in $htmlFiles) {
    $path = Join-Path $PSScriptRoot $f
    if (-not (Test-Path $path)) {
        Write-Host "WARN $f nicht gefunden" -ForegroundColor Yellow
        continue
    }
    $content = [IO.File]::ReadAllText($path, [Text.UTF8Encoding]::new($false))
    if ($content -match '/favicon\.ico') {
        Write-Host "SKIP $f (bereits gepatcht)" -ForegroundColor Cyan
        continue
    }
    if ($content -notmatch [Regex]::Escape($oldLine)) {
        Write-Host "WARN $f (Anker-Zeile nicht gefunden)" -ForegroundColor Yellow
        continue
    }
    $patched = $content -replace [Regex]::Escape($oldLine), [Regex]::Escape($newBlock).Replace('\','\\')
    # einfacher: direkter Replace ohne Regex
    $patched = $content.Replace($oldLine, $newBlock.TrimEnd())
    [IO.File]::WriteAllText($path, $patched, [Text.UTF8Encoding]::new($false))
    Write-Host "OK   $f gepatcht" -ForegroundColor Green
}

Write-Host ""
Write-Host "Fertig." -ForegroundColor Green