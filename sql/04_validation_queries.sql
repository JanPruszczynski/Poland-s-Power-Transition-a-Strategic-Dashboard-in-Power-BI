-- 04_validation_queries.sql
-- Checks on the snapshot tables, run after 01, 02 and 03. They don't depend on each other, so any order works.
-- Each query says what it checks and what result to expect (my run, data to Nov 2026).
-- Replace the project ID with your own before running.

-- V1: row counts and date range per table and area.
-- Expect fact_power_monthly 131 rows per area; fact_fuel_mix_monthly EU 1,441 and Poland 1,081; all 2016-01-01 to 2026-11-01.
SELECT
'fact_power_monthly' AS table_name,
area,
COUNT(*) AS row_count,
MIN(month_start) AS first_month,
MAX(month_start) AS last_month
FROM `lucky-wonder-509711-c4.strategic_dashboard_ember.fact_power_monthly`
GROUP BY area
UNION ALL
SELECT
'fact_fuel_mix_monthly' AS table_name,
area,
COUNT(*) AS row_count,
MIN(month_start) AS first_month,
MAX(month_start) AS last_month
FROM `lucky-wonder-509711-c4.strategic_dashboard_ember.fact_fuel_mix_monthly`
GROUP BY area
ORDER BY table_name, area;

-- V2a: duplicate keys in the wide table (one row per area and month). Expect no rows.
SELECT
area,
month_start,
COUNT(*) AS row_count
FROM `lucky-wonder-509711-c4.strategic_dashboard_ember.fact_power_monthly`
GROUP BY area, month_start
HAVING COUNT(*) > 1;

-- V2b: duplicate keys in the long table (one row per area, month and fuel). Expect no rows.
SELECT
area,
month_start,
fuel,
COUNT(*) AS row_count
FROM `lucky-wonder-509711-c4.strategic_dashboard_ember.fact_fuel_mix_monthly`
GROUP BY area, month_start, fuel
HAVING COUNT(*) > 1;

-- V3: missing values and ranges in the wide table. Expect 0 NULLs.
-- Poland total generation 10.189 to 16.089 TWh, net imports -0.89 to 1.441; EU total generation 189.527 to 274.213.
SELECT
area,
COUNTIF(total_generation_twh IS NULL) AS null_generation,
COUNTIF(total_emissions_mtco2e IS NULL) AS null_emissions,
MIN(total_generation_twh) AS min_generation,
MAX(total_generation_twh) AS max_generation,
MIN(net_imports_twh) AS min_net_imports,
MAX(net_imports_twh) AS max_net_imports
FROM `lucky-wonder-509711-c4.strategic_dashboard_ember.fact_power_monthly`
GROUP BY area
ORDER BY area;

-- V4: the two tables agree month by month. The long table adds up base fuels; the wide table uses Ember's total rows.
-- Expect 131 matched months per area; largest gap 0.002 TWh (Poland) and 0.004 TWh (EU) on total generation, 0.002 on renewables.
WITH long_by_month AS (
SELECT
area,
month_start,
SUM(generation_twh) AS fuels_total_twh,
SUM(CASE WHEN fuel_group = 'Renewables' THEN generation_twh ELSE 0 END) AS fuels_renewables_twh
FROM `lucky-wonder-509711-c4.strategic_dashboard_ember.fact_fuel_mix_monthly`
GROUP BY area, month_start
)
SELECT
w.area,
COUNT(*) AS matched_months,
ROUND(MAX(ABS(w.total_generation_twh - l.fuels_total_twh)), 3) AS max_gap_total_twh,
ROUND(MAX(ABS(w.renewables_twh - l.fuels_renewables_twh)), 3) AS max_gap_renewables_twh
FROM `lucky-wonder-509711-c4.strategic_dashboard_ember.fact_power_monthly` AS w
JOIN long_by_month AS l
ON w.area = l.area
AND w.month_start = l.month_start
GROUP BY w.area
ORDER BY w.area;

-- V5: the intensity formula used in DAX (1000 x emissions Mt / generation TWh) against Ember's own intensity column.
-- Expect 131 matched months per area and a largest gap of 0.001 g/kWh or less (Ember rounds its intensity column).
SELECT
w.area,
COUNT(*) AS matched_months,
ROUND(MAX(ABS(1000 * w.total_emissions_mtco2e / w.total_generation_twh - r.emissions_intensity_gco2e_per_kwh)), 3) AS max_gap_g_per_kwh
FROM `lucky-wonder-509711-c4.strategic_dashboard_ember.fact_power_monthly` AS w
JOIN `lucky-wonder-509711-c4.strategic_dashboard_ember.ember_monthly_raw` AS r
ON w.area = r.area
AND w.month_start = CAST(r.date AS DATE)
AND r.electricity_source = 'Total generation'
GROUP BY w.area
ORDER BY w.area;

-- V6: Poland, full year 2024, for comparison with an outside summary of Polish data.
-- Expect 157.3 TWh, renewables 29.0%, coal 56.6% (the outside source gives 29.4% and 56.2%; see README limitations).
SELECT
ROUND(SUM(total_generation_twh), 1) AS generation_twh,
ROUND(100 * SUM(renewables_twh) / SUM(total_generation_twh), 1) AS renewables_share_pct,
ROUND(100 * SUM(coal_twh) / SUM(total_generation_twh), 1) AS coal_share_pct
FROM `lucky-wonder-509711-c4.strategic_dashboard_ember.fact_power_monthly`
WHERE area = 'Poland'
AND EXTRACT(YEAR FROM month_start) = 2024;

-- R1: totals per area in the wide table, to compare with the Power BI model after refresh.
-- Expect EU: 131 rows, generation 28,989.074, renewables 11,323.597, coal 4,353.888, emissions 8,220.784, net imports 9.908.
-- Expect Poland: 131 rows, generation 1,678.74, renewables 321.439, coal 1,184.37, emissions 1,319.894, net imports 35.203.
SELECT
area,
COUNT(*) AS wide_rows,
MIN(month_start) AS first_month,
MAX(month_start) AS last_month,
ROUND(SUM(total_generation_twh), 3) AS gen_twh,
ROUND(SUM(renewables_twh), 3) AS renewables_twh,
ROUND(SUM(coal_twh), 3) AS coal_twh,
ROUND(SUM(total_emissions_mtco2e), 3) AS emissions_mt,
ROUND(SUM(net_imports_twh), 3) AS net_imports_twh
FROM `lucky-wonder-509711-c4.strategic_dashboard_ember.fact_power_monthly`
GROUP BY area
ORDER BY area;

-- R2: rows and generation per area and fuel group in the long table. Expect 9 rows and no 'Unmapped' group.
-- EU: Coal 262 / 4,353.893; Gas 131 / 5,210.454; Nuclear 131 / 7,199.854; Other fossil 131 / 901.297; Renewables 786 / 11,323.596.
-- Poland: Coal 262 / 1,184.362; Gas 131 / 132.31; Other fossil 131 / 40.621; Renewables 557 / 321.441.
SELECT
area,
fuel_group,
COUNT(*) AS fuel_rows,
ROUND(SUM(generation_twh), 3) AS generation_twh
FROM `lucky-wonder-509711-c4.strategic_dashboard_ember.fact_fuel_mix_monthly`
GROUP BY area, fuel_group
ORDER BY area, fuel_group;
