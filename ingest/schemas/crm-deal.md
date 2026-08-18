# Normalised CRM deal schema
Adapters emit one file per opportunity into the context repo at deals/<slug>.md.
---
deal_id: <crm id>
crm: hubspot | salesforce | none
account: <company>
stage: <pipeline stage>
amount: <value + currency>
close_date: <yyyy-mm-dd>
owner: <rep>
last_synced: <iso datetime>
---
## Methodology scorecard
| Element | Score (0-2) | Evidence (quote + call ref) | Updated |
(populated by S3, one row per element of the deployed methodology)

## History
Dated log lines, newest first: calls held, stage moves, score changes.

## Next actions
- [ ] <action> — owner, due date
