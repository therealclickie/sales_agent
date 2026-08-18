# Methodology file schema

Every file in `methodologies/` follows this structure. Identical sections across frameworks
are what let the agent compose, compare, and blend them.

```markdown
---
name: <framework name>
origin: <author / firm, year>
sources: [<books / canonical references consulted — titles only>]
status: encoded | stub
---

## Overview
2–4 sentences: what the framework optimises for and its core mechanism.

## Best-fit profile
Deal size (ACV), sales cycle length, buyer complexity, motion (inbound/outbound, PLG/enterprise)
where this framework earns its keep — and where it is overkill or insufficient.

## Qualification fields
Table: Element | Definition | Evidence standard (what quoted buyer language or artifact
counts as confirmation — not the seller's opinion).

## Discovery question bank
Questions grouped by element. Each question tagged [early | mid | late] for cycle stage.

## Stage-gate criteria
Per pipeline stage: what must be TRUE (elements confirmed, artifacts held) to advance.
Advancement without gate = flagged, not blocked.

## Scoring rubric
Per element: 0 = unknown, 1 = partial (seller inference or single weak signal),
2 = confirmed (direct buyer evidence, quotable). Deal score = sum + coverage %.

## Development plays
Per element: how a seller BUILDS it when missing — the actions/plays to develop it, and by
what stage it must exist. Qualification asks "do I have it"; plays answer "how do I get it".

## Failure patterns
Common gaps and what they statistically predict (stall, late-stage loss, no-decision).

## Blend notes
What this framework lacks and which other framework in this library covers it.
```
