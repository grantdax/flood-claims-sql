-- 01_profile.sql
-- Question: What's in this dataset? How big, what columns, what's usable?
-- Run before any analysis. Profiling a dataset you didn't build is step one.

-- How many rows?  -> 2,721,780
SELECT COUNT(*) FROM 'FimaNfipClaimsV2.csv';

-- Profile all 73 columns: type, min/max, distinct count, null %
-- SUMMARIZE wraps a normal SELECT ... FROM (the backbone of every query).
SUMMARIZE SELECT * FROM 'FimaNfipClaimsV2.csv';
