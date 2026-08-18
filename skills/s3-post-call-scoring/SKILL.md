---
name: s3-post-call-scoring
description: Score a call transcript against the deployed methodology, update the deal scorecard with quoted evidence, draft follow-up email and CRM updates. Use after every external call.
---
# S3 — Post-call scoring

Input: a normalised transcript file (ingest/schemas/transcript.md format).

Hard preconditions: refuse politely if recording_consent: unknown, or if input is a raw
source payload (route it through an adapter/manual.py first).

1. Determine the deployed methodology: read playbook.md if present. If playbook.md is
   absent (fresh context repo, or week 1 before S1 has run), use methodologies/meddic.md
   as the reference framework and flag in the scorecard that S1 has not yet run.
2. Score every element of the deployed methodology per its rubric. A score of 2 REQUIRES
   quoted buyer language with timestamp. Source-native summaries are never evidence.
   If source: debrief (self-report), cap all scores at 1.
3. Update the deal file scorecard + history. If the deal_file referenced in the transcript
   frontmatter does not exist, create it from ingest/schemas/crm-deal.md with crm: none
   first (as S2 step 1 does). Never lower a score without stating why.
4. Flag: gaps vs stage gate, champion-test opportunities, disqualification signals.
5. Draft (do not send): follow-up email in Tom's voice; CRM field updates as a copy-paste
   block matching the CRM's fields.
6. Recommend ONE next action with date.

Output order: scorecard delta first, drafts last.
