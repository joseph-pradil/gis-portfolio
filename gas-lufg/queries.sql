-- Gas LUFG project: checks, cleaning and comparison (Databricks SQL)

-- 1. Did everything load? Expect 23,486 reports, 1,591 companies, 16 years
SELECT COUNT(*) AS reports,
       COUNT(DISTINCT operator_id) AS companies,
       COUNT(DISTINCT report_year) AS years
FROM workspace.default.gas_reports_raw;

-- 2. What is wrong with the data? Found 7,362 blank fuel types, 768 other fuels, 236 extreme values
SELECT COUNT(CASE WHEN commodity IS NULL THEN 1 END) AS blank_fuel,
       COUNT(CASE WHEN commodity <> 'Natural Gas' THEN 1 END) AS other_fuel,
       COUNT(CASE WHEN lufg_pct NOT BETWEEN -25 AND 25 THEN 1 END) AS extreme_values
FROM workspace.default.gas_reports_raw;

-- 3. Clean table: natural gas only, values beyond plus or minus 25% removed
--    2010 to 2014 has no fuel type and includes propane companies, so those years drop out
CREATE OR REPLACE TABLE workspace.default.gas_reports_clean AS
SELECT *
FROM workspace.default.gas_reports_raw
WHERE commodity = 'Natural Gas'
  AND lufg_pct BETWEEN -25 AND 25;

-- 4. How does Summit compare with Arkansas and the US?
SELECT report_year,
       MAX(CASE WHEN operator_id = 603 AND state = 'AR' THEN lufg_pct END) AS summit_arkansas,
       ROUND(AVG(CASE WHEN state = 'AR' THEN lufg_pct END), 2) AS arkansas_average,
       MEDIAN(lufg_pct) AS us_median
FROM workspace.default.gas_reports_clean
WHERE report_year >= 2022
GROUP BY report_year
ORDER BY report_year;
