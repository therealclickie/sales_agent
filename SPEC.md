# SPEC — Sales Copilot v0

**Owner:** Tom Dickie · **Status:** In build · **Version:** 0.3 — August 2026
(v0.1 was the pre-repo draft; v0.2 incorporates the architecture decisions now reflected in this repo.)

---

## Problem statement

Tom is stepping into a founding-salesperson role (first deployment: a single company —
tracked in its own context repo, never named here), taking over
founder-led sales with no existing playbook, methodology, or enablement. He needs to ramp to
expert-level enterprise execution without a sales leader over his shoulder, and to prove or
disprove the thesis that an AI agent can encode and iterate a sales methodology well enough
to replace early-stage sales leadership. v0 is a single-user tool: it serves Tom, generates
the company playbook, and produces the evidence base for any future product or partner
conversation. The engine is deliberately company-agnostic so it travels between roles.

## Goals

1. A written, methodology-grounded GTM playbook exists within week 1 of access to
   product/pricing/ICP information — versioned in the context repo, not in Tom's head.
2. Every external call gets a prep brief and a post-call scorecard — 100% coverage from week 2.
3. Measurable ramp compression — stage-conversion and methodology-coverage data by day 90
   that could not be produced manually.
4. A defensible iteration log — every playbook change dated, reasoned, and tied to observed data.
5. Evidence for the partner conversation — a before/after story with real numbers by ~month 6.

## Non-goals (v0)

- Not a product: no UI, no multi-tenant, no hosted services. Markdown + Claude Code skills.
- No live in-call coaching — prep + post-call review captures most of the value.
- No automated CRM writes — the agent drafts updates; Tom approves and pastes.
- No cross-company benchmarking — one company's data; the data-network thesis stays parked.
- No methodology invention — deploy and blend established frameworks only.

## Architecture

### Two-repo split (ownership boundary)

| Repo | Contents | Ownership |
|---|---|---|
| `sales-copilot` (this repo) | Methodology library, skills, schemas, adapters, review gate | Tom — pre-existing personal IP, universal |
| `sales-copilot-context-<company>` | Playbook, deal files, transcripts, CRM extracts, iteration log | Employer-confidential; stays behind on exit |

Skills read both repos (context repo cloned as a sibling directory). Nothing in the engine
repo may reference company data; `review/checklist.md` enforces this on every merge.

### Three layers

1. **Methodology library** (`methodologies/`) — each framework encoded in the common schema
   (`_schema.md`): qualification fields with evidence standards, discovery question banks,
   stage gates, scoring rubrics, failure patterns, blend notes. MEDDIC is the reference
   implementation; MEDDPICC, SPIN and Challenger encoded.
2. **Company context** (context repo) — `company.md`, `icp.md`, `playbook.md` (the deployed
   output, versioned), `deals/<slug>.md`, `calls/`, `iteration-log.md`.
3. **Workflows** (`skills/`) — S1 intake & playbook generation, S2 pre-call prep, S3
   post-call scoring, S4 weekly pipeline review, S5 monthly iteration engine.

### Ingest: adapters, not endpoints

v0 hosts nothing. Pull/receive adapters normalise every source — Otter, Read AI, CRM,
manual paste, voice-note debrief — into `ingest/schemas/transcript.md` and
`ingest/schemas/crm-deal.md`. Skills only ever read normalised schemas, so sources are
swappable and the agent stays laptop-resident and portable. Adapters are built only after a
source's real access mechanism is verified (documented per adapter). Build order:
`manual.py` (done, tested) → the CRM the first company actually runs → the call recorder
actually on its calls.

### Build loop

Builder: GLM 5.2 generates code and first-draft content per `CLAUDE.md` conventions.
Reviewer: Claude (Fable 5) gates every diff against `review/checklist.md` — PASS/FAIL with
itemised reasons. Key gates: no company data in engine repo, schema fidelity, no verbatim
book text, evidence-based scoring, no speculative integrations, secrets from env only.

## Requirements

**P0 (can't call it working without)**
- MEDDIC + MEDDPICC fully encoded; one contrast framework (SPIN or Challenger)
- S1–S3 operational; S3 runs on every call from a normalised transcript
- Deal files as single source of truth; playbook versioned with dated changelog
- Every "confirmed" (score 2) element cites quoted transcript language with timestamp
- S3 refuses to score when `recording_consent: unknown`; self-report debriefs cap at score 1

**P1 (fast follow)**
- S4 + S5; voice-note debrief ingest; accumulating objection library

**P2 (design for, don't build)**
- Otter/Read adapters once access is verified; CRM read then write-back
- Second user (the multi-user test if a partner joins)
- Cross-deal pattern library structured so a future cross-company version inherits the schema

## Success metrics

- **Coverage:** % of calls with prep brief + scorecard — 100% from week 2
- **Qualification depth:** avg elements confirmed by end of call 2 — baseline month 1, +50% by month 3
- **Cycle discipline:** % of pipeline meeting its stage gate — >80% by day 90
- **Conversion:** stage-to-stage trend across two quarters
- **Story metric:** a dated iteration log where data changed the playbook and conversion moved — yes/no by month 6

## Build plan

- **Week 0 (pre-offer, in progress):** repo scaffolded ✓; MEDDIC, MEDDPICC, SPIN and
  Challenger encoded ✓; `manual.py` built and tested ✓; library distillations drafted
  (owner to verify against sources). Next: verify library distillations against the books;
  capture `library/tom.md` via voice-note interviews.
- **Week 1 (on company access):** run S1 with real inputs; pressure-test the playbook with
  the founder.
- **Week 2:** S2 + S3 live on real calls via `manual.py`.
- **Weeks 3–6:** daily use; friction fixes; S4; first CRM adapter (read-only).
- **Month 2–3:** S5 first iteration cycle. Decision point: is the loop producing insight a
  good salesperson wouldn't have had anyway? That answer is the product-viability answer.

## Open questions

- Which CRM does the first company run? (Adapter path + CRM-draft formatting.)
- Otter, Read AI, or nothing on their calls today? (Transcript vs debrief as S3's day-1 input.)
- Enough buyer complexity for MEDDIC, or lighter frame (BANT+) with MEDDIC held for
  enterprise deals? (S1 must justify, not assume.)
- Recording consent practice — confirm per jurisdiction before S3 depends on transcripts
  (AU consent rules vary by state; interstate selling means the stricter rule applies).
- Employment agreement carve-out acknowledging this repo as pre-existing IP — to be raised
  at offer stage, before first day.

## Changelog

- **0.3 (Aug 2026):** MEDDPICC + SPIN encoded; Challenger encoded as a second contrast
  framework (alongside SPIN — both available, choose per buyer sophistication); "Development
  plays" section added to the methodology schema (per-element build plays, not just
  qualification checks); S4/S5 completed; DEPLOYMENT.md fast-track runbook added, sequenced
  for an enterprise-heavy first pipeline (regulated buyers where Paper Process and
  Competition apply from day one).

- **0.2 (Aug 2026):** Added two-repo ownership split; adapters-not-endpoints decision;
  GLM 5.2 + Fable 5 build loop; consent and self-report scoring rules; manual-first ingest.
- **0.1 (Aug 2026):** Initial draft (pre-repo).
