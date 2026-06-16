-- 04_claims_by_year.sql
-- Question: How do flood claims and payouts trend over time?
-- Concept: EXTRACT(year FROM dateOfLoss) derives a year from a timestamp, then GROUP BY it.
--          ORDER BY the year (chronological) because it's a trend, not a ranking.

SELECT
    EXTRACT(year FROM dateOfLoss) AS loss_year,
    COUNT(*) AS claim_count,
    ROUND(SUM(amountPaidOnBuildingClaim), 0) AS total_paid
FROM 'FimaNfipClaimsV2.csv'
GROUP BY loss_year
ORDER BY loss_year;

-- READING IT:
-- Trend is event-driven, not steady: spikes = hurricane years
--   2005 Katrina, 2008 Ike, 2012 Sandy, 2017 Harvey/Irma, 2024 season.
-- Edge-year cautions (do NOT report as real declines/lows):
--   1977-78: NFIP program ramp-up, incomplete coverage, not low flood activity.
--   2025-26: incomplete years (data "as of" May 2026 + claim filing/payment lag).
-- Tip: `.maxrows 100` in the CLI to see all 50 years without truncation.
