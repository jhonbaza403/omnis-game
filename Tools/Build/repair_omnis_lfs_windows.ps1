[CmdletBinding()]
param(
    [string]$MasterRoot = (Join-Path $HOME "OMNIS-UE58-GITHUB"),
    [string[]]$SourceRoots = @(
        (Join-Path $HOME "omnis-game"),
        (Join-Path $HOME "OMNIS-UE58-WORK")
    ),
    [string]$Remote = "origin",
    [string]$Branch = "audit/omnis-360-baseline"
)

$ErrorActionPreference = "Stop"
$PointerHeader = "version https://git-lfs.github.com/spec/v1"

function Invoke-Git {
    param(
        [string]$Repository,
        [string[]]$Arguments
    )
    $output = & git -C $Repository @Arguments 2>&1
    $code = $LASTEXITCODE
    if ($code -ne 0) {
        throw ('Git command failed (' + $code + '): git -C "' + $Repository + '" ' + ($Arguments -join ' ') + [Environment]::NewLine + ($output -join [Environment]::NewLine))
    }
    return $output
}

function Get-LfsObjectPath {
    param([string]$ObjectRoot, [string]$Oid)
    $first = Join-Path $ObjectRoot $Oid.Substring(0,2)
    $second = Join-Path $first $Oid.Substring(2,2)
    return (Join-Path $second $Oid)
}

function Test-ObjectHash {
    param([string]$Path, [string]$Oid)
    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
    try {
        return ((Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant() -eq $Oid)
    }
    catch {
        return $false
    }
}

function Copy-VerifiedObject {
    param([string]$SourceFile, [string]$TargetFile, [string]$Oid)
    if (!(Test-ObjectHash -Path $SourceFile -Oid $Oid)) { return $false }
    $parent = Split-Path -Parent $TargetFile
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
    if (!(Test-ObjectHash -Path $TargetFile -Oid $Oid)) {
        Copy-Item -LiteralPath $SourceFile -Destination $TargetFile -Force
    }
    return (Test-ObjectHash -Path $TargetFile -Oid $Oid)
}

Write-Host "===== OMNIS GIT LFS REPAIR =====" -ForegroundColor Cyan

if (!(Test-Path -LiteralPath $MasterRoot -PathType Container)) {
    throw "Official clone not found: $MasterRoot"
}
$MasterRoot = (Resolve-Path -LiteralPath $MasterRoot).Path
$origin = [string](Invoke-Git -Repository $MasterRoot -Arguments @("remote", "get-url", $Remote) | Select-Object -First 1)
$origin = $origin.Trim()
if ($origin -notmatch "github\.com[:/]jhonbaza403/omnis-game(?:\.git)?$") {
    throw "Remote '$Remote' is not the official repository: $origin"
}

$status = @(Invoke-Git -Repository $MasterRoot -Arguments @("status", "--porcelain"))
if ($status.Count -gt 0) {
    throw "Official clone has local changes. Nothing was changed or overwritten: $($status -join [Environment]::NewLine)"
}

Invoke-Git -Repository $MasterRoot -Arguments @("lfs", "install") | Out-Host
Invoke-Git -Repository $MasterRoot -Arguments @("fetch", $Remote, $Branch) | Out-Host

$objectRootRaw = Invoke-Git -Repository $MasterRoot -Arguments @("rev-parse", "--git-path", "lfs/objects")
$objectRoot = [string]($objectRootRaw | Select-Object -First 1)
if (![IO.Path]::IsPathRooted($objectRoot)) {
    $objectRoot = Join-Path $MasterRoot $objectRoot
}
New-Item -ItemType Directory -Force -Path $objectRoot | Out-Null

$manifest = Invoke-Git -Repository $MasterRoot -Arguments @("lfs", "ls-files", "--long", "$Remote/$Branch")
$required = @()
foreach ($line in $manifest) {
    if ("$line" -match '^(?<oid>[0-9a-f]{64})\s+[*-]\s+(?<path>.+)$') {
        $required += [PSCustomObject]@{
            Oid = $Matches.oid.ToLowerInvariant()
            Path = $Matches.path.Trim()
        }
    }
}
if ($required.Count -eq 0) {
    throw "No Git LFS files were found for $Remote/$Branch. Refusing to guess."
}

Write-Host "LFS objects required by candidate branch: $($required.Count)" -ForegroundColor Yellow
$sourceInfo = @()
foreach ($source in $SourceRoots) {
    if (!(Test-Path -LiteralPath $source -PathType Container)) { continue }
    $resolved = (Resolve-Path -LiteralPath $source).Path
    $gitDirRaw = Invoke-Git -Repository $resolved -Arguments @("rev-parse", "--git-path", "lfs/objects")
    $gitDir = [string]($gitDirRaw | Select-Object -First 1)
    if (![IO.Path]::IsPathRooted($gitDir)) { $gitDir = Join-Path $resolved $gitDir }
    $sourceInfo += [PSCustomObject]@{ Root = $resolved; ObjectRoot = $gitDir }
}

$recovered = [System.Collections.Generic.List[string]]::new()
$alreadyPresent = [System.Collections.Generic.List[string]]::new()
$missing = [System.Collections.Generic.List[string]]::new()

foreach ($item in $required) {
    $targetObject = Get-LfsObjectPath -ObjectRoot $objectRoot -Oid $item.Oid
    if (Test-ObjectHash -Path $targetObject -Oid $item.Oid) {
        $alreadyPresent.Add($item.Oid)
        continue
    }

    $found = $false
    foreach ($source in $sourceInfo) {
        $candidate = Join-Path $source.Root ($item.Path.Replace('/', [IO.Path]::DirectorySeparatorChar))
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            $firstLine = Get-Content -LiteralPath $candidate -TotalCount 1 -ErrorAction SilentlyContinue
            if ($firstLine -ne $PointerHeader) {
                if (Copy-VerifiedObject -SourceFile $candidate -TargetFile $targetObject -Oid $item.Oid) {
                    $found = $true
                    break
                }
            }
        }

        $sourceObject = Get-LfsObjectPath -ObjectRoot $source.ObjectRoot -Oid $item.Oid
        if (Copy-VerifiedObject -SourceFile $sourceObject -TargetFile $targetObject -Oid $item.Oid) {
            $found = $true
            break
        }
    }

    if ($found) { $recovered.Add($item.Oid) }
    else { $missing.Add("$($item.Oid)  $($item.Path)") }
}

