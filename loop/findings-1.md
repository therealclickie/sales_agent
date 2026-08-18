VERDICT: CHANGES_REQUIRED

# Reviewer findings — iteration 1 (Claude Fable 5)

Scope reviewed: commits `ed7ad45`, `901466d`, `6b132d8` against `review/checklist.md` and
SPEC P0s; full end-to-end workflow test with synthetic data only. No builder-response file
exists yet (first iteration), so no rebuttals to evaluate.

The two substantive fixes are good: the genericisation diff (`ed7ad45`) is thorough and
verified clean across all tracked content files, and the `duration_min` addition
(`901466d`) closes the schema gap correctly. The blocker below is self-inflicted by the
builder's own report file.

## Findings

**F1 (blocker) — `loop/builder-1.out:10` — reintroduces the company data it just removed.**
The builder's committed audit report states, in plain text, the real employer's name, the
founder's first name, and the live pipeline composition — the exact strings `ed7ad45` was
written to remove. A repo-wide search shows this file is now the only place they appear in
the tree. CLAUDE.md hard rule 1 says the reviewer must FAIL any diff that introduces them;
commit `6b132d8` is such a diff. Required fix: rewrite `builder-1.out` (or amend-and-replace
it) describing the fix without naming names — e.g. "named the first employer, its founder,
and two identifiable pipeline accounts". Note for the owner (not gating this merge): the
commit message of `ed7ad45` and the pre-fix history still contain the names; whether to
rewrite history on this private repo is Tom's call and should be decided before the repo is
ever shared or made public.

**F2 (major) — `ingest/adapters/manual.py:55` — stdin decoding is left to ambient
environment; silently corrupts transcripts on Windows.** `sys.stdin.read()` uses whatever
encoding the environment dictates. Demonstrated during the workflow test: the prescribed
command run in PowerShell (the default shell on this machine) produced
`loop/fixtures/ctx/calls/2026-08-18-fixture-co.md` with mojibake (`â€”` for em-dashes, a
stray BOM before the first utterance); the identical command through a raw-byte `cmd` pipe
produced clean output (`...-fixture-co-cmd.md`, kept as comparison evidence). It only
decoded correctly at all because this machine happens to export
`PYTHONIOENCODING=utf-8:surrogateescape` — set by tooling, not by anything in this repo
(Python 3.12.10, `utf8_mode: 0`; on a default Windows install piped stdin is cp1252).
Corrupted quotes break the P0 evidence rule: a score-2 citation must match the source
transcript. Required fix: (a) in `manual.py`, decode explicitly — read
`sys.stdin.buffer` and decode `utf-8-sig` (or `sys.stdin.reconfigure`) so the adapter does
not depend on ambient env; (b) in `manual.md`, document a Windows-safe invocation, because
no Python-side fix can survive PowerShell 5.1's `Get-Content` mis-decoding a BOM-less
UTF-8 file *before* Python sees it (PowerShell 5.1 also has no `<` redirection): either
`cmd /c "type file.txt | python ..."` or `Get-Content -Raw -Encoding UTF8 file.txt |
python ...` with UTF-8 `$OutputEncoding`.

**F3 (minor) — `ingest/adapters/manual.py:51` — blank `deal_file` with no defined
downstream behaviour.** With `--deal` omitted the adapter emits `deal_file: ` (empty, no
fill-in comment, unlike `attendees`/`duration_min`), while the schema shows
`deals/<slug>.md` and S3 step 2 requires updating that deal file. Neither the adapter nor
S3 says what happens when it is blank. Required fix: default `--deal` to
`deals/<account-slug>.md` (or emit a `# fill in` comment), and add one line to S3: if the
deal file does not exist, create it from `ingest/schemas/crm-deal.md` (as S2 step 1
already does).

**F4 (minor) — `skills/s2-call-prep/SKILL.md`, `skills/s3-post-call-scoring/SKILL.md` —
"the deployed methodology" and `playbook.md` are silent dependencies with no fallback.**
Both skills assume a context repo where S1 has already produced `playbook.md` (persona
mapping, objection responses, which methodology is deployed). Against a fresh context repo
— exactly the dry-run condition, and also week-1 reality before S1 runs — the agent must
guess. I chose MEDDIC as the reference implementation to complete the dry-run, but that is
an inference the skill text should make explicit. Required fix: one line in each skill:
"if `playbook.md` is absent, use `methodologies/meddic.md` as the reference framework and
flag in the output that S1 has not yet run."

**F5 (minor, note) — consent gate is prompt-enforced only.** S3's refusal on
`recording_consent: unknown` exists solely as skill text ("Hard preconditions: refuse
politely…"). The text is unambiguous and the checklist item is satisfied at the level the
architecture allows (skills are agent-executed markdown; there is no code path to gate).
Recorded here so the limitation is explicit: enforcement depends on the agent honouring
the precondition. No change required; optionally S3 step 0 could require quoting the
consent line from the frontmatter before scoring, which makes silent skips harder.

## Workflow test results

| Test | Result |
|---|---|
| 2a — adapter run, schema conformance | PASS structurally (all frontmatter fields present: call_id, date, source, account, deal_file, attendees, duration_min, recording_consent; `## Transcript` section with timestamps preserved). Content fidelity FAIL under the prescribed PowerShell invocation — see F2. Clean under cmd pipe. |
| 2a — idempotency re-run | PASS — refused with `Refusing to overwrite existing …` and exit code 1. |
| 2b — consent gate | PASS at skill-text level: unknown-consent copy created (`calls/2026-08-18-fixture-co-unknown.md`); S3's hard precondition unambiguously refuses it. Mechanically unenforceable by design — see F5. |
| 2c — S2 dry-run | EXECUTES with gaps. Deal-file creation from `crm-deal.md` works; research step is a no-op for a fictional company (correctly labelled); persona mapping and objection responses blocked by missing `playbook.md` — see F4. Output: `loop/fixtures/ctx/calls/prep/2026-08-18-fixture-co.md`. |
| 2c — S3 dry-run | PASS on the P0 evidence rule: scorecard produced (`loop/fixtures/ctx/deals/fixture-co.md`), both score-2 elements (M, I) cite quoted fixture language with timestamps; partial elements correctly held at 1 (EB named but not met; champion motivated but untested). Stage-gate check, champion-test flag, and single next action all executable. Deployed-methodology ambiguity noted in F4. |

## Prior findings

None — first reviewer iteration. F1–F4 must be resolved (or rebutted) before APPROVED;
F5 needs no action.
