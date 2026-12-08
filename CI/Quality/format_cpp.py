#!/usr/bin/env python3
"""Format only C++ files changed by the current commit.

The formatter is deliberately scoped to the current commit so a maintenance
run never rewrites the entire legacy codebase. Changes remain in the CI
workspace and are exported as a reviewable patch by the workflow.
"""
from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def run(*args: str, check: bool = True) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        args, cwd=ROOT, text=True, stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT, check=check,
    )


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--fix-safe", action="store_true")
    args = parser.parse_args()

    formatter = shutil.which("clang-format")
    if not formatter:
        print("clang-format is required for the C++ quality gate.", file=sys.stderr)
        return 1

    changed = run(
        "git", "diff-tree", "--no-commit-id", "--name-only", "-r", "HEAD"
    ).stdout.splitlines()
    files = [
        path for path in changed
        if path.endswith((".cpp", ".cc", ".cxx", ".h", ".hpp"))
        and (ROOT / path).is_file()
    ]
    if not files:
        print("No C++ files changed in the current commit; formatting gate is clean.")
        return 0

    if args.fix_safe:
        result = run(formatter, "-i", *files, check=False)
    else:
        result = run(formatter, "--dry-run", "--Werror", *files, check=False)
    print(result.stdout)
    if result.returncode:
        print("clang-format reported a problem in current-commit C++ files.", file=sys.stderr)
        return result.returncode

    verify = run(formatter, "--dry-run", "--Werror", *files, check=False)
    if verify.returncode:
        print(verify.stdout, file=sys.stderr)
        return verify.returncode

    print(f"C++ formatting verified: {len(files)} changed source/header files.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
