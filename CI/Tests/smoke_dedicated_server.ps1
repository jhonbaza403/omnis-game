$ErrorActionPreference = "Stop"
$root = if ($env:GITHUB_WORKSPACE) {
    $env:GITHUB_WORKSPACE
} else {
    (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
}
$packageRoot = if ($env:OMNIS_SERVER_PACKAGE_ROOT) {
    $env:OMNIS_SERVER_PACKAGE_ROOT
} else {
    Join-Path $root "Build/OmnisServer/Windows"
}
$exe = Get-ChildItem -Path $packageRoot -Filter "OmnisServer.exe" -File -Recurse |
    Select-Object -First 1
if ($null -eq $exe) { throw "Packaged OmnisServer.exe was not found under: $packageRoot" }

$log = Join-Path $exe.DirectoryName "omnis-server-smoke.log"
if (Test-Path $log) { Remove-Item -LiteralPath $log -Force }
$map = "/Game/Omnis/Maps/Omnis_OpenWorld"
$arguments = @(
    "-server",
    "-map=$map",
    "-log",
    "-unattended",
    "-nullrhi",
    "-port=17777",
    ('-AbsLog="' + $log + '"')
)
$process = Start-Process -FilePath $exe.FullName -ArgumentList $arguments -WorkingDirectory $exe.DirectoryName -PassThru
try {
    $mapReady = $false
    $networkReady = $false
    for ($i = 0; $i -lt 90; $i++) {
        Start-Sleep -Seconds 1
        if (Test-Path $log) {
            $content = Get-Content -LiteralPath $log -Raw
            if ($content -match "(?im)LoadMap:.*Omnis_OpenWorld|Bringing World .*Omnis_OpenWorld") {
                $mapReady = $true
            }
            if ($content -match "GameNetDriver|LogNetVersion|NetDriver") {
                $networkReady = $true
            }
            if ($mapReady -and $networkReady) { break }
        }
        if ($process.HasExited) {
            throw "Dedicated server exited before map/network readiness (exit $($process.ExitCode)). Log: $log"
        }
    }
    if (!$mapReady) { throw "Dedicated server did not load $map within 90 seconds. Log: $log" }
    if (!$networkReady) { throw "Dedicated server did not initialize a NetDriver within 90 seconds. Log: $log" }
    Start-Sleep -Seconds 5
    if ($process.HasExited) {
        throw "Dedicated server exited immediately after readiness (exit $($process.ExitCode)). Log: $log"
    }
    "OMNIS dedicated server map/network startup passed: $($exe.FullName)"
} finally {
    if (!$process.HasExited) { Stop-Process -Id $process.Id -Force }
}
