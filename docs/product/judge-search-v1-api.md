# Judge Search v1 API contract

Status: proposed for frontend and warehouse review. Scope: observed collegiate policy judging in 2025–26. Jared owns the Site API and user experience. The warehouse team owns the approved serving data and provenance.

## Routes

- `GET /v1/judges?query=Michael%20Scott&season=2025-26` returns verified name matches, one per stable Tabroom person ID, with verified observed tournament or division context. IDs are decimal strings. Normalize query and names with Unicode NFKC, case folding, trim and internal whitespace collapse. Match normalized full names first, then names beginning with the normalized query at a word boundary. Sort by match tier, normalized name, then person ID in string order. Return every same-name match in the eligible season, including across any future result pages. Never join or deduplicate by name.
- `GET /v1/judges/{tabroomPersonId}?season=2025-26` returns a single verified profile from the same active eligible season build. Select by provider person ID. Count distinct observed panels per person and distinct observed tournaments. Count a panel with two SNU entries once and keep separate flights as separate panels. Sort divisions by name and SNU panels by date descending, unknown dates last, then by stable panel locator. The SNU list contains all available v1 drill-down rows.

Require a nonblank query, an explicit supported season and a valid decimal person ID where applicable. Bind query inputs as parameters. Check the existing team session and authorization on both endpoints before reading data. Use a server-only, revocable staging credential limited to approved views and send `Cache-Control: private, no-store`. Keep Evidence Search independent. Exclude paradigms, votes, win rates and recommendations.

## Synthetic JSON examples

Search response, with two synthetic same-name results:

```json
{
  "status": "ok",
  "season": "2025-26",
  "coverage": {"status": "partial", "issues": ["PUBLIC_OBSERVATIONS_ONLY"]},
  "matches": [
    {"tabroomPersonId": "900001", "displayName": "Alex Example", "context": {"tournament": "Example Invitational", "division": "JV"}},
    {"tabroomPersonId": "900002", "displayName": "Alex Example", "context": {"tournament": "Sample Classic", "division": "Open"}}
  ]
}
```

Profile response, with a synthetic missing date and a synthetic source locator:

```json
{
  "status": "ok",
  "tabroomPersonId": "900001",
  "displayName": "Alex Example",
  "season": "2025-26",
  "evidenceCutoff": "2026-01-07T00:00:00Z",
  "observedPanelCount": 2,
  "observedTournamentCount": 1,
  "dateRange": {"first": "2026-01-03", "last": "2026-01-03", "unknownPanelDateCount": 1},
  "divisions": ["JV"],
  "observedSnuPanelCount": 1,
  "snuPanels": [
    {"tournament": "Example Invitational", "division": "JV", "round": "Round 2", "date": null,
     "source": {"url": "https://example.com/round/2", "locator": "JV Round 2, flight B, panel 42"},
     "missing": ["date"]}
  ],
  "coverage": {"status": "partial", "issues": ["PUBLIC_OBSERVATIONS_ONLY", "PANEL_DATE_UNKNOWN"]}
}
```

Counts describe the eligible observed snapshot through its UTC evidence cutoff. Zero means zero observed within that snapshot. When a metric cannot be established, use null and a coverage issue. The date range uses known competition dates only. Set both bounds to null when none are known. Use null and name the missing field for unknown tournament, division, round, date or source. Use a verified, openable URL with a locator sufficient to find the exact panel. Set source to null when that condition fails. If the detail subset is unavailable for a known profile, use `snuPanels: null` and mark coverage partial. An empty array means an available detail set with zero rows. An observed count may exceed returned detail only with an explicit coverage issue.

| HTTP | Response status | Meaning |
| --- | --- | --- |
| 200 | `ok` | Search or profile data. Coverage may be partial. |
| 200 | `no_match` | Search returned `matches: []` after successfully querying the verified directory. Include coverage. |
| 200 | `incomplete` | Eligible snapshot exists but the identity directory cannot answer reliably, or a known profile lacks a verified name. Return confirmed matches if any and report the gap. |
| 404 | `no_match` | Person ID is absent from the eligible, readable season directory with sufficient identity coverage. |
| 400 | `invalid_request` | Invalid or unsupported input. |
| 401 / 403 | `unauthenticated` / `forbidden` | Missing or invalid session / signed-in viewer lacks team access. |
| 503 | `unavailable` | Eligible build or serving dependency unavailable. Includes timeout, connection failure or reader authorization misconfiguration. |

Synthetic error response: `{"status":"unavailable","error":{"code":"JUDGE_DATA_UNAVAILABLE","message":"Judge Search data is temporarily unavailable."}}`. Use stable error codes and keep backend diagnostics server-side.

## Staging acceptance

1. With team sign-in, search for Michael Scott in 2025–26, resolve person ID `175248` using approved evidence, and open the profile. Compare counts with the pinned historical evidence and verify the two expected SNU panels against an openable source. Open at least one panel link as the intended viewer and locate the exact panel.
2. Verify two same-name people return as separate results, with distinct verified context and profiles. Verify case and whitespace variants produce the same results in the same order.
3. Verify a known zero-SNU profile, null dates and sources, incomplete identity coverage, a genuine no-match, and an unavailable dependency each produce distinct UI states. Verify profile counts and detail agree for the same build.
4. Verify both endpoints reject signed-out and unauthorized users. Verify staging access can be revoked, the browser receives no warehouse credential, and Evidence Search continues to work.

The checked-in [historical profile replay](../coverage/college-policy-2025-26-r1-judge-profiles.json) is the reference for the first case. Staging acceptance requires a separate live read through the Site API.
