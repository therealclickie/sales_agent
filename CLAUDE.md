# Agent conventions — sales-copilot

Read this before generating or reviewing anything in this repo.

## Roles

- **Builder (GLM 5.2):** generates code, adapters, and first-draft content. Must follow the
  schemas in this repo exactly. Must not invent methodology content — encode from the
  sources listed in each file's frontmatter.
- **Reviewer (Claude Fable 5):** reviews every builder change against `review/checklist.md`
  before merge. Review output: PASS / FAIL with itemised reasons.

## Hard rules

1. **No company data in this repo.** Prospect names, transcripts, deal details, employer
   pricing → they belong in the separate context repo. Reviewer must FAIL any diff that
   introduces them.
2. **Schema fidelity.** Every methodology file follows `methodologies/_schema.md` with all
   sections present. Every adapter outputs `ingest/schemas/transcript.md` format exactly.
3. **Own words only in `library/`.** Distilled notes, never reproduced passages. Max a short
   attributed quote per source. Reviewer must FAIL verbatim book content.
4. **Evidence standards are part of the spec.** Scoring rubrics must define what counts as
   evidence (quoted language), not just the score levels.
5. **No speculative integrations.** Adapters are built only when the source's real API/export
   mechanism has been verified and documented in the adapter file.
6. **Secrets** live in `.env` (gitignored). Never hardcode tokens. Adapter code reads
   credentials only from environment variables.

## Style

- Python 3.12 for adapter code, typed, stdlib + `requests` + `pydantic` only unless justified.
- Markdown content: British English, concise, scannable headers.
- Commit messages: `area: what changed and why` (e.g. `ingest: add read.ai webhook adapter`).
