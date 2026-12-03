-- 02_fact_fuel_mix_monthly.sql
-- Long fuel-mix table: one row per area, month and base fuel (11 base fuels, no aggregate rows), with a fuel group.
-- A fuel with no generation in a month has no row (nothing is filled in), which sums the same as a zero.
-- Any fuel not listed in the CASE would show up as 'Unmapped'; the validation checks there are none.
-- Expected result: 2,522 rows (EU 1,441, Poland 1,081). Replace the project ID with your own before running.
CREATE OR REPLACE TABLE `lucky-wonder-509711-c4.strategic_dashboard_ember.fact_fuel_mix_monthly` AS
SELECT
area,
CAST(date AS DATE) AS month_start,
electricity_source AS fuel,
CASE
WHEN electricity_source IN ('Hard coal', 'Lignite') THEN 'Coal'
WHEN electricity_source = 'Gas' THEN 'Gas'
WHEN electricity_source = 'Other fossil' THEN 'Other fossil'
WHEN electricity_source = 'Nuclear' THEN 'Nuclear'
WHEN electricity_source IN ('Bioenergy', 'Hydro', 'Offshore wind', 'Onshore wind', 'Other renewables', 'Solar') THEN 'Renewables'
ELSE 'Unmapped'
END AS fuel_group,
generation_twh
FROM `lucky-wonder-509711-c4.strategic_dashboard_ember.ember_monthly_raw`
WHERE area IN ('Poland', 'EU')
AND CAST(date AS DATE) BETWEEN DATE '2016-01-01' AND DATE '2026-11-01'
AND electricity_source IN ('Bioenergy', 'Gas', 'Hard coal', 'Lignite', 'Hydro', 'Nuclear', 'Offshore wind', 'Onshore wind', 'Other fossil', 'Other renewables', 'Solar');
