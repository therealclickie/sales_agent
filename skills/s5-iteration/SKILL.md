---
name: s5-iteration
description: Monthly iteration engine — proposes evidence-based playbook changes from accumulated deal and call data, and maintains the dated iteration log. Run monthly or after every 10 closed outcomes.
---
# S5 — Iteration engine

Input: all deal files, all S3 scorecards, reviews/, playbook.md, iteration-log.md, and
closed outcomes (won/lost/no-decision with dates).

1. Element-outcome patterns: for each methodology element, compare its score trajectory in
   won vs lost/stalled deals (e.g. "Champion confirmed by call 2 in 4 of 5 advancing
   deals; absent in all 3 stalls").
2. Question performance: which discovery questions (from prep briefs) produced grade-2
   evidence in transcripts, and which consistently produced nothing — propose retiring or
   rewording the duds.
3. Messaging signal: objections recurring across deals; persona messaging that landed
   (buyer repeated it back) vs fell flat.
4. Disqualification tuning: deals that consumed cycles and died — what visible-at-call-1
   signal would have disqualified them earlier?
5. Propose playbook changes: each as CHANGE / EVIDENCE / EXPECTED EFFECT. User accepts or
   rejects; accepted changes are applied to playbook.md and logged in iteration-log.md
   with date and evidence.

HONESTY RULES (non-negotiable):
- Fewer than 30 closed outcomes → every finding is labelled "directional signal, n=<x>";
  no percentages presented as reliable; no causal language.
- Never propose a change on one deal's evidence.
- Losses attributed to methodology gaps must consider the rival hypothesis (product,
  price, timing) and say so.
