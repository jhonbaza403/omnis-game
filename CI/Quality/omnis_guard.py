#!/usr/bin/env python3
"""Non-destructive OMNIS repository guard.

--fix-safe only normalizes UTF-8 BOM, CRLF/CR line endings and final newlines
in tracked JSON files. It never changes JSON values, C++ source, assets,
project settings, generated binaries, or deployment state.
"""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def tracked_json_files() -> list[Path]:
    result = subprocess.run(
        ["git", "ls-files", "-z", "--", "*.json"],
        cwd=ROOT, check=True, stdout=subprocess.PIPE,
    )
    return [ROOT / raw.decode("utf-8") for raw in result.stdout.split(b"\0") if raw]


def normalize_safe(path: Path) -> bool:
    raw = path.read_bytes()
    normalized = raw.removeprefix(b"\xef\xbb\xbf").replace(b"\r\n", b"\n").replace(b"\r", b"\n")
    if normalized and not normalized.endswith(b"\n"):
        normalized += b"\n"
    if normalized != raw:
        path.write_bytes(normalized)
        return True
    return False


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--fix-safe", action="store_true")
    args = parser.parse_args()

    failures: list[str] = []
    repaired: list[str] = []
    json_files = tracked_json_files()

    for path in json_files:
        try:
            if args.fix_safe and normalize_safe(path):
                repaired.append(str(path.relative_to(ROOT)))
            json.loads(path.read_text(encoding="utf-8"))
        except Exception as exc:
            failures.append(f"JSON {path.relative_to(ROOT)}: {exc}")

    python_files = [
        ROOT / raw.decode("utf-8")
        for raw in subprocess.run(
            ["git", "ls-files", "-z", "--", "*.py"],
            cwd=ROOT, check=True, stdout=subprocess.PIPE,
        ).stdout.split(b"\0") if raw
    ]
    for path in python_files:
        try:
            compile(path.read_bytes(), str(path), "exec")
        except Exception as exc:
            failures.append(f"PYTHON {path.relative_to(ROOT)}: {exc}")

    required = [
        ROOT / "Omnis.uproject",
        ROOT / "Source/Omnis",
        ROOT / "Source/Omnis.Target.cs",
        ROOT / "Source/OmnisEditor.Target.cs",
        ROOT / "Source/OmnisServer.Target.cs",
        ROOT / ".clang-format",
        ROOT / "CI/Quality/format_cpp.py",
        ROOT / "CI/Tests/run_unreal_automation.ps1",
        ROOT / "CI/Tests/smoke_client.ps1",
        ROOT / "CI/Tests/smoke_dedicated_server.ps1",
        ROOT / "CI/Release/promote_candidate.ps1",
        ROOT / "Docs/BUILD/UE58_SELF_HOSTED_RUNNER.md",
        ROOT / "Docs/RELEASE/PLATFORM_CERTIFICATION_MATRIX.md",
        ROOT / "Docs/RELEASE/WORLDWIDE_LAUNCH_RUNBOOK.md",
        ROOT / "Config/Release/worldwide-platform-matrix.json",
        ROOT / "Tests",
        ROOT / "CI/Tests/run_unreal_automation.sh",
        ROOT / "Tools/Build/build_omnis.sh",
    ]
    for path in required:
        if not path.exists():
            failures.append(f"REQUIRED PATH MISSING: {path.relative_to(ROOT)}")

    print(f"Tracked JSON files checked: {len(json_files)}")
    print(f"Tracked Python files syntax-checked: {len(python_files)}")
    print(f"Safe normalizations applied: {len(repaired)}")
    for item in repaired:
        print(f"SAFE-FIX: {item}")
    for item in failures:
        print(f"ERROR: {item}", file=sys.stderr)

    if failures:
        return 1
    print("OMNIS GUARD: PASS")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
