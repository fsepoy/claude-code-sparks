# deploy.ps1 — Copy local skill files to the Claude Code global skills store
#
# Usage: .\deploy.ps1
# Optional: .\deploy.ps1 -DryRun   (preview only, no files written)

param(
    [switch]$DryRun
)

$source = "$PSScriptRoot\skills"
$dest   = "$env:USERPROFILE\.claude\skills"
$skills = @("sparky", "sparks-capture", "sparks-board")

$versionFile = "$PSScriptRoot\VERSION"
if (-not (Test-Path $versionFile)) {
    Write-Host "ERROR  VERSION file not found at $versionFile" -ForegroundColor Red
    exit 1
}
$version = (Get-Content $versionFile -Raw).Trim()

Write-Host "Sparks — Deploy v$version to global skills store"
Write-Host "Source : $source"
Write-Host "Dest   : $dest"
if ($DryRun) { Write-Host "(DRY RUN — no files written)" -ForegroundColor Yellow }
Write-Host ""

foreach ($skill in $skills) {
    $srcFile  = "$source\$skill\SKILL.md"
    $destDir  = "$dest\$skill"
    $destFile = "$destDir\SKILL.md"

    if (-not (Test-Path $srcFile)) {
        Write-Host "  SKIP  $skill  (source not found)" -ForegroundColor Yellow
        continue
    }

    if (-not $DryRun) {
        New-Item -ItemType Directory -Force -Path $destDir | Out-Null
        Copy-Item $srcFile $destFile -Force
    }

    Write-Host "  OK    $skill" -ForegroundColor Green
}

Write-Host ""
if ($DryRun) {
    Write-Host "Dry run complete. Run without -DryRun to deploy." -ForegroundColor Yellow
} else {
    Write-Host "Deploy complete. Start a new Claude Code session to pick up the changes." -ForegroundColor Green
}
Write-Host ""
