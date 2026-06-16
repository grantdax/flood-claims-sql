-- 03_severity_by_state.sql
-- Question: Which states have the most EXPENSIVE claims on average (severity)?
-- Concept: AVG = SUM/COUNT inside each bucket. Strips out volume, shows typical claim size.
-- Contrast with 02 (SUM = total dollars, which rewards big states).

SELECT
    state,
    COUNT(*) AS claim_count,
    ROUND(AVG(amountPaidOnBuildingClaim), 2) AS avg_payout_per_claim
FROM 'FimaNfipClaimsV2.csv'
GROUP BY state
ORDER BY avg_payout_per_claim DESC
LIMIT 10;

-- Nuance 1: AVG here includes $0 claims (denials / contents-only). To measure severity
--   among claims that actually paid for building damage, add: WHERE amountPaidOnBuildingClaim > 0
-- Nuance 2: small-count states (VT, HI, NM ~2-6K claims) give noisy averages. To keep only
--   states with enough volume to trust, add: HAVING COUNT(*) > 10000
