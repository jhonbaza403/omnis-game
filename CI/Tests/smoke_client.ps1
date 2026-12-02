$ErrorActionPreference = "Stop"
$root = if ($env:GITHUB_WORKSPACE) {
    $env:GITHUB_WORKSPACE
} else {
    (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
}
$packageRoot = if ($env:OMNIS_CLIENT_PACKAGE_ROOT) {
    $env:OMNIS_CLIENT_PACKAGE_ROOT
} else {
    Join-Path $root "Build/Omnis/Windows"
}
$exe = Get-ChildItem -Path $packageRoot -Filter "Omnis.exe" -File -Recurse |
    Select-Object -First 1
if ($null -eq $exe) { throw "Packaged Omnis.exe was not found under: $packageRoot" }

$log = Join-Path $exe.DirectoryName "omnis-client-smoke.log"
if (Test-Path $log) { Remove-Item -LiteralPath $log -Force }
$map = "/Game/Omnis/Maps/Omnis_OpenWorld"
$arguments = @(
    "-game",
    "-map=$map",
    "-nullrhi",
    "-unattended",
    "-log",
    ('-AbsLog="' + $log + '"')
)
$process = Start-Process -FilePath $exe.FullName -ArgumentList $arguments -WorkingDirectory $exe.DirectoryName -PassThru
try {
    $ready = $false
    for ($i = 0; $i -lt 90; $i++) {
        Start-Sleep -Seconds 1
        if (Test-Path $log) {
            $content = Get-Content -LiteralPath $log -Raw
            if ($content -match "(?im)LoadMap:.*Omnis_OpenWorld|Bringing World .*Omnis_OpenWorld") {
                $ready = $true
                break
            }
        }
        if ($process.HasExited) {
            throw "Client exited before OMNIS map readiness (exit $($process.ExitCode)). Log: $log"
        }
    }
    if (!$ready) {
        throw "Client did not load $map within 90 seconds. Log: $log"
    }
    Start-Sleep -Seconds 5
    if ($process.HasExited) {
        throw "Client exited immediately after loading the OMNIS map (exit $($process.ExitCode)). Log: $log"
    }
    "OMNIS packaged client map startup passed: $($exe.FullName)"
} finally {
    if (!$process.HasExited) { Stop-Process -Id $process.Id -Force }
}
