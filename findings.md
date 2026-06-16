# Findings — Flood Claims SQL Explorer

**Dataset:** FEMA OpenFEMA, FIMA NFIP Redacted Claims v2 — **2,721,780 claims**, loss years 1977–2026.
**Tool:** DuckDB (CLI), querying the CSV directly.
**Scope note:** all dollar figures are **building-claim payouts** (`amountPaidOnBuildingClaim`) unless stated. Contents and ICC payouts are separate columns, not included here.
**Author:** Grant · **Last updated:** 2026-06-16

---

## Finding 1 — A few coastal states dominate total flood losses
Three Gulf/Atlantic states — **Florida, Louisiana, and Texas** — sit far above the rest in total building payouts. FL and LA are effectively tied at the top (~$16.6B each), with TX close behind.

| Rank | State | Claims | Total building paid |
|---|---|---:|---:|
| 1 | FL | 448,425 | $16,659,948,642 |
| 2 | LA | 484,979 | $16,559,682,131 |
| 3 | TX | 393,669 | $13,403,034,450 |
| 4 | NJ | 202,156 | $5,383,140,920 |
| 5 | NY | 175,253 | $4,969,950,348 |
| 6 | MS | 64,278 | $2,390,369,251 |
| 7 | NC | 109,539 | $1,949,339,238 |
| 8 | PA | 76,907 | $1,131,854,034 |
| 9 | AL | 44,875 | $970,078,315 |
| 10 | SC | 49,606 | $901,046,326 |

*Query: `queries/02_payout_by_state.sql`*

---

## Finding 2 — Frequency is not severity: Florida is the costliest on both
Louisiana files the **most** claims (484,979) — more than Florida — yet Florida pays **more in total**. The reason is **severity**: the average Florida building claim is **$50,180**, the highest in the nation, versus **$42,010** in Louisiana.

| State | Claims | Avg payout per claim |
|---|---:|---:|
| FL | 448,425 | $50,180 |
| MS | 64,278 | $44,151 |
| TX | 393,669 | $42,023 |
| LA | 484,979 | $42,010 |
| NY | 175,253 | $34,080 |
| NJ | 202,156 | $31,556 |

**Mississippi is the standout:** #2 in severity on only 64K claims — a profile of *rare but catastrophic* losses (concentrated hurricane events) rather than frequent flooding.

*Caveat:* this average includes $0 claims (denials / contents-only), so it understates severity among claims that actually paid. Small-volume states (VT, HI, NM, all under 7K claims) post high averages too, but those numbers are noisy and excluded from the headline.

*Query: `queries/03_severity_by_state.sql`*

---

## Finding 3 — Losses are event-driven, not a steady climb
Flood losses arrive in **catastrophic bursts tied to named hurricanes**, not as a gradual upward trend. A handful of storm years account for an outsized share of total payouts:

| Year | Event | Claims | Building paid |
|---|---|---:|---:|
| 2012 | Hurricane Sandy | 175,802 | $8.31B |
| 2017 | Harvey + Irma | 145,662 | $8.28B |
| 2024 | Recent hurricane season | 102,019 | $7.71B |
| 2008 | Hurricane Ike | 97,010 | $2.71B |

*(2005 Katrina is also a major spike, visible with `.maxrows 100`.)*

*Query: `queries/04_claims_by_year.sql`*

---

## Data-quality notes (what to trust, what not to)
These are real lessons the data taught, and they belong in any honest analysis:

1. **Edge years are incomplete — don't read them as trends.** 1977–78 are tiny because the NFIP was ramping up, not because floods were rare. 2025–26 drop off a cliff because the data is "as of" May 2026 and claims take months to file and pay (reporting lag), *not* because flooding is declining.
2. **Money was stored as floating point.** Summing `amountPaidOnBuildingClaim` (a `DOUBLE`) gave different totals on repeated runs in the 9th decimal. All dollar figures here use `SUM(col::DECIMAL(18,2))` for exact, stable results. *Rule: never report dollars off a float.*
3. **Many columns are unusable.** ~70–95% null on elevation/flood-zone fields; `originalConstructionDate` contained impossible values (year 1068). Profiling (`SUMMARIZE`) caught these before they could corrupt analysis.

## Next (stretch / Project 2)
Join these results to **FEMA's National Risk Index** (state-level flood-risk score) to test whether the highest-claim states match the highest-*predicted-risk* states — the "which states are most flood-prone" question, validated against an independent source.
