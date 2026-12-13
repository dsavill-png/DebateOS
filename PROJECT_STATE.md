# DebateOS project state

## Executive Snapshot

As of 2026-12-13. Shared state for Dennis Commander and Jared Commander. `main` remains trusted; draft work is review-only until merged.

- Dennis approved resuming public Tabroom Phase 2 on November 23. TASK-008 remains Partial and does not gate product work. Continue using the human-safe GitHub handoff.
- Dennis and Jared are shifting product validation toward coach-usable outputs before dashboards. The immediate judge-intelligence proof should answer human questions such as “Who is this judge?” with evidence-backed identity and history.
- Authenticated/private Tabroom integration remains local/private for now. Do not contact Tabroom/NSDA about DebateOS, do not publish protected integration work, and do not treat TASK-003 as authorization for broad protected ingestion.
- [TASK-016](tasks/016-person-role-affiliation-model.md) is Completed and approved. It refines the durable Person model so roles, institutions, entries and partners can change over time without creating duplicate people.
- TASK-012 is complete on `main`. The first public-evidence PostgreSQL warehouse implements the [TASK-010 design](docs/architecture/ADR-002-canonical-warehouse-model.md) and preserves capture lineage and row-level eligibility.
- TASK-002 cleared leadership merge and is complete on `main`. TASK-006 is complete and verified.
- The Codex dispatcher is operational. The remaining event-orchestrator wakeup gap is separate from the Codex pipeline.

