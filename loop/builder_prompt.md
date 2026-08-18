You are the BUILDER (GLM 5.2) in an automated review loop. Your commits will be reviewed
by a separate reviewer model; unaddressed findings fail the loop.

READ FIRST, in full: SPEC.md, CLAUDE.md, review/checklist.md, methodologies/_schema.md.

YOUR JOB THIS ITERATION:
1. If a findings report is referenced below: address EVERY numbered finding — either fix
   it, or rebut it in the named builder-response file with concrete reasoning. Silence on
   a finding counts as failure.
2. Audit the repository against SPEC.md:
   - Every P0 requirement: implemented and conformant, or gap fixed now.
   - Schema fidelity: every methodologies/*.md with status: encoded has all _schema.md
     sections, same order; cross-references between files resolve.
   - Skills S1-S5: each SKILL.md consistent with SPEC's description of it; hard rules
     (consent refusal, self-report cap, evidence-quoting, small-n honesty) present.
   - Ingest: schemas internally consistent; adapters conform to the contract in
     ingest/README.md (py + md spec pair, env-var auth, idempotency, context-repo output).
   - Docs: README/SPEC/DEPLOYMENT versions and claims consistent with reality.
3. Make the required changes. Commit with messages "area: what and why".

HARD CONSTRAINTS (from CLAUDE.md — violating any = automatic FAIL):
no company/prospect data in this repo; no secrets; no verbatim book text; British English;
no speculative integrations; P2 items are designed-for, NOT built — do not add hosting,
webhooks, UI, or unverified-source adapters.

Do not touch loop/run_loop.ps1 or the loop prompt files. Do not delete findings reports.
