[CmdletBinding()]
param(
    [string]$EngineRoot = $env:UE_ENGINE_ROOT,
    [switch]$SkipVisualStudioCheck
)

$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
$projectFile = Join-Path $repoRoot "Omnis.uproject"
$sourceRoot = Join-Path $repoRoot "Content/Omnis/SourceAssets"

function Require-File([string]$Path, [string]$Label) {
    if (!(Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "$Label not found: $Path"
    }
}

if ([string]::IsNullOrWhiteSpace($EngineRoot)) {
    throw "UE_ENGINE_ROOT is not set. Set it to the Unreal Engine 5.8 installation root."
}
$EngineRoot = (Resolve-Path -LiteralPath $EngineRoot).Path

Require-File $projectFile "Omnis project"
Require-File (Join-Path $EngineRoot "Engine/Build/Build.version") "Unreal Build.version"
Require-File (Join-Path $EngineRoot "Engine/Build/BatchFiles/Build.bat") "Unreal Build.bat"
Require-File (Join-Path $EngineRoot "Engine/Build/BatchFiles/RunUAT.bat") "Unreal RunUAT.bat"
Require-File (Join-Path $EngineRoot "Engine/Binaries/Win64/UnrealEditor-Cmd.exe") "UnrealEditor-Cmd.exe"
Require-File (Join-Path $EngineRoot "Engine/Binaries/DotNET/UnrealBuildTool/UnrealBuildTool.exe") "UnrealBuildTool.exe"

$engineVersion = Get-Content -LiteralPath (Join-Path $EngineRoot "Engine/Build/Build.version") -Raw |
    ConvertFrom-Json
if ([int]$engineVersion.MajorVersion -ne 5 -or [int]$engineVersion.MinorVersion -ne 8) {
    throw "OMNIS requires Unreal Engine 5.8.x; found $($engineVersion.MajorVersion).$($engineVersion.MinorVersion).$($engineVersion.PatchVersion)."
}

$project = Get-Content -LiteralPath $projectFile -Raw | ConvertFrom-Json
if ([string]$project.EngineAssociation -ne "5.8") {
    throw "Omnis.uproject EngineAssociation must be 5.8; found $($project.EngineAssociation)."
}
foreach ($target in @("Omnis.Target.cs", "OmnisEditor.Target.cs", "OmnisServer.Target.cs")) {
    Require-File (Join-Path $repoRoot "Source/$target") "Unreal target"
}

$requiredPlugins = @("OmnisCore", "OmnisGameplay", "OmnisNarrative", "OmnisWorld", "OmnisAI", "OmnisOnline")
$enabledPlugins = @($project.Plugins | Where-Object { $_.Enabled } | ForEach-Object { [string]$_.Name })
foreach ($plugin in $requiredPlugins) {
    if ($enabledPlugins -notcontains $plugin) {
        throw "Required OMNIS plugin is not enabled in Omnis.uproject: $plugin"
    }
    Require-File (Join-Path $repoRoot "Plugins/$plugin/$plugin.uplugin") "Plugin descriptor"
}

if (!(Test-Path -LiteralPath $sourceRoot -PathType Container)) {
    throw "Source asset directory is missing: $sourceRoot"
}
$objFiles = @(Get-ChildItem -LiteralPath $sourceRoot -Filter "*.obj" -File -Recurse)
$mtlFiles = @(Get-ChildItem -LiteralPath $sourceRoot -Filter "*.mtl" -File -Recurse)
if ($objFiles.Count -lt 63) {
    throw "Expected at least 63 source OBJ files; found $($objFiles.Count)."
}
if ($mtlFiles.Count -lt 63) {
    throw "Expected at least 63 source MTL files; found $($mtlFiles.Count)."
}

$pointerHeader = "version https://git-lfs.github.com/spec/v1"
$pointers = @()
foreach ($file in $objFiles) {
    $firstLine = Get-Content -LiteralPath $file.FullName -TotalCount 1
    if ($firstLine -eq $pointerHeader) {
        $pointers += $file.FullName
    }
}
if ($pointers.Count -gt 0) {
    $pointerList = $pointers -join [Environment]::NewLine
    throw "Git LFS assets are not hydrated. Run 'git lfs pull' and retry. Pointer files: $pointerList"
}

if (!$SkipVisualStudioCheck) {
    $programFilesX86 = [Environment]::GetEnvironmentVariable("ProgramFiles(x86)")
    $vswhere = if ($programFilesX86) {
        Join-Path $programFilesX86 "Microsoft Visual Studio/Installer/vswhere.exe"
    } else { $null }

    if (!$vswhere -or !(Test-Path -LiteralPath $vswhere -PathType Leaf)) {
        throw "vswhere.exe not found. Install Visual Studio 2022 or pass -SkipVisualStudioCheck only for diagnosis."
    }
    $vsPath = & $vswhere -latest -products "*" -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    if ([string]::IsNullOrWhiteSpace(($vsPath | Out-String).Trim())) {
        throw "Visual Studio 2022 C++ toolchain component is missing. Install 'Desktop development with C++' and MSVC v143."
    }
    $vcvars = Join-Path ($vsPath | Select-Object -First 1) "VC/Auxiliary/Build/vcvars64.bat"
    Require-File $vcvars "Visual Studio x64 C++ environment"
}

$git = Get-Command git -ErrorAction SilentlyContinue
if (!$git) {
    throw "Git was not found on PATH. Install Git for Windows and Git LFS."
}
$gitLfsVersion = & git -C $repoRoot lfs version 2>&1
if ($LASTEXITCODE -ne 0) {
    throw "Git LFS is not available. Install Git LFS, then run 'git lfs install' and 'git lfs pull'."
}

$report = [ordered]@{
    result = "PREFLIGHT_PASSED"
    product = "OMNIS: El Último Ciclo"
    repository = "jhonbaza403/omnis-game"
    engine = "$($engineVersion.MajorVersion).$($engineVersion.MinorVersion).$($engineVersion.PatchVersion)"
    engineRoot = $EngineRoot
    platform = "Win64"
    targets = @("OmnisEditor", "Omnis", "OmnisServer")
    enabledOmnisPlugins = $requiredPlugins
    objSources = $objFiles.Count
    mtlSources = $mtlFiles.Count
    lfs = ($gitLfsVersion | Out-String).Trim()
    visualStudioCheck = !$SkipVisualStudioCheck
    checkedAtUtc = [DateTime]::UtcNow.ToString("o")
    note = "Environment preflight only. This does not compile, cook, materialize, or certify OMNIS."
}
$reportJson = $report | ConvertTo-Json -Depth 6
$logDir = Join-Path $repoRoot "Saved/Logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$reportPath = Join-Path $logDir ("omnis_windows_preflight_" + [DateTime]::UtcNow.ToString("yyyyMMddTHHmmssfffZ") + ".json")
Set-Content -LiteralPath $reportPath -Value $reportJson -Encoding utf8

Write-Host $reportJson
Write-Host ""
Write-Host "Preflight passed. Next command:"
Write-Host "  pwsh -NoProfile -File Tools/Build/build_omnis_windows.ps1 -IncludeServer"
Write-Host "Preflight evidence: $reportPath"
