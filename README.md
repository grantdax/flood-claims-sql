# Flood Claims SQL Explorer

Self-taught SQL analysis of **2.72 million real flood-insurance claims** from FEMA's National Flood Insurance Program (1977–2026), using DuckDB. The dataset is too large for Excel (2.7M rows vs Excel's ~1.05M cap) — so the tool choice is part of the story.

**[→ Read the findings](findings.md)** · **[→ Open the interactive dashboard](dashboard.html)**

---

## Headline findings

1. **A few coastal states dominate total losses.** Florida, Louisiana, and Texas lead by a wide margin; FL and LA are effectively tied at ~$16.6B in building payouts each.
2. **Frequency is not severity.** Louisiana files the *most* claims, but Florida pays *more per claim* ($50,180 avg, highest in the US) — so FL leads on both total dollars and severity. Mississippi is a rare-but-catastrophic outlier.
3. **Losses are event-driven, not a steady climb.** Payouts spike in hurricane years (Sandy 2012 $8.3B, Harvey/Irma 2017 $8.3B, 2024 $7.7B), not gradually.

Plus the data-quality lessons that make the analysis honest: incomplete edge years, money stored as floating point, and ~70–95% null columns. See [`findings.md`](findings.md).

## The data

- **Source:** [FEMA OpenFEMA — FIMA NFIP Redacted Claims v2](https://www.fema.gov/openfema-data-page/fima-nfip-redacted-claims-v2)
- **Size:** 2,721,780 rows × 73 columns
- The CSV (~1GB) is **not** in this repo — download it from the link above. All figures here use building-claim payouts (`amountPaidOnBuildingClaim`).

## Tools

- **[DuckDB](https://duckdb.org)** (CLI) — an in-process, columnar SQL engine that reads CSVs directly. No server, no import.
- **Chart.js** — for the interactive dashboard.

## How to run it

1. Install DuckDB CLI from https://duckdb.org (single executable, no setup).
2. Download the claims CSV from the FEMA link above into the same folder.
3. Launch DuckDB and run any query in [`queries/`](queries/):
   ```sql
   .read queries/02_payout_by_state.sql
   ```
4. Open `dashboard.html` in a browser for the visualizations.

## Repo structure

```
flood-claims-sql/
├── README.md            <- you are here
├── findings.md          <- the writeup: 3 findings + data-quality notes
├── dashboard.html       <- interactive charts (Chart.js)
├── data_dictionary.md   <- columns used + quirks caught while profiling
├── journal.md           <- session-by-session lab notebook (how I thought)
└── queries/
    ├── 01_profile.sql        <- SUMMARIZE: profile all 73 columns first
    ├── 02_payout_by_state.sql<- GROUP BY + SUM (with DECIMAL for exact money)
    ├── 03_severity_by_state.sql <- AVG: severity vs frequency
    └── 04_claims_by_year.sql <- EXTRACT(year): trend over time
```

## What I practiced

`SELECT` · `WHERE` · `GROUP BY` · `SUM` / `AVG` / `COUNT` · `ORDER BY` / `LIMIT` · `EXTRACT` · type casting (`::DECIMAL`) · and the analyst habits behind them: profile before you query, never trust floating point for money, and don't read trends off incomplete years.

## Next

Join these results to FEMA flood-risk data ([flood maps](https://www.fema.gov/flood-maps) / National Risk Index) to test whether the highest-claim states match the highest-*predicted-risk* states.

---
*A self-directed project to build SQL and data-analysis skills. Built with DuckDB; no proprietary data used.*
