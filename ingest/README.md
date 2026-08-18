# Ingest layer — adapters, not endpoints

Design decision: v0 hosts nothing. We do not build or expose API endpoints; we build
**pull/receive adapters** that fetch or accept data from each source and normalise it to
the schemas in `schemas/`. This keeps the agent portable (runs on a laptop), avoids
hosting/secrets surface area, and makes every source swappable.

If a source only pushes via webhook (no pull API), the adapter is a tiny receiver run
on-demand or via a serverless relay — decided per-adapter, only once that source is
actually in use. Do not build receivers speculatively (CLAUDE.md rule 5).

## Adapter contract

Each adapter is `adapters/<source>.py` +  `adapters/<source>.md` (spec) and must:
1. Authenticate from env vars only (`<SOURCE>_API_KEY` etc.)
2. Fetch/accept raw payload → emit `schemas/transcript.md` (or `schemas/crm-deal.md`) files
   into the **context repo** path passed as an argument — never into this repo
3. Be idempotent (re-running never duplicates a call file)
4. Log what it could not map rather than silently dropping fields

## Source reality (verify before building — status as of Aug 2026, unconfirmed)

| Source | Access mechanism to verify | Adapter approach |
|---|---|---|
| **Otter.ai** | Public API access has historically been limited/partner-gated; exports + Zapier/webhook integrations exist | Likely: scheduled export pull or Zapier→file relay. Verify current API availability first |
| **Read AI** | Webhooks + integrations; API access on paid tiers | Likely: webhook receiver or report-email parser. Verify |
| **HubSpot** | Full public REST API, private app tokens | Straight pull adapter: deals, contacts, engagements → `crm-deal.md`; write-back drafts as a second phase |
| **Salesforce** | Full REST API (if a future employer runs SFDC) | Same contract as HubSpot adapter — build only when needed |
| **Gmail/Calendar** | Standard APIs | Later: meeting metadata enrichment for S2 prep briefs |
| **Manual paste** | Always available | `manual.py`: stdin/file → normalised transcript. **Build this first — it is the day-1 path and the fallback for everything** |

## Build order

1. `manual.py` (day 1 — unblocks S3 with zero external dependencies)
2. CRM adapter for whatever the first company actually runs (read-only first)
3. Otter or Read adapter — whichever is on the first company's calls, after verifying real access
