# Project Journal — Flood Claims SQL Explorer

> Lab notebook. One entry per session, written DURING or right after the session, not from memory days later.
> This file becomes: the GitHub README's raw material, my interview talking points, and proof of how I think.

**Entry template (copy for each session):**
```
## Session N — YYYY-MM-DD (X min)
**Goal:**
**What I did:**
**Queries that mattered:** (paste the SQL + one line on what it answers)
**What clicked:**
**What confused me:** (unresolved = carry to next session)
**Quiz score:** (Claude's questions — right/wrong and why)
**Next:**
```

---

## Session 0 — 2026-06-10 (setup & decisions)
**Goal:** Choose the stack and understand *why* before touching data.
**What I did:** Picked the project (rung 1 of 6-ladder). Reviewed install options on duckdb.org.
**Decisions made:**
- DuckDB CLI, v1.5.3 (current), windows-amd64 zip
- Why DuckDB: 2.5M rows breaks Excel (~1.05M row cap); Postgres/MySQL = server overkill for one analyst + one CSV; vs SQLite: DuckDB is *columnar* (built for scanning/aggregating millions of rows, like Snowflake/BigQuery) while SQLite is row-based (built for apps writing records). DuckDB reads CSV directly.
- Why CLI not Python client: one new thing at a time — SQL is the current rung; the same .duckdb file opens from Python at rung 2.
- Why current not LTS: LTS = stability guarantees for production systems; solo learner wants latest fixes.
- Why FEMA NFIP data: real claims, interpretable columns (state, yearOfLoss, amountPaid...), free/legal to publish, ships with a data dictionary. Kaggle Allstate data is anonymized → saved for rung 6 (ML). Never use Allstate internal data at home.
**Open quiz question (answer next session if not in chat):** Why does columnar storage make `SUM(amountPaid) ... GROUP BY state` faster than row storage?
**Next:** Session 1 — install DuckDB, download claims CSV + data dictionary, run first COUNT(*).

---

## Session 1 — 2026-06-16 (profiling, M1 start)
**Goal:** Confirm the data is live, then profile every column before analyzing anything.
**What I did:** Loaded the CSV into DuckDB (read in place, no import) and ran a full-table profile.
**Queries that mattered:**
- `SELECT COUNT(*) FROM 'FimaNfipClaimsV2.csv';` → **2,721,780 rows** ("I'm live" moment).
- `SUMMARIZE SELECT * FROM 'FimaNfipClaimsV2.csv';` → per-column type, min/max, distinct count, null %. **73 columns.**
**What clicked:**
- Profile BEFORE querying. `SUMMARIZE` wraps a normal `SELECT * FROM ...` — that SELECT...FROM is the backbone every other clause bolts onto.
- Null % is the gold: it tells me which columns are usable before I build on them.
**What confused me / data-quality flags caught:**
- `originalConstructionDate` min = year **1068** → garbage data; will need filtering.
- Many columns 70–95% null (e.g. `crsClassificationCode` 94.98%, `lowestFloorElevation` 76.37%) → not usable for analysis.
- Sentinel/placeholder values: `waterDepth` min = -999, `elevationDifference` min = -9989 → these are "no data" codes, not real measurements.
- Good columns (low null): `state` (0%), `dateOfLoss` (0%), `amountPaidOnBuildingClaim` (TBD — check), `policyCount` (0%).
**Quiz score:** (held — quiz paused at my request)
**Next:** M2-ish first real aggregation — claims & total payout by state (GROUP BY + SUM).

---

## Session 2 — 2026-06-16 (first aggregation: payout by state)
**Goal:** Rank states by total building-claim payout, learn GROUP BY.
**Queries that mattered:** (see queries/02_payout_by_state.sql)
- `GROUP BY state` + `SUM(amountPaidOnBuildingClaim)` + `ORDER BY ... DESC LIMIT 10`.
**What clicked:**
- GROUP BY = sort rows into buckets (one per state); aggregates run inside each bucket.
- Rule: any non-aggregated column in SELECT must appear in GROUP BY.
- **Float vs decimal:** two runs of the same SUM gave numbers differing in the 9th decimal. Cause: the column is DOUBLE (floating point), float addition isn't associative, and DuckDB sums in parallel so the add-order changes each run → tiny rounding dust. Fix for money: `SUM(col::DECIMAL(18,2))` (exact) or `ROUND(...,2)`. **Rule: never trust floating point for dollars.**
- Formatting (commas) is presentation, not data: `.thousand_sep ,` for display; `format('{:,.2f}', x)` only at report time (it converts numbers to text).
**Finding (park for M3):** LA has MORE claims than FL (484,979 vs 448,425) but FL paid MORE ($16.66B vs $16.56B) → FL claims are bigger on average. Frequency vs. severity.
**Top 5 by building payout:** FL $16.66B, LA $16.56B, TX $13.40B, NJ $5.38B, NY $4.97B.
**What confused me:** why the totals differed run-to-run → resolved (float non-determinism, above).
**Next:** M3 — average payout per claim by state (severity), and claims-per-year trend.

