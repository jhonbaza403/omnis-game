# OMNIS — Worldwide Launch Runbook

**Product:** OMNIS: El Último Ciclo  
**Engine:** Unreal Engine 5.8.x  
**Source of truth:** `jhonbaza403/omnis-game`  
**Release scope:** PlayStation 5, Xbox Series X, Xbox Series S, Xbox Cloud Gaming, Windows PC and online multiplayer. Cross-play and cross-progression are launch features only after platform-specific approval and end-to-end evidence.

This runbook is the operational contract for preparing, certifying, publishing and operating a worldwide release. It does not convert missing SDK access, unexecuted tests or external approvals into completed work.

## 1. Release command structure

| Function | Accountable owner | Required output |
|---|---|---|
| Executive release owner | Studio release owner | Go/no-go decision, scope and launch window |
| Build/release engineering | Build owner | Reproducible packages, signed manifests, rollback plan |
| Platform certification | Platform owner | Sony/Microsoft requirements and formal certification results |
| Online services | Online service owner | Production capacity, SLOs, incident response and restore proof |
| Game QA | QA owner | Functional, compatibility, performance and regression evidence |
| Security/privacy | Security owner | Threat review, vulnerability closure, privacy/data-flow review |
| Legal/compliance | Legal owner | Ratings, age/privacy, consumer, IP and regional approvals |
| Localization/accessibility | Content QA owner | Language sign-off, accessibility and input/device coverage |
| Player support | Support owner | Support workflows, status page, escalation and refund routing |

A person may hold more than one function, but every sign-off must identify its accountable owner and evidence.

## 2. Release topology

### Game clients

- Keep gameplay rules and simulation in the shared OMNIS core.
- Isolate platform identity, entitlements, achievements, cloud saves, invitations, presence, commerce and privacy behind platform adapters.
- Do not call a platform SDK directly from shared gameplay code.
- Feature-gate platform services by platform and environment; fail closed when a required service is unavailable.
- Keep client secrets out of packages and logs.

### Online services

- Use dedicated servers as the authority for shared/competitive state, inventory grants, rewards, economy transactions and match outcomes.
- Treat client state as untrusted input. Validate ownership, ranges, rate limits, replay protection and idempotency server-side.
- Separate authentication, player profile, entitlement, matchmaking/session, persistence, telemetry and moderation boundaries.
- Use versioned APIs and versioned save schemas. Maintain compatibility between the current live client, supported previous client and server during rollout.
- Use regional deployment only after latency, data residency, operational ownership and failover are defined.
- Provide health/readiness endpoints, graceful shutdown, draining, autoscaling limits, rate limiting and overload protection.
- Keep a tested restore path for player data; backups are not accepted until a timed restore drill passes.

### Cross-play

Cross-play is not assumed just because the same Unreal build runs on different devices. Validate each permitted pair: PS5↔Xbox, PS5↔PC, Xbox↔PC, and all supported combinations. Include account linking, invitations, parties, matchmaking pools, platform privacy/parental settings, voice policy, blocks/reports and entitlement restrictions. Default feature flags to disabled until the pair has passed tests and platform approval.

### Cross-progression

- Use a stable OMNIS account identifier distinct from platform IDs.
- Require explicit account-link consent and a safe unlink/recovery process.
- Make cloud-save writes versioned, idempotent and conflict-aware.
- Define authoritative ownership for purchases, currencies, consumables, rewards and platform-exclusive entitlements.
- Never silently overwrite a newer save with an older platform snapshot.
- Test unlink/relink, account recovery, concurrent writes, partial outages and entitlement revocation.

## 3. Build and artifact policy

Every release candidate is bound to one immutable commit and one engine/SDK toolchain. The artifact manifest must contain:

- Product/version/build number and release channel.
- Platform, hardware family and build configuration.
- Commit SHA and source branch/tag.
- Unreal Engine version and platform SDK/GDK version.
- Build workflow/run ID and runner identity.
- Package filename, size and SHA-256.
- Cook/compile/test results and report references.
- Signing/package identity references (never private signing material).
- Certification result reference where required.
- Build timestamp in UTC.

Never reuse a Win64 artifact as evidence for a console build. Never reuse Series X evidence as Series S evidence. Keep PS5 and Xbox SDKs, signing keys, certificates, store tokens and partner credentials only in approved secure environments.

## 4. Platform release gates

### Windows PC

1. Run UE 5.8 UHT/UBT for Editor, Game and Dedicated Server.
2. Cook/package the shipping configuration; verify prerequisites, redistributables, input, graphics scalability and supported hardware.
3. Run Unreal Automation, client/server smoke, save/load, update and uninstall/reinstall tests.
4. Test minimum/recommended/high-end CPU, GPU, RAM, storage and driver combinations.
5. Validate crash reporting, privacy notices, EULA, ratings, store metadata, achievements/cloud saves where supported and update/rollback.
6. Publish to a private test channel before staged rollout.

### Xbox Series X and Series S

1. Confirm partner onboarding, title/product identity, agreements and authorized GDK/SDK access.
2. Build separate device configurations using the approved Unreal/GDK integration on an authorized runner.
3. Validate memory budgets, CPU/GPU frame time, storage, suspend/resume, sign-in/out, controller, accessibility, network loss, multiplayer and system error paths on physical hardware.
4. Run applicable Xbox Requirements and pre-certification checks.
5. Submit the correct packages and metadata through Partner Center; retain the formal certification outcome.
6. Release only through the approved Xbox publishing flow.

Series X and Series S are independent acceptance targets. A result for one does not pass the other.

### PlayStation 5

