# OMNIS — Release readiness audit

**Audit date:** 2026-12-01  
**Repository:** jhonbaza403/omnis-game  
**Working branch:** audit/omnis-360-baseline  
**Baseline SHA inspected before this report:** 43d046f120eae25d7568068aeebb8825add33948  
**Main branch:** main (kept unchanged)  
**PR:** #1 — Venezuela World Pack; remains Draft.

## Executive disposition

**NO-GO for public release.** The repository contains a substantial Unreal Engine 5.8 C++ implementation and static validation, but there is no commit-bound evidence of a successful native UHT/UBT build, Unreal Automation run, native world materialization, packaged client/server, or platform certification.

This document is an evidence ledger, not a declaration that missing gates have passed.

## Evidence observed

| Area | Evidence at inspected baseline | Disposition |
|---|---|---|
| Source repository | GitHub repository is active; main and the audit branch are separate | Confirmed |
| Branch integration | Audit branch was 103 commits ahead of main; PR #1 was open and Draft | Do not merge |
| Engine | Omnis.uproject declares Unreal Engine 5.8 | Configuration only |
| Core code | 230 C++ source/header files in the audit branch tree | Exists; not compiled |
| OMNIS plugins | Six project plugins are enabled | Descriptors/modules exist; not six independently certified gameplay systems |
| Source content | 63 OBJ and 63 MTL sources are represented through Git LFS | LFS hydration must be proven on the build machine |
| Native Unreal content | 0 tracked .uasset and 0 tracked .umap at baseline | No native map/assets evidenced in Git |
| Static tests | 72 Python test methods were present | Static/source-contract checks only |
| Unreal Automation | Eight C++ automation registrations were present | Execution not evidenced |
| Static workflow | Run 46216574404 completed successfully | Static validation only |
| Windows Unreal release gate | Run 46216574337 completed as cancelled | Native build not passed |
| Build artifacts | No client/server artifact was returned for the inspected native run | Not packaged |
| GitHub Releases | No published release was returned by the repository releases endpoint | Not published |
| Platforms | Matrix marks Windows, Xbox, PlayStation, Cloud Gaming, multiplayer and cross-play/progression as unaccredited | Not certified |

The source OBJ files are LFS pointers in the Git tree. One inspected sample declared an underlying object size of 938 bytes; the pointer file itself is not a usable mesh. The native build pipeline must hydrate and import real object data.

## Changes made in this readiness pass

The changes in this branch are intentionally scoped to quality gates and local preparation:

1. All narrative/life/economy Unreal Automation registrations are now inside the WITH_DEV_AUTOMATION_TESTS guard, including the third regional-economy test.
2. A Python regression test now checks that the whole automation source file remains guarded.
3. Tools/Build/preflight_omnis_windows.ps1 checks the UE 5.8 installation, UBT/UAT/editor binaries, Visual Studio 2022 C++ toolchain, project/plugin descriptors, Git LFS availability and hydration of the 63 OBJ/MTL source files. It writes a JSON preflight report under Saved/Logs.
4. Packaged-client smoke testing now requires the actual Omnis_OpenWorld map to load and remain running briefly.
5. Dedicated-server smoke testing now requires both Omnis_OpenWorld map loading and NetDriver initialization.
6. No existing map, source mesh, asset, save, branch or production ref is deleted or overwritten by these changes.

## Local Windows preparation

Run from the repository root in PowerShell 7. Adjust the engine path to the installation on the machine:

    $env:UE_ENGINE_ROOT = "C:Program FilesEpic GamesUE_5.8"
    git lfs install
    git lfs pull
    pwsh -NoProfile -File Tools/Build/preflight_omnis_windows.ps1

Use the actual installation directory on the machine. The preflight is read-only except for writing its JSON report under the ignored Saved/Logs directory.

After preflight succeeds, build the three native targets:

    pwsh -NoProfile -File Tools/Build/build_omnis_windows.ps1 -IncludeServer

Then run the Windows GitHub Actions release gate on audit/omnis-360-baseline using the runner described in Docs/BUILD/UE58_SELF_HOSTED_RUNNER.md.

The workflow requires:
- a trusted self-hosted Windows x64 runner with labels self-hosted, Windows, X64, omnis-ue58;
- repository Actions variable UE_ENGINE_ROOT pointing to the root containing Engine/Build/Build.version;
- Unreal Engine 5.8.x and Visual Studio 2022 C++ toolchain on that runner;
- Git LFS available and the source meshes hydrated.

Do not expose the runner registration token. Do not run untrusted pull-request code on a personal runner.

## Mandatory gates before PR #1 can leave Draft

- [ ] Windows runner is online and idle with the exact labels.
- [ ] Repository variable UE_ENGINE_ROOT is correct.
- [ ] LFS hydration preflight passes for all source meshes.
- [ ] UBT builds OmnisEditor, Omnis, and OmnisServer on UE 5.8.x.
- [ ] Native map is created and non-empty; at least 63 valid native art assets and 10 materials are verified.
- [ ] All eight required Unreal Automation tests report success.
- [ ] Win64 client cooks/packages and the executable loads Omnis_OpenWorld.
- [ ] Win64 dedicated server cooks/packages, loads Omnis_OpenWorld, initializes its NetDriver and remains running during smoke.
- [ ] Client and server manifests refer to the same commit and their executable SHA-256 values validate.
- [ ] Candidate promotion/rollback smoke tests pass.
- [ ] Art and code licence provenance, security review, accessibility and performance evidence are reviewed.
- [ ] PR review and all required checks are green on the exact candidate SHA.

## Platform release gates

PC Win64 build evidence does not certify PlayStation 5, Xbox Series X/S, Xbox Cloud Gaming, cross-play or cross-progression. Each requires its own authorized SDK/hardware/service access and official approval where applicable. These remain unaccredited.

## Branch safety

- Work remains on audit/omnis-360-baseline.
- main is not changed.
- PR #1 remains Draft and must not be merged merely because static validation passes.
- No release tag or public package is created by this audit.
- Native certification is still an external execution step requiring the actual UE 5.8 toolchain and runner.

**Final state: engineering foundation and release preparation are present; build and release are not certified.**
