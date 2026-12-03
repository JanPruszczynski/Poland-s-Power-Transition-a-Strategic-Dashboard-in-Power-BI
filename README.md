# Poland's Power Transition: a Strategic Dashboard in Power BI

A three-page Power BI report built on Ember's monthly electricity data. It asks one strategic question: **is Poland's electricity sector moving away from coal fast enough to reach its 2030 renewables target, and how does its pace compare with the rest of the EU?** I built it for a policy reader, such as leadership at the Ministry of Climate and Environment, who needs a verdict first and then the evidence behind it.

**Tools:** BigQuery SQL · Power BI Desktop (Import mode, DAX, HTML Content visual) · Python (independent checks) · Claude (Anthropic) as an AI collaborator throughout
**Dashboard type:** Strategic (one in a series of four, with analytical, operational and tactical dashboards)
**Data:** Ember, Monthly Electricity Data, Europe (CC BY 4.0), January 2016 to November 2026, Poland and the EU
**Last updated:** December 2026

> The data is a frozen copy taken in December 2026. Ember updates and sometimes revises its monthly figures, so a fresh download can give slightly different numbers for the latest months. The exact file I used is in `data/`.

---

## Contents

1. [Headline findings](#1-headline-findings)
2. [How AI was used in this project](#2-how-ai-was-used-in-this-project)
3. [Dashboard preview](#3-dashboard-preview)
4. [The business question, and what changed](#4-the-business-question-and-what-changed)
5. [Data, quality checks and cleaning](#5-data-quality-checks-and-cleaning)
6. [Definitions](#6-definitions)
7. [Design decisions](#7-design-decisions)
8. [Data model](#8-data-model)
9. [Dashboard pages and findings](#9-dashboard-pages-and-findings)
10. [Validation](#10-validation)
11. [Limitations](#11-limitations)
12. [Questions this raises for a policy team](#12-questions-this-raises-for-a-policy-team)
13. [Challenges and what went wrong](#13-challenges-and-what-went-wrong)
14. [Repository structure and how to reproduce](#14-repository-structure-and-how-to-reproduce)
15. [Appendix A: SQL](#appendix-a-sql)
16. [Appendix B: DAX](#appendix-b-dax)

---

## 1. Headline findings

All figures are for the 12 months to November 2026 unless stated otherwise.

- **Renewables produced 29.5% of Poland's electricity, about three times the 10.3% of 2016.** Most of that growth came before mid-2025. Since then the rolling share has stayed between 28.2% and 29.6%, and the last 12 months added only 0.1 percentage points (pp).
- **The 2030 target is moving out of reach at the current pace.** Reaching 51.6% by 2030 now needs 5.4 pp a year. The last three years averaged 1.5 pp a year, 27% of what is needed. At that pace Poland would reach about 35.5% in 2030, 16.1 pp short.
- **The official-style verdict is gentler than the pace numbers.** Under the UN SDG progress method, which credits everything gained since 2016, Poland scores 0.61 and lands in "Moderate progress, acceleration needed". I show both on page 1 because they answer different questions.
- **The EU is far ahead.** Renewables made up 48.4% of EU electricity, 18.9 pp more than in Poland.
- **Coal is falling, but fossil fuels as a whole are not.** Comparing the last 12 months with the same months three years earlier, coal generation fell by 9.6 TWh and renewables rose by 11.2 TWh. Gas rose by 8.6 TWh and other fossil fuels by 4.9 TWh, so fossil generation overall went up by 3.9 TWh.
- **Coal still produced 53.4% of Poland's electricity, against 9.5% across the EU.** Its share rose 0.8 pp over the last year.
- **Poland turned from a net importer into a net exporter.** Net imports of 4.0 TWh three years ago became net exports of 3.1 TWh. Generation rose 15.1 TWh over those three years while demand rose 8.0 TWh, so roughly half of the extra generation went to the swing in trade.
- **Polish electricity is 2.9 times as carbon-intensive as the EU average.** Each kWh came with 647 g CO2e, against 224 g in the EU. Polish intensity fell 28.9% since 2016, but the EU's fell 36.6%, so the gap widened from 2.6 to 2.9 times.
- **Emissions from electricity rose 5.7% in the last year, to 108.0 Mt CO2e.** Intensity follows coal's share almost exactly (correlation 0.996), so it only falls when coal does.

---

## 2. How AI was used in this project

<!-- Jan: this section is written in your voice from what happened in the project. Read it closely and change anything that doesn't match how you see it. -->

I used Claude (Anthropic's model, through claude.ai with a Claude Project and the Claude desktop app) throughout this project, as I did on my operational dashboard. After that project I set myself one rule for this one: I had to understand every step. The working instructions said so in writing. Claude had to keep the SQL at a level I can follow, explain anything beyond it before using it, build complicated queries in small steps, and give me two or three options at every decision.

**What Claude did.** Claude proposed the options for the dashboard type, the question and the dataset, and wrote the SQL for the snapshot tables and the validation queries. It profiled the data in Python, using written skills for exploratory data analysis and query review, and wrote the first drafts of the definitions and the specification. In Power BI it was connected to the open model through the Power BI modeling tools, so it inserted the 73 DAX measures with their descriptions directly, and ran its own check queries against the model. It also built the report pages by writing the report definition files, including the 16 HTML measures that draw the headers, KPI tiles, gauge and takeaways. Those HTML and SVG measures are the most complex code in the project and were written entirely by Claude. Finally, it reviewed the finished dashboard the way a manager would and listed what to change.

**What I did.** I chose the strategic dashboard as the next type, picked the question and its three sub-questions, and defined the audience. I chose the Ember dataset and the 2030 target (the lower end of the government's range), and decided to measure progress on a rolling 12-month basis with a three-year average pace. I ran every SQL query in BigQuery myself and pasted the results back, and I checked the model step by step in Power BI before any visuals were added. I chose the colours (coal red, EU blue), built the page navigation myself after two attempts at a generated one didn't work, and labelled the target line. I accepted or changed every page after looking at it.

**The SQL stayed at my level this time.** The snapshot queries use a pivot with `SUM(CASE ...)`, a `CASE` mapping and simple filters. The validation queries add a CTE and joins on the full key. There is no scripting, no range join and no array logic, which were the parts that lost me on the operational dashboard.

Every measure was checked against a number produced by a separate calculation in Python, and the expected value was written down before the check ran (section 10). I trust that part of the process most.

---

## 3. Dashboard preview

| Page | Question it answers |
|---|---|
| **1. On track?** | How far is the renewables share from the 2030 target, and is the pace enough? |
| **2. Coal** | How fast is coal falling, and what is replacing it? |
| **3. Emissions** | Is the carbon intensity of Polish electricity falling, and how does it compare with the EU? |

Page 1: On track? <img width="1920" height="1080" alt="Strategic Dashboard On track" src="https://github.com/user-attachments/assets/fbbd2620-dbb2-4e05-add4-a8d6ae46193e" />
Page 2: Coal <img width="1920" height="1080" alt="Strategic Dashboard Coal" src="https://github.com/user-attachments/assets/fb4a01c5-1c6d-4aad-acca-870a52d4d4c6" />
Page 3: Emissions <img width="1920" height="1080" alt="Strategic Dashboard Emissions" src="https://github.com/user-attachments/assets/237692d3-9068-48a8-88b3-aaa67b8c9698" />

A PDF of all three pages is in [Ember Power Strategic Dashboard.pdf](https://github.com/user-attachments/files/35823393/Ember.Power.Strategic.Dashboard.pdf)

---

## 4. The business question, and what changed

The question stayed the same from the first draft to the end:

> *Is Poland's electricity sector moving away from coal fast enough to reach its 2030 renewables target, and how does its pace compare with the rest of the EU?*

Three sub-questions break it down, one per page:

1. **Target gap and pace.** How far is the renewables share from the 2030 target, how many pp a year must it gain from now on, and how does that compare with recent years?
2. **Coal exit.** How fast is coal's share falling, and what replaces it: renewables, gas or imports?
3. **Emissions.** Is the carbon intensity of Polish electricity falling, and how does it compare with the EU average?

The EU runs through pages 1 and 3 as a benchmark line rather than as a fourth question.

What changed along the way:

1. **The target.** The updated KPEiK (Poland's National Energy and Climate Plan, adopted in June 2026) gives renewables 51.6% to 53.2% of electricity generation in 2030, depending on scenario. I used the lower end, 51.6%, as the target line. The 2019 plan had aimed for about 32%, so the bar has moved a lot.
2. **How to measure progress.** I left this open until the data was profiled. Monthly shares swing hard with the seasons: Poland's monthly renewables share ranges from 7.3% to 42.3% in the window. A single month would make the verdict depend on the weather, so every headline number is a rolling 12-month figure, and the history is shown by calendar year.
3. **The pace.** I chose a three-year average for the pace achieved, so one windy year cannot make the trend look better than it is.
4. **Two verdicts, not one.** The UN SDG method compares the projected 2030 share with the whole distance from the 2016 baseline to the target. The pace ratio compares the recent pace with the pace needed from now. They disagree (0.61 against 27%), and I kept both because a policy reader should see that the generous view and the strict view point in the same direction but with very different urgency.
5. **The design.** The first specification had standard cards and charts. After looking at public target trackers (the UN SDG progress chart, WHO delivery dashboards and a news outlet's target tracker) and a few dashboard designs I liked, I changed to a dark theme with a hero gauge, KPI tiles that combine a value, a change pill and a sparkline, and a written verdict under every page title. Those elements needed the HTML Content visual.
6. **A design review.** When the three pages were done I asked for a critique as if from a manager. It produced 11 changes, among them a colour rule (green only for renewables and good news, the EU always blue, Poland's line in the colour of what it measures), bigger text, a note under the gauge explaining the UN method, and the correlation in the scatter subtitle.

---

## 5. Data, quality checks and cleaning

### Source

[Ember, Monthly Electricity Data](https://ember-energy.org/data/monthly-electricity-data/), Europe file, licensed CC BY 4.0. It is a long table: one row per area, month and electricity source, with generation in TWh, emissions in Mt CO2e and a few derived columns. The file I used has 93,995 rows covering 38 areas and January 2010 to November 2026. It is 14 MB, so it loads through the BigQuery web upload, with no command line.

The column headers contain brackets, for example `Generation (TWh)`, which the BigQuery upload refused. I loaded the file with an explicit schema that renames every column (`sql/00_raw_table_schema.json`).

### Tables

| Table | Rows | Grain |
|---|---|---|
| `ember_monthly_raw` | 93,995 | One row per area, month and electricity source, as published |
| `fact_power_monthly` | 262 | One row per area (Poland, EU) and month, 2016-01 to 2026-11; one column per measure |
| `fact_fuel_mix_monthly` | 2,522 | One row per area, month and base fuel (11 fuels), with a fuel group |
| `dim_targets` | 1 | Poland's 2030 renewables target and its scenario range |

### What profiling showed

Profiling ran in two passes: SQL in BigQuery, then an independent Python pass on the same CSV.

| Check | Result |
|---|---|
| Duplicates on area + month + source | None |
| Dates | All 93,995 convert to a date. No missing months for Poland or the EU |
| Window | Poland has data from 2015-01, the EU from 2016-01. I used 2016-01 to 2026-11 for both, so every chart shares one time axis |
| EU total | Exists as its own area, "EU" (area type Region). It covers the 27 current members for the whole window and never includes the UK |
| Aggregate rows | "Total generation", "Renewables", "Coal" and so on equal the sum of their parts within 0.004 TWh (EU) and 0.002 TWh (Poland) |
| Gaps in sources | Poland has no nuclear. Offshore wind appears only from August 2026 and "Other renewables" from July 2024. A missing row means no generation |
| Emissions | Lifecycle emissions, so wind and solar carry small emissions too |
| Outliers | Every flagged value traced to a real season or trend: winter wind peaks, the 2025 and 2026 solar summers, the four highest gas months (Nov 2025 to Feb 2026), the 2020 dip and 2021 rebound |
| Monthly swings | Poland's renewables share ranges from 7.3% to 42.3% by month, coal from 42.9% to 88.1%. This decided the rolling 12-month approach |

### Cleaning rules

1. `month_start` is the text date cast to a DATE. Only January 2016 to November 2026 is kept, a fixed window.
2. Only Poland and the EU are kept.
3. The year-on-year columns and Ember's share columns are dropped. Changes and shares are calculated in DAX from TWh, so they always add up. Ember's shares were used only to validate mine.
4. ISO code, continent, region and membership flags are dropped.
5. In the wide table a missing source-month counts as 0 TWh, which the pivot does by itself. In the long table it is left absent, which sums the same.
6. Base fuels are selected by name, not by Ember's "aggregated source" flag, because the flag is inconsistent (hard coal is marked as aggregated, lignite is not).
7. Ember's lifecycle emissions are kept as published.
8. The 2030 target lives in its own table, so the target can change without touching a measure.

### Column mapping, raw to snapshot

| Raw column | Snapshot column | Transformation |
|---|---|---|
| `area` | `area` | Filtered to Poland and EU |
| `date` | `month_start` | Cast to DATE |
| `generation_twh` where source = Total generation, Renewables, Wind, Solar, Fossil, Coal, Gas, Nuclear, Net imports, Demand | `total_generation_twh`, `renewables_twh`, `wind_twh`, `solar_twh`, `fossil_twh`, `coal_twh`, `gas_twh`, `nuclear_twh`, `net_imports_twh`, `demand_twh` | Pivot, one column per source (wide table) |
| `emissions_mtco2e` where source = Total generation | `total_emissions_mtco2e` | Pivot (wide table) |
| `electricity_source` for the 11 base fuels | `fuel`, `fuel_group` | Kept as rows and mapped to Coal, Gas, Other fossil, Nuclear or Renewables (long table) |
| `generation_twh` for the 11 base fuels | `generation_twh` | Direct (long table) |
| YoY columns, share columns, intensity, ISO code, continent, region, membership flags | dropped | Calculated in DAX instead, or not needed |

---

## 6. Definitions

| Term | Definition |
|---|---|
| **R12M** | Rolling 12 months: the 12 months ending at the latest month with data (November 2026). The first complete window ends in December 2016 |
| **Share of generation** | Generation from a source ÷ total generation × 100, both summed over the same months. Never an average of monthly shares |
| **Renewables** | Wind (onshore and offshore), solar, hydro, bioenergy and other renewables |
| **Coal** | Hard coal and lignite |
| **Other fossil** | Ember's definition: oil and petroleum products, manufactured gases and waste |
| **Net imports** | Imports minus exports, TWh. Negative means Poland exported more than it imported |
| **Emissions intensity** | 1,000 × emissions (Mt CO2e) ÷ generation (TWh) = g CO2e per kWh, over the same months |
| **Target** | 51.6% renewables share of generation in 2030 (KPEiK, June 2026, lower end of the 51.6% to 53.2% range). Read as the R12M share ending December 2030, which is the calendar year 2030 |
| **Target gap** | Target − current R12M share, pp |
| **Years left** | Months from the latest data month to December 2030 ÷ 12 (4.08 years from November 2026) |
| **Required pace** | Target gap ÷ years left, pp a year |
| **Achieved pace** | (R12M share now − R12M share 36 months earlier) ÷ 3, pp a year |
| **Pace ratio** | Achieved pace ÷ required pace. 100% means on track |
| **Projected 2030 share** | Current R12M share + achieved pace × years left. A straight line, not a forecast |
| **Baseline** | The R12M share in December 2016 (= calendar 2016), 10.3% |
| **Progress ratio (UN method)** | (Projected 2030 share − baseline) ÷ (target − baseline) |
| **Status bands** | UN SDG progress bands on the progress ratio: 0.95 or more On track; 0.50 to 0.95 Moderate progress, acceleration needed; 0.10 to 0.50 Marginal progress, significant acceleration needed; 0 to 0.10 Stagnation; below 0 Regression |
| **3-year change by fuel** | R12M generation of a fuel group now minus the same 12 months three years earlier, TWh |
| **EU** | Ember's EU total, the 27 current member states for the whole window |

---

## 7. Design decisions

| Decision | Reasoning |
|---|---|
| Rolling 12-month headline figures | Monthly shares swing hard within a year: in 2025 Poland's monthly renewables share moved over a range of 23 pp. A 12-month window removes the seasons and still updates every month |
| Calendar-year bars for history, 2016 to 2025 | Easier to read for a policy audience. 2026 is left out because it has only 11 months |
| Shares as ratios of sums | Averaging monthly percentages would give winter and summer months the same weight regardless of how much was generated |
| Three-year average for the achieved pace | One unusual year (for example a very windy one) cannot set the trend on its own |
| UN SDG method for the status, pace ratio as a separate tile | The UN method is a recognised standard but rewards progress already made. The pace ratio asks the stricter question. Showing both is more honest than picking the kinder one |
| Target in its own table | The target is a policy assumption, not data. Keeping it separate makes it easy to change to 53.2% or a future revision |
| A dashed required path to 2030 on the main chart | Shows the distance and the slope needed in one picture |
| Diverging bar chart for "what replaced coal" | Answers sub-question 2 directly: what went down, what went up, by how much |
| Scatter of coal share against intensity | Shows why intensity is stuck: it moves with coal almost one for one |
| HTML Content visual for headers, tiles, gauge and takeaways | Native cards cannot combine a value, a change pill, a sparkline and text in one tile. The measures return HTML and SVG text that the visual renders |
| Every takeaway built from measures | The text always matches the numbers, and it updates if the data is refreshed |
| Dark theme with one accent | Dark slate background, green only for renewables and good news, EU always blue, coal red, gas amber, other fossil grey. Poland's line takes the colour of what it measures (green for renewables, red for coal, neutral grey for intensity and emissions) |
| Status and change pills always carry words | Colour is never the only signal, for readers who cannot tell red from green |
| No area slicer | The dashboard is about Poland. The EU is a fixed benchmark, so tiles filter to Poland at visual level and trend charts show both areas |

---

## 8. Data model

A star-style model. All five relationships are many-to-one, single direction and active.

```
dim_date ──< fact_power_monthly    >── dim_area ──< dim_targets
         └─< fact_fuel_mix_monthly >──┘
```

| From (many) | To (one) |
|---|---|
| `fact_power_monthly[month_start]`, `fact_fuel_mix_monthly[month_start]` | `dim_date[Date]` |
| `fact_power_monthly[area]`, `fact_fuel_mix_monthly[area]` | `dim_area[area]` |
| `dim_targets[area]` | `dim_area[area]` |

| Table | Role |
|---|---|
| `fact_power_monthly` | Totals, shares, intensity, imports, emissions |
| `fact_fuel_mix_monthly` | Fuel mix by calendar year and the 3-year change by fuel group |
| `dim_targets` | The 2030 target and its range |
| `dim_date` | DAX calendar, 1 January 2016 to 31 December 2030, marked as the date table. Runs to 2030 so the required path can reach the target year. Month names and year-month labels have sort-by columns |
| `dim_area` | DAX table with two rows, Poland (sort 1) and EU (sort 2) |
| `Measures Table` | All 73 measures |

The three BigQuery tables load in Import mode. Power Query only navigates to each table; there are no transformation steps, because the cleaning happens in SQL. Key columns are hidden, and auto date/time is off.

**Measures** (73, every one with a description in the model; full code in [`dax/strategic_dashboard_measures.txt`](dax/strategic_dashboard_measures.txt))

| Folder | Count | What is in it |
|---|---|---|
| Base | 10 | Sums of generation by source, net imports, emissions |
| Share | 3 | Monthly shares and intensity |
| R12M | 9 | Rolling 12-month sums, the latest data month and a completeness check |
| KPI | 4 | R12M renewables, coal and gas shares, R12M intensity |
| Change | 7 | Change against a year earlier, change since 2016, 3-year change by fuel |
| Benchmark | 8 | EU versions of the KPIs, Poland-to-EU gaps and ratios, the coal-intensity correlation |
| Target | 13 | Target, gap, required and achieved pace, projection, progress ratio, status label and colour, required path |
| Text | 3 | Dynamic subtitles (page 1 verdict, pace sentence, scatter subtitle) |
| HTML | 16 | Page headers, hero gauge and hero intensity tile, 8 KPI tiles, 3 takeaway panels |

---

## 9. Dashboard pages and findings

### Page 1: On track?

A hero gauge with the R12M renewables share (29.5%) against the 51.6% target and the status badge, three KPI tiles (gap to target, pace, EU share), the main trend chart and calendar-year columns.

The main chart shows the R12M renewables share for Poland and the EU from December 2016, with the target line and a dashed required path from November 2026 to December 2030. Poland's line rose from 10.3% to about 29% between 2016 and mid-2025, with a dip in 2018, and has been flat since. Its highest point was 29.6% in August 2025.

| Year | 2016 | 2017 | 2018 | 2019 | 2020 | 2021 | 2022 | 2023 | 2024 | 2025 |
|---|---|---|---|---|---|---|---|---|---|---|
| Renewables share, Poland | 10.3% | 11.8% | 10.6% | 13.0% | 15.0% | 14.7% | 19.3% | 26.0% | 29.0% | 29.1% |

The big jumps came in 2022 and 2023 (+4.6 and +6.7 pp). 2024 and 2025 added 3.0 and 0.1 pp. Reaching the target needs 5.4 pp every year until 2030, so the target needs a pace Poland reached only once, in 2023. Against the upper end of the range (53.2%) it would be about 5.8 pp a year.

### Page 2: Coal

Three KPI tiles (coal share, gas share, net imports), a diverging bar chart of the 3-year change by fuel group, the fuel mix by calendar year with a year slider, and the R12M coal share for Poland and the EU.

| Fuel group, Poland | Change in 12-month generation, last 12 months vs three years earlier |
|---|---|
| Renewables | +11.2 TWh |
| Gas | +8.6 TWh |
| Other fossil | +4.9 TWh |
| Coal | −9.6 TWh |

By calendar year, coal fell from 84.7% of generation in 2016 to 52.4% in 2025. Over the same years gas grew from 3.5% to 13.3%, other fossil from 1.5% to 5.2%, wind from 7.8% to 13.9% and solar from 0.1% to 12.2%. The last year broke the pattern: coal's R12M share rose 0.8 pp to 53.4% while gas fell 0.5 pp to 12.3%. Gas is still well above the 7.8% of three years earlier.

### Page 3: Emissions

A hero tile with the R12M intensity (647 g CO2e/kWh) against the EU (224 g), two KPI tiles (emissions with their trend, intensity change since 2016 against the EU), the R12M intensity of Poland and the EU, and a scatter of coal share against intensity.

Intensity fell from 910 g/kWh in calendar 2016 to 645 g in 2025, and emissions from 135.3 to 101.9 Mt CO2e. Over the last 12 months emissions went back up 5.7% to 108.0 Mt, and intensity rose 0.4%. The EU's intensity fell faster than Poland's (−36.6% against −28.9% since 2016), so Poland went from 2.6 to 2.9 times the EU level. In the scatter, each dot is one month's rolling 12-month figures. The dots fall on an almost straight line (correlation 0.996): over this period, the carbon intensity of Polish electricity has been almost entirely a function of coal's share.

---

## 10. Validation

Every number was checked against a value calculated separately, and the expected value was written down before the check ran.

**Snapshot tables in BigQuery** (`sql/04_validation_queries.sql`, V1 to V6)

| Check | Expected | Observed |
|---|---|---|
| V1 rows per area | Wide 131 and 131; long EU 1,441, Poland 1,081; 2016-01 to 2026-11 | Same |
| V2 duplicate keys | None | None |
| V3 NULLs and ranges | 0 NULLs; Poland generation 10.189 to 16.089 TWh, net imports −0.89 to 1.441; EU generation 189.527 to 274.213 | Same |
| V4 wide table vs sum of fuels, month by month | Gaps of a few thousandths of a TWh (rounding in Ember's aggregate rows) | Largest gap 0.002 TWh Poland, 0.004 TWh EU on total generation, 0.002 on renewables |
| V5 my intensity formula vs Ember's intensity column | Equal | Largest gap 0.0005 g/kWh |
| V6 Poland 2024 vs an outside summary of Polish data | Close | 157.3 TWh, renewables 29.0%, coal 56.6%, against 29.4% and 56.2% in the outside source (see limitations) |

**Independent rebuild in Python.** I rebuilt the wide table in pandas from the CSV, without BigQuery. It reproduced the BigQuery results exactly: the row counts, the Poland January to March 2025 values (15.695, 13.895 and 13.825 TWh), the ranges from V3 and the 2024 figures from V6. It also showed that demand equals generation plus net imports in every month (largest gap 0.001 TWh).

**Power BI measures.** Each measure was checked against the pandas rebuild as it was added. In the final validation I recomputed 49 displayed numbers from the CSV and compared them with the model:

| Value | Independent (pandas) | Power BI |
|---|---|---|
| Renewables share R12M, Poland / EU | 29.503 / 48.450 | 29.503 / 48.450 |
| Baseline (Dec 2016) | 10.307 | 10.307 |
| Required / achieved pace, pp a year | 5.412 / 1.474 | 5.412 / 1.474 |
| Projected 2030 share | 35.522 | 35.522 |
| Progress ratio | 0.611 | 0.611 |
| Coal share, Poland / EU | 53.423 / 9.475 | 53.423 / 9.475 |
| Net imports now / three years earlier, TWh | −3.112 / 3.965 | −3.112 / 3.965 |
| 3-year change: coal / renewables / gas / other fossil, TWh | −9.646 / 11.156 / 8.630 / 4.934 | −9.645 / 11.158 / 8.630 / 4.934 |
| Intensity, Poland / EU, g/kWh | 647.47 / 223.65 | 647.47 / 223.65 |
| Intensity change since 2016, Poland / EU | −28.85% / −36.58% | −28.85% / −36.58% |
| Emissions R12M / change | 107.986 Mt / +5.70% | 107.986 Mt / +5.70% |
| Coal share vs intensity correlation | 0.996 | 0.996 |
| Calendar-year renewables share 2016 to 2025 | 10 values | All 10 equal |

The 0.001 to 0.002 TWh differences in the 3-year change come from the same rounding as V4: the bar chart sums individual fuels, while my check used Ember's totals. No displayed value changes.

**Model against BigQuery.** After the last refresh, row counts and column totals in the model equal the BigQuery tables exactly for every area and fuel group (queries R1 and R2). For example, Poland generation is 1,678.74 TWh and EU generation 28,989.074 TWh in both. All 73 measures have a description and none is in an error state.

**Anomaly checks.** Fossil + renewables + nuclear equals total generation in every month. "Other fossil" (fossil − coal − gas) is never negative. The largest month-to-month swings (Poland, March 2025: coal −10.1 pp, renewables +9.6 pp) are real data and are smoothed by the rolling window. 2026 does not appear in either calendar-year chart.

**Mistakes caught along the way.**

- The first upload failed on the bracketed column names. Fixed with an explicit schema.
- The query review pointed out that the fuel mapping used `ELSE 'Renewables'`, so a new fuel added later would be silently labelled as renewable. The renewable fuels are now listed by name and anything else becomes 'Unmapped', which R2 checks for.
- The relationship from `dim_targets` was first created in both directions; it was changed to single direction.
- After the design review, the scatter subtitle was cut off before the correlation and the gauge note was clipped. Both were shortened.

---

## 11. Limitations

- **The target is a range.** KPEiK gives 51.6% to 53.2% depending on the scenario. I used the lower end. Against 53.2% every gap and pace figure is worse.
- **Ember's method is not the government's.** For full-year 2024 my data gives renewables at 29.0% and coal at 56.6%. An outside summary of Polish data gives 29.4% and 56.2%. The differences are 0.4 pp each and come from different sources and methods. Official progress reporting may differ slightly from this dashboard.
- **The projection is a straight line.** It extends the last three years. It does not know about offshore wind farms coming online (Polish offshore wind appears in the data only from August 2026) or about planned coal closures.
- **The correlation is partly mechanical.** Intensity is emissions divided by generation, and coal has by far the highest emissions per kWh. A near-perfect correlation between coal share and intensity is expected by construction. It confirms that coal sets the intensity, but it is not independent evidence.
- **Lifecycle emissions.** Ember counts emissions from building plants too, so wind and solar are not zero. Figures will differ from sources that count only combustion.
- **The EU figure is Ember's published total.** It covers the 27 current members for the whole window. For Croatia, Luxembourg and Malta it includes early years that have no monthly country rows. Even when all 27 country rows exist, the EU total is up to 0.8 TWh a month (under 0.4%) above their sum. I did not rebuild it from country data.
- **Rolling figures lag.** A sharp change shows in full only after 12 months.
- **The latest months can be revised.** Ember updates recent data. This is a frozen snapshot to November 2026.

---

## 12. Questions this raises for a policy team

The data cannot answer these. They are what I would want to look at next.

1. **Why has the renewables share stood still since mid-2025?** It went from 10.3% to 29% in nine years and has not moved since. Is the cause slower wind and solar additions, grid constraints, curtailment, or higher total generation diluting the share?
2. **Is gas a bridge or a new dependency?** Gas grew from 3.5% of generation in 2016 to 13.3% in 2025 and took a large part of coal's place. It lowers intensity less than renewables, and it changes the import risk.
3. **Where does the extra generation go?** Generation rose 15.1 TWh in three years while demand rose 8.0 TWh, and Poland moved from net imports to net exports. Exporting fossil-heavy electricity raises Poland's emissions without serving its own demand.
4. **Track both ends of the target range.** At the upper end (53.2%) the required pace is about 5.8 pp a year.
5. **Watch offshore wind.** It is the largest planned addition and has just started appearing in the data. A refreshed version of this dashboard would show quickly whether it changes the pace.

---

## 13. Challenges and what went wrong

- **Uploading the data.** The BigQuery web upload rejected the CSV headers because of the brackets. I had to write an explicit schema to get it in.
- **Building pages as files.** Most of the report was built by writing Power BI's report definition files rather than by dragging visuals. Power BI does not reload those files while it is open, so every round of changes meant saving, closing and reopening. Some problems only appeared on reopening: gauge labels clipped at the edge, a slicer too short to show its slider, and text that ran out of its box after the fonts were enlarged.
- **The navigation bar.** Two attempts at a generated navigation bar failed (invisible button text, then icons hidden behind the button fill and an unwanted scrollbar). I built it myself with native Power BI buttons in the end, which was faster than a third attempt.
- **Two verdicts that seem to disagree.** "Moderate progress" next to "27% of the required pace" looks contradictory at first. It took a note under the gauge and a section in this README to explain that they measure different things.
- **Keeping the colour meaningful.** The first version used green for Poland everywhere, so a rising coal line was green. The design review fixed it with a colour rule.

---

## 14. Repository structure and how to reproduce

```
.
├── README.md
├── .gitignore                                  # keeps the data cache and local settings out
├── Ember Power Strategic Dashboard.pbip        # Power BI project (open this)
├── Ember Power Strategic Dashboard.Report/     # report pages and visuals
├── Ember Power Strategic Dashboard.SemanticModel/  # model: tables, relationships, measures
├── Ember Power Strategic Dashboard.pdf         # export of the three pages
├── Poland_Power_Dark_theme.json                # report theme
│── release_generation_monthly_lower.csv    # Ember Europe monthly data, as downloaded (CC BY 4.0)
├── dax/
│   └── strategic_dashboard_measures.txt        # all 73 measures with descriptions                  
└── sql/
    ├── 00_raw_table_schema.json                # schema for the BigQuery upload
    ├── 01_fact_power_monthly.sql
    ├── 02_fact_fuel_mix_monthly.sql
    ├── 03_dim_targets.sql
    └── 04_validation_queries.sql
```

**The `.pbip` does not contain the data.** Power BI keeps imported data in a cache that is not committed, so the report needs the three tables in a BigQuery project you can read. Everything below runs in the BigQuery web console and Power BI Desktop, with no command line.

1. **Create the dataset.** In the BigQuery console, create a dataset called `strategic_dashboard_ember` in your project.
2. **Upload the raw data.** Create a table from upload: source `data/release_generation_monthly_lower.csv`, table name `ember_monthly_raw`. Under Schema, choose "Edit as text" and paste the contents of `sql/00_raw_table_schema.json`. Under Advanced options, set "Header rows to skip" to 1. Expect 93,995 rows.
3. **Build the snapshot tables.** In `sql/01` to `sql/04`, replace `lucky-wonder-509711-c4` with your project ID. Run `01_fact_power_monthly.sql`, `02_fact_fuel_mix_monthly.sql` and `03_dim_targets.sql`, in any order.
4. **Validate.** Run the queries in `04_validation_queries.sql`. Each one states the result to expect. With the CSV from this repository the results match exactly.
5. **Open the report.** Open `Ember Power Strategic Dashboard.pbip` in Power BI Desktop. The headers, tiles and takeaways use the **HTML Content** custom visual from AppSource. If Power BI asks for it, add it through "Get more visuals". In Power Query, change the billing project and the project name in the first navigation step of `fact_power_monthly`, `fact_fuel_mix_monthly` and `dim_targets` to your own, then refresh.
6. **Check the model.** Compare with section 10. R1 and R2 in `04_validation_queries.sql` give the totals the model should hold after refresh.

With a newer Ember download, the numbers for the latest months will differ slightly, and the window in `01` and `02` (`2016-01-01` to `2026-11-01`) can be moved forward. The measures find the latest month on their own.

**Credit.** Data: Ember (2026), Monthly Electricity Data, licensed under CC BY 4.0.

---

## Appendix A: SQL

<details>
<summary><code>sql/01_fact_power_monthly.sql</code>: the wide monthly table</summary>

```sql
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
```

</details>

<details>
<summary><code>sql/02_fact_fuel_mix_monthly.sql</code>: the long fuel-mix table</summary>

```sql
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
```

</details>

The targets table (`sql/03_dim_targets.sql`) and all validation queries (`sql/04_validation_queries.sql`) are in the `sql/` folder.

---

## Appendix B: DAX

All 73 measures, each with its description, are in [`dax/strategic_dashboard_measures.txt`](dax/strategic_dashboard_measures.txt). The core logic of page 1 is below.

<details>
<summary>Rolling 12 months, target and pace</summary>

```dax
// Last month with data in the current filter context; the end of every rolling-12-month window.
Latest Data Month =
MAX ( fact_power_monthly[month_start] )

// TRUE when a full 12 months of data end at Latest Data Month. Stops partial windows (before Dec 2016) from showing.
R12M Complete =
VAR _end = [Latest Data Month]
RETURN
    IF (
        ISBLANK ( _end ),
        FALSE (),
        CALCULATE (
            DISTINCTCOUNT ( fact_power_monthly[month_start] ),
            DATESINPERIOD ( dim_date[Date], _end, -12, MONTH )
        ) = 12
    )

// Renewables generation in the 12 months ending at Latest Data Month, TWh.
Renewables R12M TWh =
VAR _end = [Latest Data Month]
RETURN
    IF (
        [R12M Complete],
        CALCULATE ( [Renewables TWh], DATESINPERIOD ( dim_date[Date], _end, -12, MONTH ) )
    )

// Headline KPI. Renewables as % of generation over the 12 months ending at Latest Data Month.
Renewables Share R12M % =
DIVIDE ( [Renewables R12M TWh], [Total Generation R12M TWh] ) * 100

// Years from Latest Data Month until the 12-month window ending December of the target year.
Years Left to Target =
VAR _end = [Latest Data Month]
VAR _year = [Target Year]
RETURN
    IF (
        NOT ISBLANK ( _end ) && NOT ISBLANK ( _year ),
        DATEDIFF ( _end, DATE ( _year, 12, 1 ), MONTH ) / 12
    )

// Percentage points per year the renewables share must gain to reach the target on time.
Required Pace pp per Year =
DIVIDE ( [Target Gap pp], [Years Left to Target] )

// Average yearly gain in the rolling-12-month renewables share over the last 3 years, pp per year.
Achieved Pace pp per Year =
VAR _end = [Latest Data Month]
VAR _now = [Renewables Share R12M %]
VAR _then = CALCULATE ( [Renewables Share R12M %], dim_date[Date] = EDATE ( _end, -36 ) )
RETURN
    IF ( NOT ISBLANK ( _now ) && NOT ISBLANK ( _then ), ( _now - _then ) / 3 )

// Renewables share expected in the target year if the 3-year achieved pace continues (straight-line projection).
Projected Share at Target Year % =
VAR _share = [Renewables Share R12M %]
VAR _pace = [Achieved Pace pp per Year]
VAR _years = [Years Left to Target]
RETURN
    IF (
        NOT ISBLANK ( _share ) && NOT ISBLANK ( _pace ) && NOT ISBLANK ( _years ),
        _share + _pace * _years
    )
```

</details>

<details>
<summary>UN progress method and status</summary>

```dax
// Rolling-12-month renewables share in the first complete window (Dec 2016). Starting point for the UN progress assessment.
Baseline Share % =
VAR _first =
    CALCULATE ( MIN ( fact_power_monthly[month_start] ), REMOVEFILTERS ( dim_date ) )
RETURN
    IF (
        NOT ISBLANK ( _first ),
        CALCULATE ( [Renewables Share R12M %], dim_date[Date] = EDATE ( _first, 11 ) )
    )

// UN SDG progress method: share of the distance from baseline (Dec 2016) to target that would be covered by the target year at the current pace.
Progress Ratio =
VAR _base = [Baseline Share %]
VAR _proj = [Projected Share at Target Year %]
VAR _target = [Renewables Target %]
RETURN
    IF (
        NOT ISBLANK ( _base ) && NOT ISBLANK ( _proj ) && NOT ISBLANK ( _target ),
        DIVIDE ( _proj - _base, _target - _base )
    )

// Verdict using the UN SDG progress bands on Progress Ratio.
Status Label =
VAR _r = [Progress Ratio]
RETURN
    SWITCH (
        TRUE (),
        ISBLANK ( _r ), BLANK (),
        _r >= 0.95, "On track",
        _r >= 0.50, "Moderate progress, acceleration needed",
        _r >= 0.10, "Marginal progress, significant acceleration needed",
        _r >= 0, "Stagnation",
        "Regression"
    )

// Achieved pace as a share of required pace. 100% means on track for the target.
Pace Ratio =
DIVIDE ( [Achieved Pace pp per Year], [Required Pace pp per Year] )
```

</details>

<details>
<summary>Date and area tables</summary>

```dax
dim_date =
ADDCOLUMNS (
    CALENDAR ( DATE ( 2016, 1, 1 ), DATE ( 2030, 12, 31 ) ),
    "Year", YEAR ( [Date] ),
    "Month Number", MONTH ( [Date] ),
    "Month Name", FORMAT ( [Date], "mmm" ),
    "Month Start", DATE ( YEAR ( [Date] ), MONTH ( [Date] ), 1 ),
    "Year Month", FORMAT ( [Date], "mmm yyyy" ),
    "Year Month Number", YEAR ( [Date] ) * 100 + MONTH ( [Date] )
)

dim_area =
DATATABLE (
    "area", STRING,
    "Area Sort", INTEGER,
    {
        { "Poland", 1 },
        { "EU", 2 }
    }
)
```

</details>

---

## Author

**Jan Pruszczyński**, Warsaw · [LinkedIn](https://www.linkedin.com/in/jan-pruszczynski) · [GitHub](https://github.com/JanPruszczynski)
<img width="1920" height="1080" alt="Strategic Dashboard On track" src="https://github.com/user-attachments/assets/f7ee4f4d-ae74-445e-9d49-b0ef8dc4c325" />