---

## Session 3 — 2026-06-16 (severity: avg payout per claim)
**Goal:** Measure claim *severity* (avg payout) vs *frequency* (count) by state.
**Queries that mattered:** (see queries/03_severity_by_state.sql) — `AVG(amountPaidOnBuildingClaim)` + GROUP BY state.
**What clicked:**
- AVG = SUM/COUNT per bucket → typical claim size. SUM rewards big states; AVG isolates how expensive each claim is.
- **Finding:** FL is #1 on BOTH total ($16.66B) and average ($50,180/claim). It beat LA on total despite fewer claims because its claims are individually bigger → FL = high frequency AND high severity. LA = high frequency, lower severity ($42,010).
- MS ranks #2 on severity ($44,151) with only 64K claims → few but brutal claims (concentrated catastrophic events).
**What confused me / caution learned:**
- AVG includes $0 claims (denials/contents-only) → understates true severity. Refine with `WHERE amountPaidOnBuildingClaim > 0`.
- Small-count states (VT 3,726; HI 6,250; NM 1,927) give noisy averages. Use `HAVING COUNT(*) > 10000` to keep only trustworthy volumes.
- Claude predicted small states would top the list — data said FL. Lesson: check, don't assume.
**Next:** claims-per-year trend (date functions: EXTRACT/YEAR), then Illinois deep-dive → M4 findings.

---

## Session 4 — 2026-06-16 (trend over time)
**Goal:** See how claims/payouts move over 1977-2026. First date function.
**Queries that mattered:** (see queries/04_claims_by_year.sql) — `EXTRACT(year FROM dateOfLoss)` + GROUP BY year, ORDER BY year.
**What clicked:**
- EXTRACT pulls the year out of a timestamp so you GROUP BY a *derived* value, not a raw column.
- For a trend, ORDER BY the time axis (chronological), not by size.
- **Finding:** flood losses are EVENT-DRIVEN spikes, not a steady climb. Big years = hurricanes: 2005 Katrina, 2008 Ike, 2012 Sandy ($8.3B), 2017 Harvey/Irma ($8.28B), 2024 ($7.7B). A few storm years drive most losses.
**Caution learned (the big time-series trap):**
- Edge years lie. 1977-78 tiny = NFIP program ramp-up, not low floods. 2025-26 drop = INCOMPLETE years (data "as of" May 2026 + filing/payment lag), not declining floods. Never call a trend off the first/last year or two.
**Next:** avg severity per year (is each claim getting costlier?), Illinois deep-dive, then M4 findings.md + README.

---

## Session 5 — 2026-06-16 (M4: findings + visualization)
**Goal:** Turn the queries into a shippable findings doc + interactive charts.
**What I did:**
- Wrote `findings.md`: 3 findings + a data-quality section.
  1. A few coastal states (FL, LA, TX) dominate total losses; FL & LA ~tied at ~$16.6B.
  2. Frequency ≠ severity — LA most claims, but FL costliest per claim ($50,180) and overall.
  3. Losses are event-driven hurricane spikes (Sandy 2012 $8.3B, Harvey/Irma 2017 $8.28B, 2024 $7.7B).
- Built `dashboard.html` — interactive Chart.js dashboard (total by state, freq-vs-severity dual axis, payouts by year). Opens in any browser; goes in the GitHub repo.
**What clicked:** a chart's job is to make ONE finding obvious at a glance; the dual-axis freq-vs-severity chart shows "LA taller bars, FL higher line" instantly.
**Decision:** flood-risk correlation (FEMA National Risk Index JOIN) deferred to a stretch step / Project 2 to avoid scope creep on the 4-week box.
**Next:** write README.md (front door) → push repo to GitHub → show a person at Allstate. Then optional stretch: NRI risk correlation.

---
