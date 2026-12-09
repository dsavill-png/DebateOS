-- Opt-in Judge Search projections for an isolated database. No reader grants.
BEGIN;
CREATE SCHEMA IF NOT EXISTS debateos_serving;
REVOKE ALL ON SCHEMA debateos_serving FROM PUBLIC;

CREATE OR REPLACE VIEW debateos_serving.judge_directory_v1 WITH (security_barrier = true) AS
WITH profiles AS (
  SELECT summary.scope_id, summary.build_id, person.person_source_id AS judge_id,
         btrim(summary.display_name) AS display_name,
         summary.observed_debates_judged AS observed_panels,
         summary.observed_snu_debate_count AS snu_panels,
         summary.observed_tournament_count AS tournaments,
         summary.evidence_cutoff, summary.first_observed_judging_date,
         summary.latest_observed_judging_date, summary.assignments_missing_date,
         summary.assignments_with_incomplete_school_coverage,
         summary.observed_events_with_unknown_assignment_coverage,
         (summary.assignments_missing_date > 0
          OR summary.assignments_with_incomplete_school_coverage > 0
          OR summary.observed_events_with_unknown_assignment_coverage > 0) AS has_coverage_gaps,
         context.divisions, latest.tournament_name AS context_tournament,
         latest.event_name AS context_division
  FROM public.judge_summary_public AS summary
  JOIN public.persons AS person ON person.id = summary.person_id
  CROSS JOIN LATERAL (
    SELECT array_agg(DISTINCT assignment.event_name COLLATE "C"
                     ORDER BY assignment.event_name COLLATE "C") AS divisions
    FROM public.judge_assignments_public AS assignment
    WHERE (assignment.build_id, assignment.person_id) = (summary.build_id, summary.person_id)
  ) AS context
  CROSS JOIN LATERAL (
    SELECT assignment.tournament_name, assignment.event_name
    FROM public.judge_assignments_public AS assignment
    JOIN public.panels AS panel ON panel.id = assignment.panel_id
    WHERE (assignment.build_id, assignment.person_id) = (summary.build_id, summary.person_id)
    ORDER BY assignment.competition_date DESC NULLS LAST, panel.panel_source_id COLLATE "C"
    LIMIT 1
  ) AS latest
  WHERE person.provider = 'tabroom' AND person.person_source_id ~ '^[1-9][0-9]{0,17}$'
    AND nullif(btrim(summary.display_name), '') IS NOT NULL
)
SELECT profiles.*, 'profile'::text AS row_kind,
       NULL::bigint AS observed_identity_count, NULL::bigint AS verified_identity_count
FROM profiles
UNION ALL
SELECT build.scope_id, build.id, NULL, NULL, NULL, NULL, NULL,
       build.evidence_cutoff, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
       'coverage', observed.identity_count, verified.identity_count
FROM public.judge_analytics_servable AS build
CROSS JOIN LATERAL (
  SELECT count(DISTINCT assignment.person_id) AS identity_count
  FROM public.judge_assignments_public AS assignment
  JOIN public.persons AS person ON person.id = assignment.person_id
  WHERE assignment.build_id = build.id AND person.provider = 'tabroom'
) AS observed
CROSS JOIN LATERAL (
  SELECT count(DISTINCT profile.judge_id) AS identity_count
  FROM profiles AS profile
  WHERE (profile.scope_id, profile.build_id) = (build.scope_id, build.id)
) AS verified;

CREATE OR REPLACE VIEW debateos_serving.judge_panels_v1 WITH (security_barrier = true) AS
SELECT detail.scope_id, detail.build_id, detail.person_source_id AS judge_id,
       detail.panel_source_id AS panel_id, detail.round_source_id AS round_id,
       detail.tournament_source_id AS tournament_id, detail.competition_date,
       detail.tournament_name, detail.event_name, schools.names AS schools,
       detail.round_label, detail.incomplete_school_coverage,
       CASE WHEN detail.tournament_source_id ~ '^[1-9][0-9]{0,17}$'
              AND detail.round_source_id ~ '^[1-9][0-9]{0,17}$'
              AND detail.panel_source_id ~ '^[1-9][0-9]{0,17}$'
            THEN 'https://www.tabroom.com/index/tourn/postings/round.mhtml?tourn_id='
              || detail.tournament_source_id || '&round_id=' || detail.round_source_id END AS source_url,
       CASE WHEN detail.tournament_source_id ~ '^[1-9][0-9]{0,17}$'
              AND detail.round_source_id ~ '^[1-9][0-9]{0,17}$'
              AND detail.panel_source_id ~ '^[1-9][0-9]{0,17}$'
            THEN 'panel ' || detail.panel_source_id END AS source_locator
FROM public.judge_snu_detail_public AS detail
JOIN public.persons AS person ON person.id = detail.person_id AND person.provider = 'tabroom'
CROSS JOIN LATERAL (
  SELECT coalesce(jsonb_agg(name ORDER BY name), '[]'::jsonb) AS names
  FROM (SELECT DISTINCT nullif(btrim(entry->>'school_name'), '') AS name
        FROM jsonb_array_elements(detail.entries) AS item(entry)) AS observed
  WHERE name IS NOT NULL
) AS schools
WHERE detail.person_source_id ~ '^[1-9][0-9]{0,17}$'
  AND nullif(btrim(detail.display_name), '') IS NOT NULL;

REVOKE ALL ON debateos_serving.judge_directory_v1, debateos_serving.judge_panels_v1 FROM PUBLIC;
COMMIT;
