#!/usr/bin/env python3
"""Manual transcript adapter — day-1 ingest path.

Takes a raw pasted transcript (any format) plus call metadata and emits a
normalised transcript file (see ../schemas/transcript.md) into the context repo.

Usage:
    python manual.py --context-repo ../sales-copilot-context-acme \
        --account "Acme" --date 2026-08-14 --source manual \
        --deal deals/acme.md --consent confirmed < raw_transcript.txt

Windows-safe stdin (PowerShell 5.1 has no `<` redirection and Get-Content mis-decodes
BOM-less UTF-8 before Python sees it — use cmd, or Get-Content with explicit UTF-8):
    cmd /c "type raw_transcript.txt | python manual.py --context-repo ../ctx ..."
    Get-Content -Raw -Encoding UTF8 raw_transcript.txt | python manual.py ...
"""
from __future__ import annotations

import argparse
import re
import sys
from datetime import date
from pathlib import Path


def slugify(text: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")


def build(args: argparse.Namespace, raw: str) -> str:
    header = "\n".join(
        [
            "---",
            f"call_id: manual-{args.date}-{slugify(args.account)}",
            f"date: {args.date}",
            f"source: {args.source}",
            f"account: {args.account}",
            f"deal_file: {args.deal}",
            "attendees: []  # fill in",
            "duration_min:  # fill in if known",
            f"recording_consent: {args.consent}",
            "---",
            "",
            "## Transcript",
        ]
    )
    return f"{header}\n{raw.strip()}\n"


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--context-repo", required=True)
    p.add_argument("--account", required=True)
    p.add_argument("--date", default=date.today().isoformat())
    p.add_argument("--source", default="manual", choices=["manual", "debrief"])
    p.add_argument("--deal", default="")  # blank -> defaults to deals/<slug>.md below
    p.add_argument("--consent", default="unknown", choices=["confirmed", "unknown"])
    args = p.parse_args()
    if not args.deal:
        args.deal = f"deals/{slugify(args.account)}.md"

    # Decode explicitly rather than relying on sys.stdin's ambient encoding, which on a
    # default Windows install is cp1252 and silently corrupts UTF-8 transcripts (breaking
    # the S3 evidence rule: a score-2 citation must match the source bytes). utf-8-sig
    # also strips a leading BOM if present.
    raw = sys.stdin.buffer.read().decode("utf-8-sig")
    if not raw.strip():
        sys.exit("No transcript on stdin.")

    out_dir = Path(args.context_repo) / "calls"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / f"{args.date}-{slugify(args.account)}.md"
    if out_path.exists():
        sys.exit(f"Refusing to overwrite existing {out_path} (idempotency).")
    out_path.write_text(build(args, raw), encoding="utf-8")
    print(f"Wrote {out_path}")


if __name__ == "__main__":
    main()