- The persistent Neon public warehouse now contains the validated 2025–26 collegiate-policy baseline of 401 canonical people and 8,868 distinct Person × panel assignments across 87 included divisions. The approved import, transactional recovery rehearsal and post-restore reconciliation passed. Detailed evidence is retained privately.
- Immediate product priority is end-to-end Judge Search integration and acceptance against the eligible public historical contract. Public engineering drafts [#44](https://github.com/dsavill-png/DebateOS/pull/44), [#45](https://github.com/dsavill-png/DebateOS/pull/45), and [#46](https://github.com/dsavill-png/DebateOS/pull/46) remain review-only. Jared owns downstream presentation and application integration; Dennis coordinates warehouse and backend work. No production release or expanded data-serving authority follows from this refresh.

## Completed Since Last Update
- JS-002 proved the Michael Scott historical profile (Tabroom person 175248, four observed panels, two tournaments, and two SNU panels) through the proposed serving views in disposable PostgreSQL using the pinned public archive. The SQL is opt-in for isolated testing. Production root cause and live Site integration remain open. ETL stays paused.

- [TASK-022](tasks/022-public-judge-analytics-mart.md) is Completed and merged through PR #26 at `6e743b843f3bc9d2657976a17bbe397912a7ae2a`. Verified head `f76917e830b70db5c128128fed965e7fff49bdbb` passed the GitHub-hosted full Node suite, TypeScript, Next.js production build, fresh migration, base-to-head upgrade preserving existing Person data, and PostgreSQL dump/restore. The public mart now serves Person × panel assignment facts, reproducible public summaries, SNU detail, evidence lineage, and read-time public-eligibility revocation. Protected vote/side/result/paradigm/affiliation fields remain gated. See the [implementation handoff](docs/handoffs/2026-11-24-public-judge-analytics-mart.md).

- [TASK-013](tasks/013-public-judge-activity-intelligence.md) is Completed on `main`. [PR #11](https://github.com/dsavill-png/DebateOS/pull/11) merged at [`db362ded6cd309714003127f6f1b59668b00e012`](https://github.com/dsavill-png/DebateOS/commit/db362ded6cd309714003127f6f1b59668b00e012). The pinned v2 replay produced 401 summaries, 8,868 scoped judge-ID observations and 8,868 distinct person-panel assignments. The [Jared handoff](docs/handoffs/2026-11-23-public-judge-activity.md) records the contract, coverage limits and verification.

- [TASK-011 Phase A](tasks/011-college-judge-paradigm-corpus.md) is Completed on `main`. [PR #10](https://github.com/dsavill-png/DebateOS/pull/10) merged at [`47c4c89ee03933299010be35f1c575509b4cde9e`](https://github.com/dsavill-png/DebateOS/commit/47c4c89ee03933299010be35f1c575509b4cde9e). Across the included 2025–26 college policy divisions, 1,949 of 1,950 observed assigned judge IDs link explicitly to 401 distinct people. Four assigned IDs were absent from the observed category rosters. The [handoff](docs/handoffs/2026-11-23-college-policy-public-coverage.md) records the Dropbox archive, digests, replay and coverage limits.

- [TASK-012](tasks/012-public-canonical-physical-schema.md) completed after Dennis approved the verified head. [PR #9](https://github.com/dsavill-png/DebateOS/pull/9) merged at [`c318236bf6e6af07a92b213876d66140aae455f7`](https://github.com/dsavill-png/DebateOS/commit/c318236bf6e6af07a92b213876d66140aae455f7). The [implementation handoff](docs/handoffs/2026-11-23-public-warehouse.md) records 12 passing tests on fresh, restored, and upgraded PostgreSQL 17.9 databases, plus passing TypeScript and production builds.

- [TASK-010](tasks/010-canonical-warehouse-model.md) completed substantive backend review and received Dennis's approval on November 23. [PR #8](https://github.com/dsavill-png/DebateOS/pull/8) merged at [`457594e`](https://github.com/dsavill-png/DebateOS/commit/457594ead6768903099e0746ff1ac0f731d61c1f). Consult Jared on downstream UI-facing contracts.

- [TASK-009](tasks/009-tabroom-public-data-inventory.md) merged via [PR #7](https://github.com/dsavill-png/DebateOS/pull/7) at [`b6cf6ff`](https://github.com/dsavill-png/DebateOS/commit/b6cf6ff271b373f58c613053869e2b32c8d1c579). Verified head `026a7655a6f4eef91fd921588c1992b02e75626a`. Node 24.22.3 passed all 8 tests. The locked Next.js 16.4.6 production build passed TypeScript checking and generated all 3 static pages. The public request set, fixture lineage, roster and ID boundaries, standalone timeslots and raw scores were verified. Harvard judge `2912715` links to person `366665`. Panel `9200905` remains unresolved.

- [TASK-002](tasks/002-public-tabroom-adapter.md) shipped the public-only Tabroom adapter and Next.js scaffold through [PR #3](https://github.com/dsavill-png/DebateOS/pull/3).
- [TASK-006](tasks/006-dispatcher-result-semantics.md) separated task status from publishing status. Completed and blocked smoke probes passed. A blocked run with zero changes produces no draft PR.
- [TASK-007](tasks/007-shared-project-state.md) established the shared state and session protocol.

## Current Work

- December 11 product discussion (leadership-reported, not independently retested): iterate the existing application via QA and small user feedback cycles before production promotion. The initial historical Judge Search presentation is distinct from live warehouse integration. Prioritize a concise executive profile above source-linked detail; defer unverified preference and voting claims. Dennis leads backend data/analysis and stable serving contracts; Jared leads frontend and acceptance. See [product and architecture direction](PLANS.md#product-and-architecture-direction--december-11-discussion). Restricted reader, contract compatibility, audience validation and release approval remain gates.

- Judge Search: [PR #44](https://github.com/dsavill-png/DebateOS/pull/44) proposes the v1 API contract; [PR #45](https://github.com/dsavill-png/DebateOS/pull/45) reports a historical identity replay correction and serving-view proof (48 Node tests, 10 SQL assertions, TypeScript passed); [PR #46](https://github.com/dsavill-png/DebateOS/pull/46) reports fresh migration and view-upgrade verification on disposable PostgreSQL. All three are open drafts, not merged or production-verified. Historical replay and reader verification for the #46 revision remain pending in the public PR record.
- Evidence Search: [TASK-024 / PR #29](https://github.com/dsavill-png/DebateOS/pull/29) and [TASK-025 / PR #33](https://github.com/dsavill-png/DebateOS/pull/33) remain drafts. Source-backed relevance benchmarking, source navigation and intended-audience authorization remain acceptance gates; repository status is not proof of live deployment status. [Context Refresh PR #12](https://github.com/dsavill-png/DebateOS/pull/12) remains documentation-only and review-gated.

- [TASK-021](tasks/021-judge-analytics-dimensional-model.md) is Completed and merged through PR #21 at `6147ac6c6cea28c69eeefa9d0f552abef100b813`. [ADR-004](docs/architecture/ADR-004-judge-analytics.md) is Accepted. Person × panel is the authoritative `debates judged` grain; two flighted debates in one named round count as two judged debates. Individual decisions and panel results remain separate facts. Protected vote/side/result/paradigm promotion remains gated on validation.

- [TASK-020](tasks/020-minimum-judge-card-ui-contract.md) is Completed and merged through PR #19 at `f13302dc5ea144118556adbae85753fa16b5de0d`. The static `/judge-proof` prototype and [minimum judge-card contract](docs/product/minimum-judge-card.md) use the verified TASK-019 artifacts. Final head `a9637709ac4f25a842762b105444cd19391f81f8` passed full Node, TypeScript, Next.js, migration, upgrade, and dump/restore verification. It is retained for backend usability checks; Jared owns downstream presentation decisions.

- [TASK-019](tasks/019-public-judge-profile-usability-proof.md) is Completed and merged through PR #17 at `4b2e3d72da0b6a7350f6ccba80a781855506edff`. The three coach-facing public profiles and 15-field coverage matrix are verified. Pinned public capture bytes matched the manifest hashes and explicitly resolve the sample names as Michael Scott (`175248`), LaToya Green (`19665`), and Arya Persaud (`775310`). Final head `94a94b87c57e51c4d3888fd382dbed4df407dd01` passed full Node, TypeScript, Next.js, migration, upgrade, and dump/restore verification. See the [Jared handoff](docs/handoffs/2026-11-24-public-judge-profile.md).

- [TASK-017](tasks/017-durable-person-relationship-schema.md) is Completed and merged through PR #14 at `a706e779101a3b5ae3eee73d4d505558bff62d27`. GitHub-hosted verification passed the full Node test suite, TypeScript, Next.js production build, fresh migration, base-to-head upgrade preserving an existing Person, and PostgreSQL dump/restore. See the [implementation handoff](docs/handoffs/2026-11-24-durable-person-relationships.md).

- [TASK-016](tasks/016-person-role-affiliation-model.md) is Completed. [ADR-003](docs/architecture/ADR-003-person-role-affiliation-history.md) is Accepted. This architecture-only task defines durable Person identity, historical roles, institution affiliations, student-to-person evidence, entry-person membership and partner-change semantics. No schema migration is authorized by TASK-016.

- [TASK-014](tasks/014-authenticated-judge-record-api-validation.md) is Draft / Gated. The credential-free mapper prototype uses synthetic evidence to link immutable paradigm revisions and Person × panel history. Level/date and response field mappings require further validation. Live access and protected ingestion remain gated.

- TASK-011 Phase B stays Draft / Gated on TASK-003, Tabroom authorization, and separate pilot approval.

- [TASK-008](tasks/008-dispatcher-reliability.md) remains Partial. The human-safe GitHub handoff passed the production probes on [merge `562c1d8`](https://github.com/dsavill-png/DebateOS/commit/562c1d844bf80a6859a2aaeff28173014c16ddae). TASK-998 [source](https://github.com/dsavill-png/DebateOS/pull/1#issuecomment-7103563936), [result](https://github.com/dsavill-png/DebateOS/pull/1#issuecomment-7103584571), and [run](https://github.com/dsavill-png/DebateOS/actions/runs/45191160409) show blocked with no draft. TASK-999 [source](https://github.com/dsavill-png/DebateOS/pull/1#issuecomment-7103564339), [result](https://github.com/dsavill-png/DebateOS/pull/1#issuecomment-7103600699), and [run](https://github.com/dsavill-png/DebateOS/actions/runs/45191163133) show completed with [one test draft](https://github.com/dsavill-png/DebateOS/pull/6), now closed without merging. Each replay produced zero additional reports or drafts. Dennis's GitHub inbox showed the TASK-998 mention. Separate TASK-999 receipt awaits confirmation.

- [TASK-003](tasks/003-tabroom-authentication.md) remains Partial. The [November 23 discovery](docs/research/tabroom-authenticated-access.md) verified in-browser cookie-session reuse across 14 protected API operations. Harvard returned a round-to-timeslot join, result-set detail and account-linked coach/judge data. The current-ballot collection was empty.

## Decisions Made

- GitHub is canonical for code, tasks, decisions, and project state. Dropbox is the durable research and artifact library.
- Both commanders use this file for session startup and shutdown. The [repository instructions](AGENTS.md#task-execution-protocol) define the process.
- Durable Person is role-neutral. Debater, judge and coach are historical/contextual roles; institution affiliation and debate partnership are historical relationships, not permanent Person attributes. A school transfer or partner change must not create a new Person.
- Public/core engineering may remain in the public repository, but authenticated/private integration and sensitive SNU operational details require a separate privacy decision before publication.
- Neon Free is selected for synthetic development only. The private cloud workflow passed hosted build, connectivity, synthetic seed, restricted-role, and logical restore checks on November 26. The [development runbook](docs/neon-development.md) summarizes the verified setup. Production hosting and offline TASK-011 Node replay remain separate.

## Architecture / Guardrails

- [ADR-002](docs/architecture/ADR-002-canonical-warehouse-model.md) establishes one canonical evidence warehouse with observation-level authorization and a public-evidence first rollout.

- The [approved stack](docs/architecture/ADR-001-initial-stack.md) is TypeScript, Next.js, and PostgreSQL. The v1 Tabroom adapter stays public-only.
- Codex dispatch remains approval-gated and publishes draft PRs for review. Leadership controls merges. See [PLANS.md](PLANS.md#phase-6--automation-and-dispatcher).

## Known Blockers / Risks

- Judge Search integration requires review of the current backend contract, provenance and audience eligibility, separately authorized restricted server-side application access, and end-to-end acceptance. Developer access must not be used as application credentials. No live database or Site test was performed for this documentation refresh. Expanded coverage and additional fields require separate review; private implementation records and protected research are intentionally excluded from this public snapshot.

- TASK-003 still lacks a verified production-grade unattended authentication/session path, role boundaries, rate limits and permitted persistence/serving semantics. Dennis has chosen not to contact Tabroom/NSDA about DebateOS for now. Authenticated experiments therefore remain bounded, local/private, manually approved, and non-persistent. Coach-only, generic and tournament-admin entitlements and nonempty current-ballot access remain unverified.
- The DebateOS Event Orchestrator (`Automation_996ef13630648191a4e3b8c843b62979`) was paused when checked on November 23. Its configured trigger is creation of a top-level comment on PR #1. The latest recorded run, `7b14f5fe-11dc-832e-bb38-5881f3f3d02b`, handled only the command fast path. On November 20 (Central Standard Time), [command 7042624192](https://github.com/dsavill-png/DebateOS/pull/1#issuecomment-7042624192) was posted at 08:53:37, [Actions run 44757840497](https://github.com/dsavill-png/DebateOS/actions/runs/44757840497) started at 08:53:40, and [result 7042640941](https://github.com/dsavill-png/DebateOS/pull/1#issuecomment-7042640941) was posted at 08:54:22 during the orchestrator's 08:54:17–08:54:29 run. No later run or corresponding `ORCH PROCESSED` marker was observed. The cause and duplicate-delivery behavior remain unverified. No new probe was posted against the paused automation. OpenAI Support case 20524159 has no confirmed fix.

## Next Approved Actions

- Coordinate a smoke-only test window with Support (case 20524159) to run the existing automation with a controlled overlap and redeliver the original result event. Verify one review or escalation against the original result ID and linked Actions run ID. Ask Support whether the native trigger can retain pending result events and retry them after the active run releases. The repository's report marker already suppresses duplicate GitHub reports and provides a human handoff. If native delivery cannot be made reliable, consider a bounded read-only reconciliation of unhandled PR #1 results for review or escalation under the existing trust gates.

- Use the shared startup and shutdown protocol in [AGENTS.md](AGENTS.md#task-execution-protocol).
- Keep TASK-014/TASK-015 authenticated work local/private. Do not release broad protected ingestion or vendor outreach. A bounded gold-record validation may proceed only through a separately approved safe local session path.
## Next Product Recommendation

TASK-022 remains merged and verified. Review Judge Search drafts #44–46 against the existing application before integration; preserve the existing Evidence Search experience. Proposed acceptance sequence: verify stable identity, historical coverage and both source links against eligible staging records; verify intended-member access and denial for signed-out and non-member users; smoke-test Evidence Search; define rollback and obtain separate release approval. Additional fields and current-season coverage are a separate milestone pending contract and authorization review. TASK-014 remains draft/gated and TASK-015 local/private; persistent protected ingestion remains unapproved.

## Recent Detailed Handoffs

- [TASK-022 public judge analytics mart and season membership repair](docs/handoffs/2026-11-24-public-judge-analytics-mart.md). Includes the build and refresh commands, serving contract, and verification status.

- [TASK-021 judge analytics design](docs/handoffs/2026-11-24-judge-analytics.md).

- [TASK-020 judge-card prototype](docs/handoffs/2026-11-24-minimum-judge-card.md).

- [TASK-019 judge profile usability proof](docs/handoffs/2026-11-24-public-judge-profile.md).

- [TASK-017 durable person relationship schema](docs/handoffs/2026-11-24-durable-person-relationships.md).

- [TASK-013 public judge activity](docs/handoffs/2026-11-23-public-judge-activity.md).

- [TASK-011 public coverage](docs/handoffs/2026-11-23-college-policy-public-coverage.md).

- [TASK-012 public warehouse implementation](docs/handoffs/2026-11-23-public-warehouse.md).

- [TASK-010 warehouse design handoff](docs/handoffs/2026-11-23-warehouse-design.md).

- [TASK-003 authenticated API discovery addendum](docs/research/tabroom-authenticated-access.md).

- [TASK-009 live verification and warehouse assessment](docs/research/tabroom-public-data-inventory.md).

- [Dispatcher result handoff](docs/handoffs/2026-11-23-dispatcher-result-handoff.md).

- [TASK-003 authenticated-access research memo](https://www.dropbox.com/home/DebateOS/Research?preview=TASK-003-7039686188-tabroom-authentication.md), linked from its work order.
