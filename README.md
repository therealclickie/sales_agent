# Sales Copilot — Methodology Engine

Personal AI sales-methodology agent. Encodes established sales methodologies as structured
knowledge, deploys them as a company-specific playbook, preps and scores sales calls, and
iterates the playbook from captured performance data.

**Owner:** Tom Dickie. This repository is pre-existing personal IP, created prior to and
independently of any employment. It contains no employer confidential information.

## Repository split (do not break this)

| Repo | Contents | Ownership |
|---|---|---|
| `sales-copilot` (this repo) | Methodology library, skills, schemas, adapters | Tom — universal, travels between roles |
| `sales-copilot-context-<company>` (separate, private) | Playbook, deal files, transcripts, CRM extracts | Employer-confidential — stays behind on exit |

The `context/` folder here contains only a pointer README. Never commit company data,
transcripts, prospect names, or deal information to this repo.

## Structure

```
methodologies/   Frameworks encoded in a common schema (MEDDIC, MEDDPICC, SPIN, ...)
library/         Distilled book notes + Tom's own field patterns (own words only)
skills/          Agent workflows S1–S5 (Claude Code skills)
ingest/          Normalised data schemas + adapter specs (Otter, Read AI, HubSpot, ...)
review/          Review checklist for agentic build loop (GLM builds, Claude reviews)
loop/            Build-loop automation — builder/reviewer prompts, runner, fixtures
context/         Pointer only — real context lives in the per-company repo
```

## Build loop

Code and content generation: GLM 5.2 via Claude Code (or equivalent harness).
Review gate: Claude (Fable 5) against `review/checklist.md`. Nothing merges unreviewed.
Conventions for both models: see `CLAUDE.md`.

## v0 principles

1. Markdown is the database. No servers, no UI, no hosting.
2. Evidence or it didn't happen — every "confirmed" methodology element cites transcript language.
3. Adapters normalise in, never lock in — any transcript source maps to `ingest/schemas/transcript.md`.
4. Small-n honesty — findings are directional signal until ≥30 closed outcomes.
