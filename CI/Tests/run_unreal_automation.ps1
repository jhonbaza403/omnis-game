$ErrorActionPreference = "Stop"
$project = Join-Path $env:GITHUB_WORKSPACE "Omnis.uproject"
$editor = Join-Path $env:UE_ENGINE_ROOT "Engine/Binaries/Win64/UnrealEditor-Cmd.exe"
$runId = if ($env:GITHUB_RUN_ID) { $env:GITHUB_RUN_ID } else { Get-Date -Format "yyyyMMddTHHmmssZ" }
$logDir = Join-Path $env:GITHUB_WORKSPACE "Saved/Logs"
$reportDir = Join-Path $env:GITHUB_WORKSPACE "Saved/Automation/$runId"
$log = Join-Path $logDir "omnis_unreal_automation_$runId.log"
New-Item -ItemType Directory -Force -Path $logDir,$reportDir | Out-Null
if (!(Test-Path $project)) { throw "Missing project: $project" }
if (!(Test-Path $editor)) { throw "UnrealEditor-Cmd.exe missing: $editor" }

$ueArgs = @(
    $project, "-unattended", "-nop4", "-nosplash", "-nullrhi",
    "-ExecCmds=Automation RunTests Omnis; Quit",
    "-TestExit=Automation Test Queue Empty",
    "-ReportExportPath=$reportDir",
    "-AbsLog=$log"
)
& $editor @ueArgs 2>&1 | Tee-Object -FilePath $log
if ($LASTEXITCODE -ne 0) { throw "Unreal Automation exited with code $LASTEXITCODE. Log: $log" }

$requiredTests = @(
    "Omnis.Experience.Systems",
    "Omnis.Narrative.CharacterLifeState",
    "Omnis.Narrative.QuestFailureConsequences",
    "Omnis.Economy.AutonomousRegionalProduction",
    "Omnis.Persistence.SnapshotRoundTrip",
    "Omnis.Time.CalendarBoundaries",
    "Omnis.Economy.SupplyDemandRoundTrip",
    "Omnis.Runtime.Foundation"
)
$logText = Get-Content -LiteralPath $log -Raw
foreach ($testName in $requiredTests) {
    if (!$logText.Contains($testName)) { throw "Required Unreal Automation test did not appear in log: $testName" }
}
if ($logText -match "Result=Failed|Result=\{Failed\}|Automation Test Failed|Test Completed\. Result=Failed") {
    throw "Unreal Automation reported a failed test. Inspect $log"
}
if ($logText -notmatch "Automation Test Queue Empty") {
    throw "Unreal Automation did not report an empty test queue. Inspect $log"
}
$reportFiles = @(Get-ChildItem -LiteralPath $reportDir -File -Recurse -ErrorAction SilentlyContinue)
if ($reportFiles.Count -eq 0) { throw "Unreal Automation report directory is empty: $reportDir" }
"UE Automation: $($requiredTests.Count) required tests found; report files=$($reportFiles.Count)"
"UE Automation log: $log"