1. Confirm PlayStation Partners onboarding, agreements and access approval.
2. Confirm the studio's authorized Unreal console access and PS5 platform extension files.
3. Use a secure runner and approved PS5 development kit.
4. Build, cook, package and sign using the licensed SDK toolchain.
5. Validate performance, memory, suspend/resume, storage, controllers, network, account/entitlement, accessibility and all applicable platform requirements on hardware.
6. Submit through the official PlayStation certification process and retain the formal result.
7. Publish only after approval and store configuration are complete.

No SDK, private platform extension, development kit credential or signing key may be committed to Git.

### Xbox Cloud Gaming

Treat cloud availability as a service onboarding and experience gate, not an independent console executable. Verify Xbox has accepted/enabled the title for the service. Test streaming start, controller input, session latency, reconnect, suspension/resume, save consistency, error recovery, supported clients and player support. A console certification does not guarantee cloud catalogue inclusion.

### Online multiplayer

- Prove dedicated-server builds on the same commit as clients.
- Test matchmaking, party/session lifecycle, reconnect, host/server loss, graceful drain, region selection and version mismatch.
- Test concurrency ramp, soak, peak load, database pressure, queue saturation and dependency failure.
- Validate authoritative inventory/economy/reward flows, anti-cheat strategy, abuse reporting and moderation operations.
- Measure p50/p95/p99 latency, packet loss, server tick/frame time, crash-free sessions, queue time and match completion.
- Perform backup/restore and regional recovery drills before release.

## 5. Quality, accessibility and worldwide readiness

Before global go-live, the release owner must collect:

- Complete gameplay progression test from new account through the full release-critical loop.
- No unresolved blocker or critical severity defects; documented disposition for all lower-severity issues.
- Performance budgets per device and stable frame-time/memory evidence on real hardware.
- Accessibility review: remapping, subtitles, readable UI, contrast, text scaling, safe areas, color-independent cues and supported input.
- Localization QA for every launch language: UI fit, fonts, date/time/number formats, text direction where applicable, voice/subtitle consistency and store metadata.
- Regional ratings/classification and legal review; privacy notices, consent, data retention/deletion and age-appropriate controls.
- IP/licence provenance for code, fonts, music, voice, images, source assets and third-party components.
- Storefront assets, screenshots, trailers, descriptions, supported-language declarations, pricing, release date and customer support links.

Do not claim a territory or language is supported until its storefront and legal requirements are approved.

## 6. Observability and incident readiness

Required production dashboards:

- Availability, crash-free sessions, client/server crash rate.
- Matchmaking queue time, match start/failure, disconnect and reconnect.
- Server tick time, CPU, memory, network, storage and autoscaling.
- API latency/error rate, database saturation, queue lag and dependency health.
- Save failures, progression conflicts, entitlement mismatches and transaction anomalies.
- Abuse reports, moderation queue and anti-cheat alerts.

Required operations:

- Status page and player-facing incident communication.
- On-call rotation, severity definitions, escalation tree and incident commander.
- Runbooks for login outage, matchmaking outage, server overload, save corruption, entitlement failure, exploit/cheat incident and regional outage.
- Feature flags and kill switches for optional services/features.
- Staged rollout with canary cohort, pause criteria and rollback owner.
- Post-incident review with corrective actions.

Telemetry must be privacy-reviewed, data-minimized and free of secrets or unnecessary personal data.

## 7. Rollback and data safety

Rollback is not simply redeploying an older executable. Before launch:

1. Keep immutable prior client/server artifacts and manifests.
2. Verify database migrations are backward compatible during the rollback window.
3. Test rollback of service version, configuration and content separately.
4. Use expand/migrate/contract for schema changes; never remove fields while older live clients still depend on them.
5. Preserve player progress and reconcile writes during partial outages.
6. Exercise restore from backups into an isolated environment and measure RPO/RTO.
7. Document when a rollback is unsafe and a forward fix is required.

## 8. Global release sequence

1. **Internal development:** native build, automation and world content materialization.
2. **Platform technical alpha:** authorized kits, SDK integration and platform-specific tests.
3. **Closed QA:** full functional, compatibility, security, performance and online testing.
4. **Platform certification:** submit and resolve formal findings for each console.
5. **Cloud service onboarding:** only after Xbox confirms eligibility and enables the title.
6. **Limited release:** controlled cohort/region, live monitoring and rollback rehearsal.
7. **Worldwide release:** only after all required platform and service gates pass.
8. **Live operations:** monitoring, patching, moderation, support and incident response.

## 9. Go/no-go rule

The worldwide launch is **NO-GO** if any required platform is not certified/approved, any required hardware test is missing, the world/package is incomplete, a critical security or data-loss issue remains, multiplayer load/recovery is unproven, legal/rating/storefront approvals are missing, or the release/restore drill has not passed.

The release matrix in `Config/Release/worldwide-platform-matrix.json` is the canonical list of destinations and evidence gates. A platform can be marked accredited only with commit-bound build evidence, hardware test reports and the applicable official approval. Documentation, a successful static workflow, or a developer's intention is not accreditation.

## 10. Current repository facts at time of writing

- Static repository validation passed for commit `00b6d51d6f11885bae01c20941dfc5054115b6b5`.
- The Windows Unreal 5.8 release workflow still requires a registered self-hosted runner with label `omnis-ue58` and repository variable `UE_ENGINE_ROOT`.
- The existing Windows pipeline targets Win64 only. It does not produce PS5 or Xbox packages.
- The native Linux workflow also requires a registered runner and an installed Unreal Engine 5.8 environment.
- Prior repository inspection found source OBJ assets but no verified native world package; materialization and Unreal execution remain release blockers.
- No Sony/Microsoft platform certification, console kit test, Xbox Cloud Gaming enablement or complete online production load/restore evidence has been provided.

**Disposition: release preparation documented; worldwide launch not certified.** This is the safe and truthful release status until all gates are evidenced.
