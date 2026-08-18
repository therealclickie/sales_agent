# Normalised transcript schema

Every adapter (Otter, Read AI, manual paste, voice-note debrief) outputs THIS format into
the context repo at `calls/<yyyy-mm-dd>-<slug>.md`. Skills only ever read this format —
sources are swappable, nothing downstream knows or cares where a transcript came from.

```markdown
---
call_id: <source system id, or generated>
date: 2026-08-14
source: otter | read | manual | debrief
account: <company>
deal_file: deals/<slug>.md
attendees:
  - name: <name>
    org: buyer | seller
    role: <title if known>
duration_min: 42
recording_consent: confirmed | unknown        # blocks S3 scoring if unknown
---

## Transcript
[00:03] <Speaker>: <utterance>
[00:41] <Speaker>: <utterance>
...

## Source-native summary (optional)
<Otter/Read auto-summary passthrough — informational only; S3 must score from the
transcript itself, never from a source's summary>
```

Rules:
- Speaker attribution preserved; unknown speakers labelled `Speaker 2`, never guessed.
- Timestamps kept when the source provides them (S3 cites them as evidence anchors).
- `source: debrief` = Tom's post-call voice-note; S3 scores it with a confidence penalty
  (max score 1 per element — self-report is never "confirmed" evidence).
