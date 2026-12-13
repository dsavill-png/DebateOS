-- Run only against the disposable database after the pinned public archive replay.
BEGIN;
CREATE FUNCTION pg_temp.check_result(ok boolean, description text) RETURNS void
LANGUAGE plpgsql AS $$ BEGIN
  IF ok IS DISTINCT FROM true THEN RAISE EXCEPTION '%', description; END IF;
END $$;

SELECT pg_temp.check_result((SELECT count(*) = 1 AND bool_and(judge_id = '175248')
  FROM debateos_serving.judge_directory_v1
  WHERE scope_id = 'tabroom-college-policy-2025-26' AND lower(display_name) = 'michael scott'), 'exact name lookup');
SELECT pg_temp.check_result((SELECT observed_panels = 4 AND tournaments = 2 AND snu_panels = 2
  AND assignments_missing_date = 0 AND evidence_cutoff = '2026-11-23 18:06:06+00'
  FROM debateos_serving.judge_directory_v1 WHERE judge_id = '175248'), 'historical profile counts');
SELECT pg_temp.check_result((SELECT array_agg(panel_id ORDER BY panel_id) = ARRAY['8613913','8614591']
  AND array_agg(round_id ORDER BY panel_id) = ARRAY['1434290','1434283']
  AND bool_and(competition_date = '2026-01-03' AND round_label IS NOT NULL
    AND source_url = 'https://www.tabroom.com/index/tourn/postings/round.mhtml?tourn_id=38004&round_id=' || round_id
    AND source_locator = 'panel ' || panel_id)
  FROM debateos_serving.judge_panels_v1 WHERE judge_id = '175248'), 'historical SNU panels and source links');
SELECT pg_temp.check_result(NOT EXISTS (SELECT FROM debateos_serving.judge_directory_v1
  WHERE lower(display_name) = 'js-002 nonexistent judge'), 'no name match');

SELECT pg_temp.check_result((SELECT count(DISTINCT evidence.snapshot_id) >= 1
  FROM public.judge_name_sources_public AS source
  JOIN public.persons AS person ON person.id = source.person_id
  JOIN public.warehouse_public_evidence AS evidence ON evidence.id = source.evidence_id
  WHERE person.provider = 'tabroom' AND person.person_source_id = '175248'
    AND evidence.output_role = 'judge-roster-name'), 'verified name retains its selected eligible roster capture');
SELECT pg_temp.check_result((SELECT count(DISTINCT evidence.snapshot_id) = 2
  FROM debateos_serving.judge_directory_v1 AS directory
  JOIN public.judge_analytics_inputs AS input ON input.build_id = directory.build_id
  JOIN public.warehouse_public_evidence AS evidence ON evidence.id = input.evidence_id
  WHERE directory.judge_id = '175248' AND evidence.output_role = 'judge-roster-name'
    AND (evidence.snapshot_id, evidence.source_pointer) IN (
      ('84cf2bc5c669df98315e6156c7f8b166ad4b514bdd9702500670e92833361ccc','/categories/0/judges/65'),
      ('15b7f956a1fb96ab0f00c40021aee1abbabdfe65d116e3f30b907989a1d21b08','/categories/0/judges/15')
    )), 'both historical roster chains are eligible build inputs');
SELECT pg_temp.check_result((SELECT count(DISTINCT panel.panel_source_id) = 2
  FROM public.judge_assignment_sources_public AS source
  JOIN public.persons AS person ON person.id = source.person_id
  JOIN public.panels AS panel ON panel.id = source.panel_id
  JOIN public.warehouse_public_evidence AS evidence ON evidence.id = source.evidence_id
  WHERE person.provider = 'tabroom' AND person.person_source_id = '175248'
    AND panel.panel_source_id IN ('8613913','8614591')
    AND evidence.output_role = 'panel-judge'), 'both SNU assignments retain eligible source pointers');

-- Exercise projection behavior with a transaction-local duplicate name and missing date.
WITH another AS (
  SELECT build_id, person_id FROM public.judge_names_public
  WHERE display_name <> 'Michael Scott' ORDER BY person_id LIMIT 1
)
UPDATE public.judge_names_public AS names SET display_name = 'Michael Scott'
FROM another WHERE (names.build_id, names.person_id) = (another.build_id, another.person_id);
UPDATE public.judge_assignments_public AS assignment SET competition_date = NULL
FROM public.persons AS person, public.panels AS panel
WHERE assignment.person_id = person.id AND assignment.panel_id = panel.id
  AND person.provider = 'tabroom' AND person.person_source_id = '175248' AND panel.panel_source_id = '8614591';
REFRESH MATERIALIZED VIEW public.judge_summary_public_cache;
SELECT pg_temp.check_result((SELECT count(*) = 2 AND count(DISTINCT judge_id) = 2
  FROM debateos_serving.judge_directory_v1 WHERE lower(display_name) = 'michael scott'), 'same-name identities remain separate');
SELECT pg_temp.check_result((SELECT assignments_missing_date = 1 AND has_coverage_gaps
  FROM debateos_serving.judge_directory_v1 WHERE judge_id = '175248') AND
  (SELECT competition_date IS NULL FROM debateos_serving.judge_panels_v1
   WHERE judge_id = '175248' AND panel_id = '8614591'), 'missing date stays null and is counted');

UPDATE public.warehouse_captures SET audience = 'internal'
WHERE id = '15b7f956a1fb96ab0f00c40021aee1abbabdfe65d116e3f30b907989a1d21b08';
SELECT pg_temp.check_result(NOT EXISTS (SELECT FROM debateos_serving.judge_directory_v1 WHERE judge_id = '175248')
  AND NOT EXISTS (SELECT FROM debateos_serving.judge_panels_v1 WHERE judge_id = '175248'), 'public eligibility revocation hides both projections');
ROLLBACK;
