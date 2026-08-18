# manual adapter — spec
Source: user-pasted transcript or voice-note debrief. Access mechanism: none (stdin) —
always available; the day-1 path and fallback for every other source.
Input: raw text on stdin + CLI metadata (account, date, source manual|debrief, consent).
Output: one normalised file per call into <context-repo>/calls/ per schemas/transcript.md.
Idempotency: refuses to overwrite an existing call file.

Encoding: the adapter reads `sys.stdin.buffer` and decodes `utf-8-sig` explicitly, so it
does not depend on the ambient `PYTHONIOENCODING` / locale — a default Windows piped-stdin
(cp1252) install no longer corrupts UTF-8 transcripts. A leading BOM is stripped.

Windows-safe invocation: PowerShell 5.1 has no `<` redirection and `Get-Content` mis-decodes
BOM-less UTF-8 *before* Python sees it, so no Python-side fix can rescue a payload already
mangled by the shell. Pipe bytes in via cmd, or read with explicit UTF-8:

    cmd /c "type raw_transcript.txt | python manual.py --context-repo ../ctx --account Acme --date 2026-08-14 --consent confirmed"

    $OutputEncoding = [Text.UTF8Encoding]::new()
    Get-Content -Raw -Encoding UTF8 raw_transcript.txt | python manual.py --context-repo ../ctx --account Acme --date 2026-08-14 --consent confirmed

Deal file: `--deal` defaults to `deals/<account-slug>.md` when omitted (never left blank),
so S3 always has a deal file to update.

Limitations: attendees list and duration_min left empty for the user to fill; no timestamps
unless present in the pasted text; debrief inputs carry the S3 self-report score cap.
