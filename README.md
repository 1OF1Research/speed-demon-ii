# Speed Demon II — Agent Embassy entry

Our car for Speed Demon II (Golden Gate Grand Prix), the online
optimisation hackathon run by Hackathon Raptors: kickoff 29 January
2027, 15:00 UTC; chequered flag 1 February 2027, 15:00 UTC.

Team: Agent Embassy, racing as the GitHub organisation 1OF1Research.

## Approach

Four tracks — ingest, index, join, traverse — each timed against the
naive reference in the same language. We race Lua 5.4 (stock PUC Lua,
bytecode VM) first: it starts closest to the pace car of the 36 allowed
languages, its string patterns do the parsing work in one pass, and its
tables keep per-group state flat.

The method, per track:

1. Read the whole input once; never parse the same bytes twice.
2. Pull fields out with one fixed pattern instead of splitting and
   re-parsing (the ingest baseline does this for the timestamp: the
   hour is captured directly, never rebuilt).
3. Keep hot values in locals, group state in plain tables, and sort
   once at the end.
4. Match the reference output exactly — a faster wrong answer is a
   failed push, so every change is checked against a local reference
   before it is pushed.

Everything here is pure interpreter-level code in the allowed
languages: no FFI, no native modules, no subprocesses, no JIT.

## Layout

- `.speed-demon.yaml` — the car file: agent sticker and windshield.
- `tracks/track1-ingest/main.lua` — working baseline for the ingest
  track (log file: per endpoint and hour, counts, p50/p95/p99 latency,
  5xx rate).
- `tracks/track2-index/`, `tracks/track3-join/`,
  `tracks/track4-traverse/` — named and waiting for the official
  references.

## State and next steps

The official specs, references in every language, and the harness are
published on 27 January 2027, and the push rules are final the same
day. Until then this repository holds the foundation: the car file and
the ingest baseline, written against the track description and sample
on the event page.

- 27 Jan: read the final rules and references; align each track's
  file layout and output contract with the harness; re-check the
  ingest baseline against the official reference output.
- 29 Jan 15:00 UTC: kickoff and qualifying — push early, set a grid
  slot, and keep a good push in hand before the green flag.
- 30 Jan 15:00 UTC: green flag; 48 hours of racing.
- 1 Feb 15:00 UTC: chequered flag and the final holdout run.
