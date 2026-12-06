[CmdletBinding()]
param(
    [int]$MinimumFreeDiskGB = 150
)

$ErrorActionPreference = "Stop"
$script:Failures = [System.Collections.Generic.List[string]]::new()
$script:Warnings = [System.Collections.Generic.List[string]]::new()

function Write-Check {
    param([string]$Name, [bool]$Passed, [string]$Detail)
    if ($Passed) {
        Write-Host "[OK]   $Name - $Detail" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] $Name - $Detail" -ForegroundColor Red
        $script:Failures.Add("$Name : $Detail")
    }
}

Write-Host "Brella Browser - Windows build environment check" -ForegroundColor Cyan
Write-Host "This checks prerequisites only; it does not download or compile Chromium."
Write-Host ""

$isWindows = $env:OS -eq "Windows_NT"
Write-Check "Windows" $isWindows "Windows 10 x64 or newer is required"

$git = Get-Command git -ErrorAction SilentlyContinue
Write-Check "Git" ($null -ne $git) $(if ($git) { $git.Source } else { "Git is not on PATH" })

$python = Get-Command python3 -ErrorAction SilentlyContinue
if (-not $python) { $python = Get-Command python -ErrorAction SilentlyContinue }
$pythonOk = $false
$pythonDetail = "Python 3.11+ not found"
if ($python) {
    try {
        $versionText = & $python.Source -c "import sys; print('.'.join(map(str, sys.version_info[:3])))"
        $version = [version]$versionText
        $pythonOk = $version -ge [version]"3.11"
        $pythonDetail = "Python $versionText ($($python.Source))"
    } catch {
        $pythonDetail = "Could not read Python version: $($_.Exception.Message)"
    }
}
Write-Check "Python 3.11+" $pythonOk $pythonDetail

$moduleOk = $false
$moduleDetail = "Install the Python modules required by the pinned upstream release"
if ($pythonOk) {
    try {
        & $python.Source -c "import httplib2, clang" 2>$null
        $moduleOk = $LASTEXITCODE -eq 0
        if ($moduleOk) { $moduleDetail = "httplib2 and clang import successfully" }
    } catch {}
}
Write-Check "Python build modules" $moduleOk $moduleDetail

$sevenZip = Get-Command 7z -ErrorAction SilentlyContinue
if (-not $sevenZip) { $sevenZip = Get-Command 7za -ErrorAction SilentlyContinue }
Write-Check "7-Zip" ($null -ne $sevenZip) $(if ($sevenZip) { $sevenZip.Source } else { "7z/7za not found on PATH" })

$programFilesX86 = [Environment]::GetEnvironmentVariable("ProgramFiles(x86)")
$vswhere = Join-Path $programFilesX86 "Microsoft Visual Studio\Installer\vswhere.exe"
$vsInstall = $null
if (Test-Path $vswhere) {
    $vsInstall = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
}
$vsOk = -not [string]::IsNullOrWhiteSpace($vsInstall)
Write-Check "Visual Studio C++ tools" $vsOk $(if ($vsOk) { $vsInstall } else { "Install Visual Studio C++ build tools for the pinned Chromium version" })

$cl = Get-Command cl.exe -ErrorAction SilentlyContinue
$devEnv = -not [string]::IsNullOrWhiteSpace($env:VSCMD_VER) -or $null -ne $cl
Write-Check "Developer environment" $devEnv $(if ($devEnv) { "Visual Studio developer environment detected" } else { "Open Developer PowerShell/Command Prompt for Visual Studio before building" })

$longPaths = $false
try {
    $value = Get-ItemPropertyValue -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "LongPathsEnabled" -ErrorAction Stop
    $longPaths = $value -eq 1
} catch {}
Write-Check "Windows long paths" $longPaths $(if ($longPaths) { "LongPathsEnabled=1" } else { "Enable Windows long paths and Python long-path support" })

$drive = (Get-Location).Drive
if ($drive -and $drive.Name -match "^[A-Za-z]$") {
    $disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$($drive.Name):'"
    if ($disk) {
        $freeGB = [math]::Round($disk.FreeSpace / 1GB, 1)
        $diskOk = $freeGB -ge $MinimumFreeDiskGB
        Write-Check "Free disk space" $diskOk "$freeGB GB free on $($drive.Name): (recommended minimum $MinimumFreeDiskGB GB)"
    } else {
        $script:Warnings.Add("Could not determine free disk space for the current drive.")
    }
} else {
    $script:Warnings.Add("Run this check from a local drive path to inspect free disk space.")
}

if ($script:Warnings.Count -gt 0) {
    Write-Host ""
    Write-Host "Warnings:" -ForegroundColor Yellow
    $script:Warnings | ForEach-Object { Write-Host " - $_" -ForegroundColor Yellow }
}
if ($script:Failures.Count -gt 0) {
    Write-Host ""
    Write-Host "$($script:Failures.Count) prerequisite(s) need attention." -ForegroundColor Red
    exit 1
}
Write-Host ""
Write-Host "Prerequisite check passed. Review the pinned upstream build requirements before compiling." -ForegroundColor Green
