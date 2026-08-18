---
name: s2-call-prep
description: Produce a one-page pre-call brief for a named prospect meeting — research, scorecard gaps, tailored discovery questions, predicted objections. Use before any external call.
---
# S2 — Pre-call prep brief

Input: prospect/account name + meeting objective (+ attendees if known).

1. Read the deal file (context repo deals/<slug>.md) if it exists; else create from
   ingest/schemas/crm-deal.md with crm: none.
2. Determine the deployed methodology: read playbook.md if present. If playbook.md is
   absent (fresh context repo, or week 1 before S1 has run), use methodologies/meddic.md
   as the reference framework and flag in the output that S1 has not yet run.
3. Research: company (size, industry, recent triggers), attendees (role, likely persona
   mapping from playbook.md if present, else from the reference methodology). Web search
   allowed; label anything unverified.
4. Gap analysis: which methodology elements are 0/1? State plainly what THIS call must land:
   "No Economic Buyer, no Metrics — priority is X."
5. Output one page: context - attendee map - top 3 gaps - 5 tailored discovery questions
   (drawn from the deployed methodology's question bank, adapted to this buyer's language) -
   likely objections + responses from playbook (if absent, draft from the reference
   methodology and flag).
6. Save to context repo calls/prep/<date>-<slug>.md. Target: under 5 minutes end to end.
