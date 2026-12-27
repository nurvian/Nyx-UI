param(
    [string]$WikiUrl = "https://github.com/nurvian/Nyx-UI.wiki.git",
    [string]$CommitMessage = "docs: publish Nyx UI v1.0.0 wiki"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$WikiSource = Join-Path $RepoRoot "wiki"
$TempDir = Join-Path $env:TEMP "Nyx-UI-wiki-sync"

if (-not (Test-Path $WikiSource)) {
    Write-Error "Wiki source folder not found: $WikiSource"
    exit 1
}

if (Test-Path $TempDir) {
    Remove-Item -Path $TempDir -Recurse -Force
}

Write-Host "[Nyx-UI Wiki] Cloning $WikiUrl ..." -ForegroundColor Cyan
git clone $WikiUrl $TempDir 2>&1 | Write-Host
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "[Nyx-UI Wiki] Unable to clone wiki repository." -ForegroundColor Yellow
    Write-Host "Make sure you initialized the GitHub Wiki once:" -ForegroundColor Yellow
    Write-Host "  1. Open https://github.com/nurvian/Nyx-UI/wiki" -ForegroundColor White
    Write-Host "  2. Click 'Create the first page' -> 'Save Page'" -ForegroundColor White
    Write-Host "  3. Re-run: .\scripts\push-wiki.ps1" -ForegroundColor White
    exit 1
}

$WikiFiles = Get-ChildItem -Path $WikiSource -Filter "*.md"
foreach ($File in $WikiFiles) {
    Copy-Item -Path $File.FullName -Destination (Join-Path $TempDir $File.Name) -Force
}

Push-Location $TempDir
try {
    git add -A
    $changes = git status --porcelain
    if (-not $changes) {
        Write-Host "[Nyx-UI Wiki] Already up to date (no changes to push)." -ForegroundColor Green
        exit 0
    }

    git commit -m $CommitMessage
    if ($LASTEXITCODE -ne 0) {
        Write-Error "git commit failed."
        exit $LASTEXITCODE
    }

    git push -u origin HEAD
    if ($LASTEXITCODE -ne 0) {
        Write-Error "git push failed."
        exit $LASTEXITCODE
    }

    Write-Host "[Nyx-UI Wiki] Published $($WikiFiles.Count) wiki pages to https://github.com/nurvian/Nyx-UI/wiki" -ForegroundColor Green
}
finally {
    Pop-Location
    if (Test-Path $TempDir) {
        Remove-Item -Path $TempDir -Recurse -Force
    }
}
