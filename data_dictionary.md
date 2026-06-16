# Data Dictionary — columns I actually use

> Not all 73 columns — just the ones this project relies on, plus quirks worth remembering.
> Source: FEMA OpenFEMA FIMA NFIP Redacted Claims v2. Official dictionary lives on the FEMA dataset page.

## Columns in play
| Column | Type | Null % | Notes |
|---|---|---|---|
| `state` | VARCHAR | 0.00 | 2-letter code. Clean — the spine of the geographic analysis. |
| `dateOfLoss` | TIMESTAMP | 0.00 | Date of the flood loss. Use for "claims over time." Min ~1977. |
| `amountPaidOnBuildingClaim` | DOUBLE | check | Dollars paid for building damage. Core payout metric. |
| `amountPaidOnContentsClaim` | DOUBLE | check | Dollars paid for contents (belongings). |
| `policyCount` | BIGINT | 0.00 | Clean. |
| `floodZoneCurrent` | VARCHAR | 71.57 | High null — usable only on the subset that has it. |
| `reportedZipCode` | VARCHAR | 2.05 | Kept as text (leading zeros matter). |
| `countyCode` | VARCHAR | 2.29 | FIPS county code, text. |

## Data-quality flags (caught during profiling, Session 1)
- **`originalConstructionDate` min = year 1068** → garbage/placeholder. Filter out impossible dates before using.
- **Sentinel "no data" codes, not real values:** `waterDepth` = -999, `elevationDifference` = -9989, `baseFloodElevation` = -9999, `lowestAdjacentGrade` = -99999.9. Exclude these before averaging.
- **Mostly-empty columns (>70% null), avoid as analysis basis:** `crsClassificationCode` (94.98%), `lowestFloorElevation` (76.37%), `baseFloodElevation` (75.70%), `elevationDifference` (72.99%), `floodZoneCurrent` (71.57%).

## Rules
- Before trusting any column: check its null % and its min/max for sentinel values. A column being present is not the same as it being usable.
- **Money columns are `DOUBLE` (floating point).** For any dollar total, sum as exact decimal: `SUM(col::DECIMAL(18,2))`. Plain `SUM` on a DOUBLE wobbles in the last digits run-to-run (float isn't associative + parallel summation). Never report dollars straight off a float.
- **Formatting is presentation, not data.** Use `.thousand_sep ,` (CLI display) while working; only use `format('{:,.2f}', x)` at report time — it converts numbers to text, which can't be summed or sorted.

## The three "amountPaid" columns
- `amountPaidOnBuildingClaim` — structure damage only.
- `amountPaidOnContentsClaim` — belongings/contents.
- `amountPaidOnIncreasedCostOfComplianceClaim` — ICC (code-upgrade) payments.
- For *total* payout, add them. Decide which you mean before reporting a number.
