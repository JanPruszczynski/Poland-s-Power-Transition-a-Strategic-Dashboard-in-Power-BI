-- 03_dim_targets.sql
-- One-row targets table: Poland's 2030 renewables target for electricity generation.
-- Source: KPEiK (National Energy and Climate Plan), adopted by the Polish government in June 2026.
-- The plan gives a range of 51.6% to 53.2% depending on scenario; the dashboard uses the lower end.
-- Expected result: 1 row. Replace the project ID with your own before running.
CREATE OR REPLACE TABLE `lucky-wonder-509711-c4.strategic_dashboard_ember.dim_targets` AS
SELECT
'Poland' AS area,
'Renewables share of electricity generation' AS metric,
2030 AS target_year,
51.6 AS target_pct,
51.6 AS scenario_low_pct,
53.2 AS scenario_high_pct,
'KPEiK (National Energy and Climate Plan), adopted by the Polish government June 2026; lower end of the scenario range' AS source;