Write-Host "Already present in official clone cache: $($alreadyPresent.Count)"
Write-Host "Recovered from local working trees/caches: $($recovered.Count)"
Write-Host "Still unavailable locally: $($missing.Count)"

if ($missing.Count -gt 0) {
    Write-Warning "The following objects are not present in any scanned local cache or hydrated source file:"
    $missing | ForEach-Object { Write-Host $_ }
    throw "LFS recovery is incomplete. No invalid data will be uploaded."
}

if ($recovered.Count -gt 0) {
    Write-Host "Uploading only SHA-256-verified objects to the official GitHub repository..." -ForegroundColor Cyan
    $pushArgs = @("lfs", "push", "--object-id", $Remote) + @($recovered.ToArray())
    Invoke-Git -Repository $MasterRoot -Arguments $pushArgs | Out-Host
}

Write-Host "Downloading and verifying the candidate branch LFS objects..." -ForegroundColor Cyan
Invoke-Git -Repository $MasterRoot -Arguments @("lfs", "fetch", $Remote, $Branch) | Out-Host

foreach ($item in $required) {
    $targetObject = Get-LfsObjectPath -ObjectRoot $objectRoot -Oid $item.Oid
    if (!(Test-ObjectHash -Path $targetObject -Oid $item.Oid)) {
        throw "LFS object is still missing or hash-invalid after fetch: $($item.Oid)"
    }
}

$localBranch = Invoke-Git -Repository $MasterRoot -Arguments @("branch", "--list", $Branch)
if (@($localBranch).Count -eq 0) {
    Invoke-Git -Repository $MasterRoot -Arguments @("switch", "--track", "-c", $Branch, "$Remote/$Branch") | Out-Host
}
else {
    Invoke-Git -Repository $MasterRoot -Arguments @("switch", $Branch) | Out-Host
}
Invoke-Git -Repository $MasterRoot -Arguments @("lfs", "checkout") | Out-Host

$pointerFiles = @()
foreach ($item in $required) {
    $workingFile = Join-Path $MasterRoot ($item.Path.Replace('/', [IO.Path]::DirectorySeparatorChar))
    if (!(Test-Path -LiteralPath $workingFile -PathType Leaf)) {
        $pointerFiles += "$($item.Path) (missing)"
        continue
    }
    $firstLine = Get-Content -LiteralPath $workingFile -TotalCount 1 -ErrorAction SilentlyContinue
    if ($firstLine -eq $PointerHeader -or !(Test-ObjectHash -Path $workingFile -Oid $item.Oid)) {
        $pointerFiles += $item.Path
    }
}
if ($pointerFiles.Count -gt 0) {
    throw "Some working-tree files are still pointers or fail SHA-256 verification: $($pointerFiles -join [Environment]::NewLine)"
}

Write-Host "LFS REPAIR SUCCESS" -ForegroundColor Green
Write-Host "Official repository: $origin"
Write-Host "Branch: $Branch"
Write-Host "Verified LFS objects: $($required.Count)"
Write-Host "Working directory: $MasterRoot"
Write-Host "The older LOCAL and WORK folders were not modified."
