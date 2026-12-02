param(
    [Parameter(Mandatory=$true)][string]$ClientPackage,
    [Parameter(Mandatory=$true)][string]$ServerPackage,
    [string]$ReleaseRoot = (Join-Path $env:GITHUB_WORKSPACE "Build/ReleaseChannel")
)
$ErrorActionPreference = "Stop"

function Assert-PackageManifest([string]$PackagePath, [string]$ManifestName) {
    if (!(Test-Path -LiteralPath $PackagePath -PathType Container)) {
        throw "Package directory not found: $PackagePath"
    }
    $manifestPath = Join-Path $PackagePath $ManifestName
    if (!(Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
        throw "Release manifest missing: $manifestPath"
    }
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    $relative = [string]$manifest.executable
    if ([string]::IsNullOrWhiteSpace($relative) -or [IO.Path]::IsPathRooted($relative) -or $relative -match '(^|[\\/])\.\.([\\/]|$)') {
        throw "Unsafe executable path in manifest: $relative"
    }
    $executable = Join-Path $PackagePath $relative
    if (!(Test-Path -LiteralPath $executable -PathType Leaf)) {
        throw "Manifest executable does not exist: $executable"
    }
    $actual = (Get-FileHash -LiteralPath $executable -Algorithm SHA256).Hash
    if ($actual -ne [string]$manifest.sha256) {
        throw "SHA-256 mismatch for $executable"
    }
    return $manifest
}

$clientManifest = Assert-PackageManifest $ClientPackage "omnis-release-manifest.json"
$serverManifest = Assert-PackageManifest $ServerPackage "omnis-server-manifest.json"
if ($clientManifest.platform -ne "Win64" -or $clientManifest.target -ne "Client") {
    throw "Client manifest target/platform mismatch."
}
if ($serverManifest.platform -ne "Win64" -or $serverManifest.target -ne "DedicatedServer") {
    throw "Dedicated server manifest target/platform mismatch."
}
if ($clientManifest.commit -ne $serverManifest.commit) {
    throw "Client and server packages were built from different commits."
}

New-Item -ItemType Directory -Force -Path $ReleaseRoot | Out-Null
$runId = if ($env:GITHUB_RUN_ID) { $env:GITHUB_RUN_ID } else { Get-Date -Format "yyyyMMddTHHmmssZ" }
$staging = Join-Path $ReleaseRoot "candidate-$runId"
$current = Join-Path $ReleaseRoot "current"
$previous = Join-Path $ReleaseRoot "previous"
if (Test-Path $staging) { throw "Refusing to overwrite existing staging candidate: $staging" }
New-Item -ItemType Directory -Force -Path (Join-Path $staging "Client"),(Join-Path $staging "Server") | Out-Null
Copy-Item -Path (Join-Path $ClientPackage "*") -Destination (Join-Path $staging "Client") -Recurse
Copy-Item -Path (Join-Path $ServerPackage "*") -Destination (Join-Path $staging "Server") -Recurse

# Verify copied bytes before changing the active candidate pointer.
$null = Assert-PackageManifest (Join-Path $staging "Client") "omnis-release-manifest.json"
$null = Assert-PackageManifest (Join-Path $staging "Server") "omnis-server-manifest.json"

$previousArchive = Join-Path $ReleaseRoot "previous-$runId"
if (Test-Path $previous) { [IO.Directory]::Move($previous, $previousArchive) }
$hadCurrent = Test-Path $current
if ($hadCurrent) { [IO.Directory]::Move($current, $previous) }

try {
    [IO.Directory]::Move($staging, $current)
    $env:OMNIS_CLIENT_PACKAGE_ROOT = Join-Path $current "Client"
    $env:OMNIS_SERVER_PACKAGE_ROOT = Join-Path $current "Server"
    & (Join-Path $env:GITHUB_WORKSPACE "CI/Tests/smoke_client.ps1")
    & (Join-Path $env:GITHUB_WORKSPACE "CI/Tests/smoke_dedicated_server.ps1")
    if ($LASTEXITCODE -ne 0) { throw "Post-promotion smoke process returned a non-zero exit code." }
    Write-Host "OMNIS candidate promoted atomically: $current"
    if (Test-Path $previous) { Write-Host "Previous known-good candidate preserved: $previous" }
} catch {
    $failure = $_
    if (Test-Path $current) {
        $failed = Join-Path $ReleaseRoot "failed-$runId"
        if (Test-Path $failed) { throw "Rollback cannot preserve failed candidate because path exists: $failed" }
        [IO.Directory]::Move($current, $failed)
    }
    if ($hadCurrent -and (Test-Path $previous)) {
        [IO.Directory]::Move($previous, $current)
        Write-Warning "Automatic rollback restored the previous candidate."
    } else {
        Write-Warning "No previous candidate existed; active candidate has been removed."
    }
    throw $failure
}
