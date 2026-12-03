-- 01_fact_power_monthly.sql
-- Wide monthly table: one row per area (Poland, EU) and month, Jan 2016 to Nov 2026.
-- Pivots the long Ember rows (one row per area, month and electricity source) into one column per measure.
-- A source with no row in a month counts as 0 TWh (ELSE 0).
-- Expected result: 262 rows (131 months x 2 areas). Replace the project ID with your own before running.
CREATE OR REPLACE TABLE `lucky-wonder-509711-c4.strategic_dashboard_ember.fact_power_monthly` AS
SELECT
area,
CAST(date AS DATE) AS month_start,
SUM(CASE WHEN electricity_source = 'Total generation' THEN generation_twh ELSE 0 END) AS total_generation_twh,
SUM(CASE WHEN electricity_source = 'Renewables' THEN generation_twh ELSE 0 END) AS renewables_twh,
SUM(CASE WHEN electricity_source = 'Wind' THEN generation_twh ELSE 0 END) AS wind_twh,
SUM(CASE WHEN electricity_source = 'Solar' THEN generation_twh ELSE 0 END) AS solar_twh,
SUM(CASE WHEN electricity_source = 'Fossil' THEN generation_twh ELSE 0 END) AS fossil_twh,
SUM(CASE WHEN electricity_source = 'Coal' THEN generation_twh ELSE 0 END) AS coal_twh,
SUM(CASE WHEN electricity_source = 'Gas' THEN generation_twh ELSE 0 END) AS gas_twh,
SUM(CASE WHEN electricity_source = 'Nuclear' THEN generation_twh ELSE 0 END) AS nuclear_twh,
SUM(CASE WHEN electricity_source = 'Net imports' THEN generation_twh ELSE 0 END) AS net_imports_twh,
SUM(CASE WHEN electricity_source = 'Demand' THEN generation_twh ELSE 0 END) AS demand_twh,
SUM(CASE WHEN electricity_source = 'Total generation' THEN emissions_mtco2e ELSE 0 END) AS total_emissions_mtco2e
FROM `lucky-wonder-509711-c4.strategic_dashboard_ember.ember_monthly_raw`
WHERE area IN ('Poland', 'EU')
AND CAST(date AS DATE) BETWEEN DATE '2016-01-01' AND DATE '2026-11-01'
GROUP BY area, month_start;
