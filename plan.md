# Project 1 — Flood Claims SQL Explorer

**Status:** Active (started 2026-06-10)
**Goal:** Answer real insurance-loss questions in SQL against FEMA's NFIP claims data (2M+ records) and ship a 1-page findings memo I can show at Allstate.
**Time box:** 2–3 hrs/wk, ~4 weeks. MATH 140 prep and the two Incompletes always come first — if a week is tight, this is what gives.

## Why (the conversion story)
"I taught myself SQL by analyzing 2 million real insurance claims" is a sentence an Allstate manager remembers. The data is too big for Excel — FEMA itself recommends SQL — so the tool choice is part of the story.

## Setup (session 1, ~1 hr)
1. Install DuckDB (free, single file, no server): https://duckdb.org
2. Download claims CSV: https://www.fema.gov/openfema-data-page/fima-nfip-redacted-claims-v2 (grab the data dictionary too)
3. First query: `SELECT COUNT(*) FROM 'FimaNfipClaims.csv';` — if that returns ~2.5M, you're live.
4. Reference if stuck: https://github.com/mebauer/duckdb-fema-nfip

## Milestones

### M1 — Explore (week 1)
Questions: How many claims? What years? What columns matter (state, yearOfLoss, amountPaidOnBuildingClaim, floodZoneCurrent)?
SQL used: SELECT, WHERE, ORDER BY, LIMIT, COUNT.
Done when: I can describe the dataset in 3 sentences without looking.

### M2 — Aggregate (week 2)
Questions: Total payout by state — who's top 5? Claims per year — trend? Average payout per claim by state?
SQL used: GROUP BY, SUM/AVG, HAVING.
Done when: One query answers "which states drive flood losses?"

### M3 — Sharpen (week 3)
Questions: Is average severity rising over time? Frequency vs. severity: which states have many small claims vs. few huge ones? Illinois deep-dive.
SQL used: subqueries, CASE, window functions (rank states by year).
Done when: I find one result that surprises me.

### M4 — Ship (week 4)
- Write `findings.md`: 3 findings, plain English, one table or chart each (chart can wait for Project 2 — a clean SQL result table is fine).
- Push repo to GitHub: queries + findings + README.
- Show it to my Allstate mentor/manager.
Done when: someone at Allstate has seen it.

## Definition of done
- [ ] Repo on GitHub (queries, findings.md, README)
- [ ] 3 findings in plain English
- [ ] `journal.md` has an entry for every session
- [ ] Shown to one real person at Allstate
- [ ] Log entry + unlock Project 2 (same data, Python lens)

## Working agreement with Claude (confirmed 2026-06-10)
- Coach, don't solve: when stuck, Claude asks what I've tried, hints before answers.
- **Quiz as we go** — every session includes check questions; results logged in `journal.md`.
- **Document live** — one `journal.md` entry per session, written during/right after, not from memory.
