# DEPLOYMENT — fast-track runbook (first company)

Goal: agent operational on real deals within the first week of access. Sequenced for an
enterprise-heavy first pipeline (regulated buyers — e.g. a bank or local-government —
where Paper Process and Competition apply from day one, so MEDDPICC deploys in full,
not as a later upgrade). The company is never named in this repo; this runbook is
company-agnostic and travels with the engine.

## Phase 0 — now, pre-offer (engine repo only)
- [x] Repo scaffolded; MEDDIC, MEDDPICC, SPIN, Challenger encoded; S1–S5 written; manual.py tested
- [ ] Push to private GitHub (timestamped pre-employment commits)
- [x] GLM loop: encode challenger.md; Fable review vs checklist
- [ ] Distil first library books — drafts done (Qualified Sales Leader, Founding Sales, SPIN
      Selling, MEDDICC, Gap Selling), owner to verify against sources
- [ ] Capture library/tom.md via voice-note interviews
- [ ] At offer: pre-existing IP carve-out sentence in the employment agreement

## Phase 1 — day 1 of access
- [ ] Create sales-copilot-context-<company> (private, sibling directory)
- [ ] Run S1: full intake with founders' inputs (product, pricing, ICP, live pipeline)
- [ ] S1 must justify methodology choice: expected recommendation is MEDDPICC if the
      pipeline is enterprise/regulated; challenge it if the wider ICP is mid-market
- [ ] playbook.md v1 out; pressure-test in first session with the founder / sales leader;
      log v1 in iteration-log
- [ ] Confirm: CRM in use; call recorder in use; recording-consent practice per state
      (interstate calls → assume strictest rule)
- [ ] AI-tooling disclosure to founders: what runs, on what data, what it outputs

## Phase 2 — week 1–2: the loop goes live
- [ ] Deal files created for every live opportunity, scored honestly at baseline (expect
      mostly 0s — that IS the founder-led-sales finding)
- [ ] S2 brief before every external call; S3 scoring after every call via manual.py
- [ ] Regulated-buyer deals: run the P question bank early — procurement path, security
      review, insurance/onboarding artefacts, committee calendars
- [ ] First follow-ups and CRM updates from S3 drafts

## Phase 3 — week 3–6: cadence
- [ ] S4 weekly, feeding the founder / sales-leader session
- [ ] First CRM adapter (read-only) for whatever the first company runs
- [ ] Verify Otter/Read access mechanism; build that adapter only if verified
- [ ] Objection library accumulating from real calls

## Phase 4 — month 2–3: iteration
- [ ] First S5 cycle; accepted changes → playbook v2, logged with evidence
- [ ] Decision point (per SPEC): is the loop producing insight a good salesperson
      wouldn't have had? Record the answer — it is the product-viability answer.

## Standing rules
- Engine repo never receives company data (checklist-enforced)
- Every playbook change is dated and evidenced
- <30 closed outcomes → directional language only
