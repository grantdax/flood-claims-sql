-- 02_payout_by_state.sql
-- Question: Which states have the largest total building-claim payouts?
-- Concepts: GROUP BY (bucket rows by state), SUM/COUNT (aggregate inside each bucket),
--           ORDER BY ... DESC + LIMIT (rank, keep top 10).

-- Report-ready version: cast to DECIMAL so the dollar total is exact (no float drift).
SELECT
    state,
    COUNT(*) AS claim_count,
    SUM(amountPaidOnBuildingClaim::DECIMAL(18,2)) AS total_building_paid
FROM 'FimaNfipClaimsV2.csv'
GROUP BY state
ORDER BY total_building_paid DESC
LIMIT 10;

-- Note on display: run `.thousand_sep ,` in the DuckDB CLI to show 16,659,948,642.31.
-- That is display-only; it does not change the stored values.

-- WHY DECIMAL: amountPaidOnBuildingClaim is a DOUBLE (floating point). Float addition
-- isn't associative and DuckDB sums in parallel, so repeated runs differ in the last
-- digits. ::DECIMAL(18,2) sums exact fixed-point dollars -> stable, correct totals.
