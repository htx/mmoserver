<#
.SYNOPSIS
Downloads planet heightmaps into data\heightmaps\<planet>.swhf (Windows).

.DESCRIPTION
The Windows counterpart of download.sh. The files are assets of this
repository's 0.7.0 release, 50-90 MB per planet, and are checked
against SHA256SUMS. A file that is there already is kept, also one of your
own bake; -Force replaces it if it isn't the release's. Uses curl.exe, which
ships with Windows 10 and later.

.EXAMPLE
tools\heightmaps\download.ps1 tatooine lok
tools\heightmaps\download.ps1            # all planets
#>
[CmdletBinding()]
param(
    [switch]$Force,
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Planets
)

$ErrorActionPreference = 'Stop'

# HEIGHTMAPS_URL: a mirror
$baseUrl = if ($env:HEIGHTMAPS_URL) { $env:HEIGHTMAPS_URL } else { 'https://github.com/htx/mmoserver/releases/download/0.7.0' }
$projectDir = (Resolve-Path "$PSScriptRoot\..\..").Path
$dest = Join-Path $projectDir 'data\heightmaps'

$checksums = [ordered]@{}
foreach ($line in Get-Content (Join-Path $PSScriptRoot 'SHA256SUMS')) {
    $parts = $line -split '\s+', 2
    if ($parts.Count -eq 2) { $checksums[$parts[1].TrimStart('*') -replace '\.swhf$', ''] = $parts[0].ToLowerInvariant() }
}

if (-not $Planets) { $Planets = @($checksums.Keys) }
$Planets = @($Planets | ForEach-Object { $_.ToLowerInvariant() })
foreach ($planet in $Planets) {
    if (-not $checksums.Contains($planet)) { throw "unknown planet '$planet' (known: $($checksums.Keys -join ' '))" }
}

if (-not (Get-Command 'curl.exe' -ErrorAction SilentlyContinue)) {
    throw 'curl.exe is required (included with Windows 10 and later)'
}

function Get-Sha256([string]$Path) {
    (Get-FileHash -Algorithm SHA256 $Path).Hash.ToLowerInvariant()
}

New-Item -ItemType Directory -Force $dest | Out-Null
# Work inside the destination so the final move is a rename: an interrupted
# run never leaves a partial file behind that a later run would keep.
$tmp = Join-Path $dest ".download.$PID"
New-Item -ItemType Directory -Force $tmp | Out-Null

try {
    foreach ($planet in $Planets) {
        $file = "$planet.swhf"
        $expected = $checksums[$planet]
        $target = Join-Path $dest $file

        if (Test-Path $target) {
            if ((Get-Sha256 $target) -eq $expected) {
                Write-Host "${planet}: already present, skipping"
                continue
            }
            if (-not $Force) {
                Write-Host "${planet}: present, but not the release's file: kept (-Force replaces it)"
                continue
            }
        }

        Write-Host "${planet}: downloading $file"
        $download = Join-Path $tmp $file
        & curl.exe --fail --location --proto-redir '=https' --tlsv1.2 --retry 3 --output $download "$baseUrl/$file"
        if ($LASTEXITCODE -ne 0) { throw "download of $file failed" }

        $actual = Get-Sha256 $download
        if ($actual -ne $expected) { throw "$file checksum mismatch (expected $expected, got $actual)" }

        Move-Item -Force $download $target
        Write-Host "${planet}: ok"
    }
}
finally {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
