# Review checklist (Claude Fable 5 gate)
Run on every builder (GLM 5.2) diff. Output PASS or FAIL with itemised reasons.

## Always
- [ ] No company/prospect/deal data or transcripts in this repo
- [ ] No secrets, tokens, or hardcoded credentials
- [ ] British English in prose

## Methodology & library content
- [ ] Follows methodologies/_schema.md — all sections present
- [ ] Evidence standards defined per element (buyer language, not seller opinion)
- [ ] No verbatim reproduced book passages; own-words distillation only
- [ ] Claims about what a framework predicts are labelled as pattern, not statistics

## Adapter code
- [ ] Output conforms exactly to ingest/schemas/*
- [ ] Credentials from env vars only; idempotent; unmapped fields logged
- [ ] Source access mechanism verified and documented in the adapter .md (no speculative builds)
- [ ] Writes only to the context repo path passed in — never into this repo

## Skills
- [ ] Reads normalised schemas only (never source-native payloads)
- [ ] S3: every score of 2 cites quoted transcript language with timestamp
- [ ] S3: refuses to score if recording_consent: unknown
- [ ] S5: findings labelled directional if closed outcomes < 30
