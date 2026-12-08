#!/usr/bin/env python3
"""Static structural validation for the Unreal-only OMNIS project.

This does not compile C++, run Unreal Automation, or hydrate Git LFS binaries.
Those checks are performed by the native Unreal 5.8 Windows release workflow.
"""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REQUIRED_PLUGINS = (
    "OmnisCore",
    "OmnisGameplay",
    "OmnisNarrative",
    "OmnisWorld",
    "OmnisAI",
    "OmnisOnline",
)
LFS_HEADER = b"version https://git-lfs.github.com/spec/v1"


def require(condition: bool, message: str) -> None:
    if not condition:
        raise RuntimeError(message)


def tracked_paths() -> list[str]:
    result = subprocess.run(
        ["git", "ls-files", "-z"],
        cwd=ROOT,
        check=True,
        stdout=subprocess.PIPE,
    )
    return [
        item.decode("utf-8", errors="strict")
        for item in result.stdout.split(b"\0")
        if item
    ]


def main() -> int:
    project_path = ROOT / "Omnis.uproject"
    require(project_path.is_file(), "Omnis.uproject is missing")
    project = json.loads(project_path.read_text(encoding="utf-8"))

    require(
        str(project.get("EngineAssociation", "")) == "5.8",
        "Omnis.uproject must declare EngineAssociation 5.8",
    )
    modules = project.get("Modules", [])
    require(
        any(
            item.get("Name") == "Omnis" and item.get("Type") == "Runtime"
            for item in modules
        ),
        "Runtime module Omnis is not declared",
    )

    required_source_files = (
        "Source/Omnis/Omnis.Build.cs",
        "Source/Omnis.Target.cs",
        "Source/OmnisEditor.Target.cs",
        "Source/OmnisServer.Target.cs",
    )
    for relative in required_source_files:
        require((ROOT / relative).is_file(), f"Required Unreal source file missing: {relative}")

    enabled_plugins = {
        str(item.get("Name"))
        for item in project.get("Plugins", [])
        if item.get("Enabled") is True
    }
    source_plugins = []
    for plugin in REQUIRED_PLUGINS:
        require(plugin in enabled_plugins, f"Required plugin not enabled: {plugin}")
        descriptor = ROOT / "Plugins" / plugin / f"{plugin}.uplugin"
        require(descriptor.is_file(), f"Plugin descriptor missing: {descriptor.relative_to(ROOT)}")
        data = json.loads(descriptor.read_text(encoding="utf-8"))
        plugin_modules = data.get("Modules", [])
        require(
            any(module.get("Name") == plugin for module in plugin_modules),
            f"Plugin {plugin} does not declare its matching module",
        )
        source_plugins.append(plugin)

    source_root = ROOT / "Content/Omnis/SourceAssets"
    require(source_root.is_dir(), "Content/Omnis/SourceAssets is missing")
    obj_files = sorted(source_root.rglob("*.obj"))
    mtl_files = sorted(source_root.rglob("*.mtl"))
    require(len(obj_files) >= 63, f"Expected at least 63 source OBJ files; found {len(obj_files)}")
    require(len(mtl_files) >= 63, f"Expected at least 63 source MTL files; found {len(mtl_files)}")

    obj_pointers = []
    for path in obj_files:
        try:
            with path.open("rb") as stream:
                first_line = stream.readline(256).rstrip(b"\r\n")
        except OSError as exc:
            raise RuntimeError(f"Cannot read source mesh {path.relative_to(ROOT)}: {exc}") from exc
        if first_line == LFS_HEADER:
            obj_pointers.append(str(path.relative_to(ROOT)))

    paths = tracked_paths()
    forbidden_prefixes = ("UnityProject/", "CI/Unity/")
    forbidden_files = [
        path for path in paths
        if path.startswith(forbidden_prefixes)
        or path.startswith("Docs/UNITY_")
    ]
    require(
        not forbidden_files,
        "Unity project/pipeline files are not allowed in the active OMNIS tree: "
        + ", ".join(forbidden_files[:20]),
    )

    print("OMNIS Unreal project structure: PASS")
    print("Engine association: 5.8")
    print("Runtime module: Omnis")
    print(f"Required plugins: {len(source_plugins)} ({', '.join(source_plugins)})")
    print(f"Source OBJ: {len(obj_files)}; Git LFS pointer placeholders: {len(obj_pointers)}")
    print(f"Source MTL: {len(mtl_files)}")
    print(f"Tracked paths inspected: {len(paths)}")
    print("Note: native UHT/UBT, map materialization and Automation require the real UE 5.8 runner.")
    if obj_pointers:
        print("LFS hydration remains a separate native-build gate.")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"OMNIS Unreal structure validation: FAIL: {exc}", file=sys.stderr)
        raise SystemExit(1)
