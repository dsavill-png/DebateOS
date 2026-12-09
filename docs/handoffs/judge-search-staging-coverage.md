# Judge Search staging coverage

This follow-up to draft PR #45 adds build coverage to the directory projection. It requires the same two view grants.

Query `debateos_serving.judge_directory_v1` with `row_kind = 'profile'` for search and profile lookup. Query `row_kind = 'coverage'` by scope in the same database snapshot. Use the coverage row's build ID for the profile and detail queries.

- No coverage row for the requested scope, or a failed query, maps to `unavailable`.
- A coverage row reports distinct observed Tabroom identities from the eligible build and distinct searchable identities from the directory. Zero observed identities or any shortfall in verified identities calls for `incomplete` when the directory cannot answer reliably.
- Even equal counts describe only the imported build. Confirm that the build covers the intended archive scope before reporting a definitive `no_match` within that scope. A two-tournament replay cannot answer absence across the season. Keep the public-observation coverage qualifier in the response.

The coverage row has a null judge ID and display name. It exists even when the profile query returns no rows. Read-time eligibility applies to both row types. The SNU projection is unchanged.

On confirmed isolated staging, prove the bounded 2025–26 replay through the cutoff of 2026-11-23 18:06:06 UTC. Measure identity counts before any integration handoff. Expected acceptance fixture is Michael Scott, Tabroom person 175248, four observed panels, two tournaments, and SNU panels 8614591 and 8613913. Verify both views with an independently authenticated staging reader, confirm effective privileges and production authentication denial, and store the staging URL as a server-side secret. Revoke access by disabling the staging role's login and terminating its staging sessions. Replace the credential via the server secret store when rotating it. Verify the previous credential fails.

JS-004 should exercise the same-origin handlers through Neon HTTPS from the actual Site runtime, including authorized, signed-out and forbidden requests, absence and coverage states, and source-link access from a student session.
