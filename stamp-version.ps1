# stamp-version.ps1 — Stamp the system version from VERSION into all skill files
#
# Run this after editing VERSION to keep skill files in sync.
# deploy.ps1 calls this automatically before copying to the global store.

$versionFile = "$PSScriptRoot\VERSION"
if (-not (Test-Path $versionFile)) {
    Write-Host "ERROR  VERSION file not found at $versionFile" -ForegroundColor Red
    exit 1
}
$version = (Get-Content $versionFile -Raw).Trim()

$skillsRoot = "$PSScriptRoot\skills"
$skills     = @("sparky", "sparks-capture", "sparks-board")

Write-Host ""
Write-Host "Sparks — Stamp version $version into skill files"
Write-Host ""

foreach ($skill in $skills) {
    $srcFile = "$skillsRoot\$skill\SKILL.md"

    if (-not (Test-Path $srcFile)) {
        Write-Host "  SKIP  $skill  (not found)" -ForegroundColor Yellow
        continue
    }

    $content = Get-Content $srcFile -Raw
    $stamped = $content -replace '<!-- version: [\d.]+ -->', "<!-- version: $version -->"

    if ($stamped -ne $content) {
        [System.IO.File]::WriteAllText($srcFile, $stamped, [System.Text.Encoding]::UTF8)
        Write-Host "  OK    $skill  → v$version" -ForegroundColor Green
    } else {
        Write-Host "  SKIP  $skill  (already at v$version)" -ForegroundColor DarkGray
    }
}

Write-Host ""
