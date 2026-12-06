[CmdletBinding()]
param(
    [string]$UpstreamTag = "158.0.8127.107-1.1",
    [string]$SourceDirectory = (Join-Path (Split-Path -Parent $PSScriptRoot) "vendor\ungoogled-chromium-windows"),
    [switch]$SkipPackage,
    [switch]$SkipPreflight
)

$ErrorActionPreference = "Stop"
$repoUrl = "https://github.com/ungoogled-software/ungoogled-chromium-windows.git"

if ($env:OS -ne "Windows_NT") {
    throw "Brella's initial build wrapper is intended for Windows."
}
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "Git is required and must be available on PATH."
}
$python = Get-Command python3 -ErrorAction SilentlyContinue
if (-not $python) { $python = Get-Command python -ErrorAction SilentlyContinue }
if (-not $python) { throw "Python 3.11+ is required. Run scripts/Check-Environment.ps1 first." }

$pythonVersion = & $python.Source -c "import sys; print('.'.join(map(str, sys.version_info[:3])))"
if ([version]$pythonVersion -lt [version]"3.11") {
    throw "Python 3.11 or newer is required. Found $pythonVersion."
}

if (-not $SkipPreflight) {
    $preflight = Join-Path $PSScriptRoot "Check-Environment.ps1"
    & $preflight
    if ($LASTEXITCODE -ne 0) {
        throw "Environment preflight failed. Resolve the reported prerequisites before building."
    }
}

if ($SourceDirectory.Contains(" ")) {
    throw "Chromium build paths should not contain spaces. Choose a short path such as D:\Brella\ungoogled-chromium-windows using -SourceDirectory."
}

Write-Host "Brella bootstrap: upstream tag $UpstreamTag" -ForegroundColor Cyan
Write-Host "Upstream source directory: $SourceDirectory"

if (-not (Test-Path $SourceDirectory)) {
    $parent = Split-Path -Parent $SourceDirectory
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
    git clone --depth 1 --recurse-submodules --branch $UpstreamTag $repoUrl $SourceDirectory
    if ($LASTEXITCODE -ne 0) { throw "Could not clone upstream tag $UpstreamTag (git exit $LASTEXITCODE)." }
} else {
    $origin = git -C $SourceDirectory remote get-url origin
    if ($LASTEXITCODE -ne 0 -or $origin -ne $repoUrl) {
        throw "The existing source directory is not the expected upstream checkout. Move it manually or specify -SourceDirectory."
    }
    $dirty = git -C $SourceDirectory status --porcelain
    if ($LASTEXITCODE -ne 0) { throw "Could not inspect the existing upstream checkout." }
    if (-not [string]::IsNullOrWhiteSpace(($dirty -join ""))) {
        throw "The upstream checkout has local changes. Preserve or commit them, or choose another -SourceDirectory; the script will not overwrite them."
    }
    git -C $SourceDirectory fetch --tags --force origin
    if ($LASTEXITCODE -ne 0) { throw "Could not fetch upstream tags." }
    git -C $SourceDirectory checkout --recurse-submodules $UpstreamTag
    if ($LASTEXITCODE -ne 0) { throw "Could not checkout upstream tag $UpstreamTag." }
}

$actualTag = git -C $SourceDirectory describe --tags --exact-match 2>$null
if ($LASTEXITCODE -ne 0 -or $actualTag -ne $UpstreamTag) {
    throw "Checkout verification failed. Expected exact tag '$UpstreamTag', got '$actualTag'."
}
$commit = git -C $SourceDirectory rev-parse HEAD
if ($LASTEXITCODE -ne 0) { throw "Could not determine upstream commit SHA." }

Write-Host "Verified upstream tag: $actualTag" -ForegroundColor Green
Write-Host "Resolved commit: $commit"
$buildStartedAt = (Get-Date).ToUniversalTime().ToString("o")
Write-Host "Running upstream build.py. This may take many hours and use substantial disk space." -ForegroundColor Yellow

Push-Location $SourceDirectory
try {
    & $python.Source build.py
    if ($LASTEXITCODE -ne 0) { throw "Upstream build.py failed with exit code $LASTEXITCODE. Follow upstream recovery instructions; this script will not delete build data." }

    if (-not $SkipPackage) {
        & $python.Source package.py
        if ($LASTEXITCODE -ne 0) { throw "Upstream package.py failed with exit code $LASTEXITCODE." }
    }
} finally {
    Pop-Location
}

Write-Host ""
Write-Host "Upstream build completed for $actualTag ($commit)." -ForegroundColor Green
Write-Host "Build output is under: $SourceDirectory\build"
Write-Host "This is an upstream baseline, not yet a Brella-branded release."

$repoRoot = Split-Path -Parent $PSScriptRoot
$artifactDirectory = Join-Path $repoRoot "artifacts"
New-Item -ItemType Directory -Force -Path $artifactDirectory | Out-Null
$buildInfo = [ordered]@{
    project = "Brella Browser"
    buildType = "upstream-baseline"
    upstreamRepository = $repoUrl
    upstreamTag = $actualTag
    upstreamCommit = $commit
    buildStartedAtUtc = $buildStartedAt
    buildFinishedAtUtc = (Get-Date).ToUniversalTime().ToString("o")
    windowsVersion = [Environment]::OSVersion.VersionString
    pythonVersion = $pythonVersion
    packageCreated = (-not $SkipPackage)
}
$buildInfoPath = Join-Path $artifactDirectory "upstream-build-info.json"
$buildInfoJson = $buildInfo | ConvertTo-Json -Depth 5
[System.IO.File]::WriteAllText($buildInfoPath, $buildInfoJson, [System.Text.UTF8Encoding]::new($false))
Write-Host "Build provenance saved to: $buildInfoPath"
