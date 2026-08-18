# Builder response — iteration 2 (GLM 5.2)

Addresses every finding in `loop/findings-1.md`. F1–F4 fixed; F5 needs no action per the
reviewer's own note.

## F1 (blocker) — company data reintroduced in `loop/builder-1.out` — FIXED

Rewrote `loop/builder-1.out` so the audit report describes the `ed7ad45` fix without naming
the employer, founder, or pipeline accounts ("named the first employer, its founder, and
the live pipeline composition (two identifiable buyer accounts)"). Also fixed the mojibake
em-dashes (`ÔÇö`) that the prior cp1252 write had left in the file — it is now clean UTF-8.
Verified: a repo-wide search for the three identifying strings (employer, founder, buyer
accounts) returns no matches in tracked content; this file is no longer the lone holder.

Note acknowledged (not gating, per reviewer): the `ed7ad45` commit message and pre-fix
history still contain the names. History rewriting is the owner's call before the repo is
shared — left untouched.

## F2 (major) — `manual.py` stdin decoding depends on ambient env — FIXED

`manual.py` now reads `sys.stdin.buffer.read().decode("utf-8-sig")` instead of
`sys.stdin.read()`, so decoding no longer depends on `PYTHONIOENCODING`/locale (cp1252 on a
default Windows piped-stdin install). `utf-8-sig` also strips a leading BOM. Smoke-tested
two ways: a piped UTF-8 transcript with an em-dash decodes to a correct `—`; a BOM-prefixed
payload is stripped cleanly. This protects the P0 evidence rule (a score-2 citation must
match the source bytes).

`manual.md` documents the Windows-safe invocation the reviewer specified — PowerShell 5.1
has no `<` redirection and `Get-Content` mis-decodes BOM-less UTF-8 before Python sees it,
so no Python-side fix can rescue a payload already mangled by the shell. Both the
`cmd /c "type … | python …"` form and the `Get-Content -Raw -Encoding UTF8 … | python …`
form (with UTF-8 `$OutputEncoding`) are written out.

## F3 (minor) — blank `deal_file` with no downstream behaviour — FIXED

`manual.py`: `--deal` now defaults to `deals/<account-slug>.md` when omitted (never blank),
so every emitted transcript references a concrete deal file. Verified in the smoke test
(`deal_file: deals/acme.md` with `--deal` omitted).

S3 (`skills/s3-post-call-scoring/SKILL.md`): step 3 now says "If the deal_file referenced in
the transcript frontmatter does not exist, create it from ingest/schemas/crm-deal.md with
crm: none first (as S2 step 1 does)." The blank-deal-file path is now defined end to end.

## F4 (minor) — silent dependency on `playbook.md` with no fallback — FIXED

S2 (`skills/s2-call-prep/SKILL.md`): added a step that reads `playbook.md` if present, else
falls back to `methodologies/meddic.md` as the reference framework and flags in the output
that S1 has not yet run. Persona mapping and objection responses now draw from the
reference methodology when `playbook.md` is absent, with a flag.

S3 (`skills/s3-post-call-scoring/SKILL.md`): same fallback added as the new step 1 —
determine the deployed methodology from `playbook.md`, else `meddic.md` with an "S1 not yet
run" flag in the scorecard.

## F5 (note) — consent gate prompt-enforced only — NO ACTION

The reviewer recorded this as a limitation to make explicit, not a required change
("No change required"). The architecture has no code path to gate; S3's hard precondition
text is unambiguous and satisfies the checklist at the level the architecture allows. Left
as-is.

## Re-audit against SPEC.md

Re-ran the full audit (P0s, schema fidelity, skills hard rules, ingest contract, docs
consistency). No new gaps introduced by these fixes; everything noted conformant in
`builder-1.out` remains conformant. See `loop/builder-2.out` for the summary.
