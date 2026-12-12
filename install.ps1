<#
    Zen User Styles - installer

    Copies userChrome.css / userContent.css from this folder into the Zen Browser
    profile "chrome" folder. Existing files are backed up first.

    Usage:
        pwsh -File .\install.ps1
        pwsh -File .\install.ps1 -ProfileDir "C:\...\zen\Profiles\<profile>"

    Note: userChrome.css is only read at startup, so fully quit Zen afterwards.
#>
[CmdletBinding()]
param(
    [string]$ProfileDir = ""
)

$ErrorActionPreference = "Stop"

$root  = Split-Path -Parent $MyInvocation.MyCommand.Path
$files = @("userChrome.css", "userContent.css")

foreach ($f in $files) {
    if (-not (Test-Path (Join-Path $root $f))) {
        throw "Missing $f next to this script (expected in $root)."
    }
}

function Get-ChromeFolders {
    $base = Join-Path $env:APPDATA "zen\Profiles"
    if (-not (Test-Path $base)) { throw "Zen profiles not found at $base" }
    Get-ChildItem $base -Directory | ForEach-Object {
        $chrome = Join-Path $_.FullName "chrome"
        if (Test-Path $chrome) {
            [pscustomobject]@{ Profile = $_.Name; Chrome = $chrome }
        }
    }
}

if ($ProfileDir) {
    if (Test-Path (Join-Path $ProfileDir "chrome")) {
        $chromeDir = Join-Path $ProfileDir "chrome"
    } elseif (Test-Path $ProfileDir) {
        $chromeDir = $ProfileDir
    } else {
        throw "Path not found: $ProfileDir"
    }
} else {
    $found = @(Get-ChromeFolders)
    if ($found.Count -eq 0) { throw "No Zen profile with a chrome folder was found." }
    if ($found.Count -gt 1) {
        Write-Host "Multiple profiles found - re-run with -ProfileDir:" -ForegroundColor Yellow
        $found | ForEach-Object { Write-Host ("  {0}`n    {1}" -f $_.Profile, $_.Chrome) }
        throw "Ambiguous target profile."
    }
    $chromeDir = $found[0].Chrome
}

Write-Host "Target: $chromeDir"

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

foreach ($f in $files) {
    $src = Join-Path $root $f
    $dst = Join-Path $chromeDir $f

    if (Test-Path $dst) {
        $stem = [System.IO.Path]::GetFileNameWithoutExtension($f)
        $bak  = Join-Path $chromeDir ("{0}.backup-{1}.css" -f $stem, $stamp)
        Copy-Item -LiteralPath $dst -Destination $bak -Force
        Write-Host ("  backup   {0}  ->  {1}" -f $f, (Split-Path $bak -Leaf))
    }

    Copy-Item -LiteralPath $src -Destination $dst -Force
    Write-Host ("  install  {0}" -f $f)
}

Write-Host ""
Write-Host "Done. Fully quit Zen Browser and start it again (userChrome.css is read only at startup)." -ForegroundColor Green
