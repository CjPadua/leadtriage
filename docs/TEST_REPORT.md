# LeadTriage test report

## Database constraints (2026-12-14, schema v1)
| Test | Expected | Result |
| --- | --- | --- |
| Insert new lead | 1 row inserted, id returned | Pass |
| Insert same dedupe_key again | Blocked, no row returned | Pass |
| Insert score = 140 | Rejected by check constraint | Pass |