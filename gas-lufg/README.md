# Unaccounted-for Gas in Arkansas, and a Gas Volume Check Tool

Two small tools for a gas measurement team: a Power BI dashboard on lost and unaccounted-for gas (LUFG), and an Excel tool that checks daily meter readings before anyone reports on them.

**Decision this supports:** Which utilities and which meters deserve a second look first.

![Dashboard](dashboard.png)

## Part 1: LUFG dashboard (SQL, Power BI, DAX)

**Data:** 23,486 annual reports from 1,591 gas companies, 2010 to 2025, filed with PHMSA (public data).

**What I did**
1. Loaded 16 years of reports into Databricks and checked them in SQL
2. Found 7,362 reports with no fuel type, 768 for other fuels, and 236 values beyond plus or minus 25%
3. Kept natural gas reports from 2015 on, which left 15,169 reports from 1,435 companies
4. Built a Power BI model with 5 DAX measures and two charts

| Year | Summit, Arkansas | Arkansas average | US median |
|---|---|---|---|
| 2022 | 0.00% | 4.65% | 0.92% |
| 2023 | 3.32% | 6.06% | 0.76% |
| 2024 | 0.64% | 5.94% | 1.00% |
| 2025 | 2.03% | 3.47% | 1.00% |

**What it shows**
- The largest system in the state reported below the Arkansas average every year, but its number moves a lot from year to year
- Small town systems pull the state average up. In 2025 the highest was a system with 448 services
- A swing like that is a question to ask, not proof of a leak. Meter error, timing of reads and accounting can all move this number

**DAX measures**
```
Average LUFG = AVERAGE(gas_reports_clean[lufg_pct])
Summit LUFG = CALCULATE([Average LUFG], gas_reports_clean[operator_id] = 603, gas_reports_clean[state] = "AR")
Arkansas LUFG = CALCULATE([Average LUFG], gas_reports_clean[state] = "AR")
US Median LUFG = MEDIAN(gas_reports_clean[lufg_pct])
Summit vs Arkansas = [Summit LUFG] - [Arkansas LUFG]
```

## Part 2: Gas volume check tool (Excel, VBA)

**Data:** 360 daily readings from 12 large customer meters. **This is made-up sample data**, not real customers.

**What it does**
- Corrects each volume to standard pressure and temperature (14.73 psia, 60 F)
- Flags missing, zero or negative volumes, spikes, and pressure or temperature outside the normal range
- Flagged 14 of 360 readings for review
- Ranks the 12 meters by monthly volume. The top 3 use 69% of the gas, so an error there matters most

## Process map

```mermaid
flowchart LR
    A[Daily meter readings] --> B[Correct for pressure and temperature]
    B --> C[Run the volume check macro]
    C --> D{Flagged?}
    D -- Yes --> E[Review the reading and fix it at the source]
    E --> C
    D -- No --> F[Rank meters by monthly volume]
    F --> G[Report]
```

## Testing

[Requirements_and_UAT.xlsx](Requirements_and_UAT.xlsx) lists 8 requirements and 8 test cases. The first full run flagged 12 readings instead of 14, because the high temperature rule was reading the pressure column. I fixed the rule and tested it again.

## Limits
- Companies calculate and report LUFG themselves, so methods can differ
- The Arkansas line is a simple average, not weighted by size
- This system filed under CenterPoint Energy before 2022
- The volume formula leaves out compressibility, which real measurement software includes
- Personal project on public data. Not connected to any company named here

## Files
- [queries.sql](queries.sql): the SQL checks and cleaning
- [VolumeCheck.bas](VolumeCheck.bas): the VBA macro
- [Requirements_and_UAT.xlsx](Requirements_and_UAT.xlsx): requirements and test results
- [gas_reports_clean.csv](../gas_reports_clean.csv): the cleaned data
