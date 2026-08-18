---
name: s4-pipeline-review
description: Weekly pipeline health review across all deal files — methodology coverage, stalled-deal diagnosis, stage conversion, and the week's three priorities. Run before the weekly founder/leadership session.
---
# S4 — Weekly pipeline review

Input: all files in the context repo's deals/ plus playbook.md (for stage gates).

1. Build the pipeline table: deal, stage, amount, close date, days-in-stage, methodology
   score (/12 or /16), elements at 0.
2. Gate audit: for each deal, does it meet the stage gate for its CURRENT stage? List
   violations plainly — "in Proposal without a tested Champion".
3. Stall diagnosis: deals with no scorecard change in 14+ days — name the missing element
   most likely causing the stall (use the methodology's failure patterns) and the play to
   unblock it (Development plays section).
4. Forecast honesty: flag any current-quarter deal with P≤1 (if MEDDPICC deployed) or E≤1
   as slip/risk regardless of stage.
5. Conversion snapshot: stage-to-stage movement since last review; note trend only (S5
   owns interpretation).
6. Output: one page — pipeline table, top 3 risks with plays, top 3 priorities for the
   week, and one thing to raise in the founder session.
7. Save to context repo reviews/<yyyy-ww>.md.

Rules: never soften a gate violation; the report's value is that it says what a sales
leader would say. No new scores here — S4 reads, S3 writes.
