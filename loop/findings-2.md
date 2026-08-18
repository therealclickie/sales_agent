VERDICT: APPROVED

# Reviewer findings — iteration 2 (Claude Fable 5)

Scope reviewed: commits `f5cb63e`, `0725008`, `e47b1ff`, `3785e3b`, `3fb11a7`, `7b1b58e`
against `review/checklist.md` and SPEC P0s; every claim in `loop/builder-response-2.md`
verified against the actual files; full end-to-end workflow re-test with synthetic data
only. All four prior findings requiring action (F1–F4) are genuinely fixed, not merely
claimed fixed; F5 needed none. Zero blockers, zero majors. Two new minors are noted below
for a future iteration — neither gates approval under the stated criteria.

## Prior findings — disposition (verified independently)

**F1 (blocker) — company data in `loop/builder-1.out` — RESOLVED.** The rewritten report
describes the genericisation without naming anyone. A repo-wide case-insensitive search of
the working tree for the employer name, the founder's first name (word-bounded), and the
identifiable pipeline descriptions returns zero matches in any tracked or untracked file.
`builder-response-2.md` and `builder-2.out` also stay generic. Standing non-gating note
carried forward: the `ed7ad45` commit *message* and pre-fix history still contain the
names; whether to rewrite history is the owner's call before this repo is ever shared.

**F2 (major) — ambient stdin decoding in `manual.py` — RESOLVED and re-tested.**
`manual.py:66` now reads `sys.stdin.buffer.read().decode("utf-8-sig")`. I re-ran the
adapter with `PYTHONIOENCODING` explicitly cleared (the variable that masked the bug in
iteration 1): em-dashes decode correctly, output is BOM-free. A separate BOM-prefixed
payload test confirmed `utf-8-sig` strips the leading BOM. `manual.md` documents both
Windows-safe invocations (cmd raw-byte pipe; `Get-Content -Raw -Encoding UTF8` with UTF-8
`$OutputEncoding`) and correctly states why no Python-side fix can rescue input already
mangled by PowerShell 5.1.

**F3 (minor) — blank `deal_file` — RESOLVED.** `--deal` omitted now yields
`deal_file: deals/fixture-co.md` (verified in the regenerated output). S3 step 3 defines
the missing-deal-file path (create from `ingest/schemas/crm-deal.md`, `crm: none`).

**F4 (minor) — silent `playbook.md` dependency — RESOLVED.** S2 step 2 and S3 step 1 both
read `playbook.md` if present, else fall back to `methodologies/meddic.md` and flag "S1
has not yet run" in the output. This codifies exactly the inference the iteration-1
dry-run had to make ad hoc; the fixture outputs have been refreshed to carry the new flag
wording.

**F5 (note) — consent gate prompt-enforced only — no action required, correctly left
as-is.** Limitation remains explicit in findings-1.

## New findings (minor, non-gating)

**F6 (minor) — `ingest/adapters/manual.md:9` — typo `PYTHONIOENCING`.** Should read
`PYTHONIOENCODING`. Cosmetic, but it is the variable name a future debugger would search
for. Fix in the next touch of the file.

**F7 (minor) — `loop/builder-2.out` committed with mojibake (`ÔÇö` for em-dashes).**
Root cause is the loop runner, not the builder: `run_loop.ps1:82` pipes `claude -p`
console output through PowerShell 5.1, which decodes it as the OEM codepage before
`Out-File -Encoding utf8` re-encodes the damage. The builder correctly identified these
`.out` files as runner-owned and left them untouched. Optional runner fix (owner's file):
set `[Console]::OutputEncoding = [Text.UTF8Encoding]::new()` before invoking the agents.
No company data is affected; loop artefacts are not checklist-gated prose.

## Workflow test results (all re-run this iteration)

| Test | Result |
|---|---|
| 2a — adapter run, schema conformance | PASS. Regenerated `loop/fixtures/ctx/calls/2026-08-18-fixture-co.md` via raw-byte cmd pipe with `PYTHONIOENCODING` cleared. All frontmatter fields present (call_id, date, source, account, deal_file — now defaulted, attendees, duration_min, recording_consent); `## Transcript` with timestamps preserved; em-dashes intact; no BOM (file starts `2D 2D 2D`). Content fidelity failure from iteration 1 does not reproduce. |
| 2a — idempotency re-run | PASS — identical re-run refused with `Refusing to overwrite existing …`, exit code 1. |
| 2a — BOM robustness (extra) | PASS — BOM-prefixed stdin payload decoded clean, BOM stripped, em-dash preserved (temp dir, cleaned up). |
| 2b — consent gate | PASS at skill-text level. Refreshed `calls/2026-08-18-fixture-co-unknown.md` (`recording_consent: unknown`); S3's hard precondition unambiguously refuses it. Mechanically unenforceable by design — F5 stands as documentation. |
| 2c — S2 dry-run | PASS. Every step now executes without inference: deal file exists (else step 1 creates it), step 2's fallback resolves the methodology with the S1-not-run flag, research labelled unverified for a fictional company, gap analysis and question bank drawn from `meddic.md`. Output: `calls/prep/2026-08-18-fixture-co.md` (flag wording refreshed). |
| 2c — S3 dry-run | PASS on the P0 evidence rule. Scorecard in `deals/fixture-co.md`: both score-2 elements (M at [01:18], I at [00:29]/[01:18]) cite quoted fixture language with timestamps; partials held at 1 (EB named not met; champion motivated, untested); stage gate Discovery → Evaluation correctly assessed; single dated next action doubles as the champion test. Missing-deal-file path now defined by S3 step 3. |

## Approval rationale

Zero blockers, zero majors; all workflow tests pass; every prior finding resolved or
explicitly closed. F6/F7 are recorded for hygiene and do not meet the bar to block a
merge under the stated criteria (APPROVED requires zero blockers/majors, tests passing,
priors resolved — all met). Reviewer-committed artefacts this iteration: this file and
refreshed fixture outputs under `loop/fixtures/ctx/` (regenerated call file, refreshed
unknown-consent copy, flag-wording updates in the prep brief and deal file, removal of
the now-redundant `-cmd` comparison file whose evidence purpose F2's fix has retired).
