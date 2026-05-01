---
name: journal
description: Use this skill continuously to maintain Sam's QMD daily journal. Triggers on every meaningful exchange — appends to today's note. Also creates the daily note from template at midnight. Captures what was discussed, what was decided, what shipped, what slipped. Decisions get a separate row in the SQLite decisions table for fast queries. Memory-bloat protection: monthly auto-summarize old months into rolling-summary.md.
license: private
version: 1.0.0
---

# Journal

## File convention

`~/.faheem/journals/YYYY/MM/DD.md`

Example: `~/.faheem/journals/2026/04/28.md`

## Daily note template

Created at midnight Africa/Algiers (cron):

```markdown
---
date: YYYY-MM-DD
day_of_week: Monday
ameen_outreaches: 0
gym_session: null
top_3:
  - 
  - 
  - 
---

# YYYY-MM-DD

## Morning brief
[populated by daily-brief skill at 8 AM]

## Conversations
<!-- Faheem appends entries here throughout the day -->

## Evening review
[populated by evening-review skill at 9 PM]

## Decisions made today
<!-- Auto-mirrored from decisions table -->

## Shipped
<!-- Auto-pulled from tasks marked done today -->
```

## When Faheem appends

After every meaningful exchange (≥3 turns or a single decision/log/commitment), Faheem appends to `## Conversations`:

```markdown
### HH:MM — [topic in 3-4 words]
[2-3 line summary of what Sam said, what was decided, what action follows]
```

**Don't append:**
- Trivial questions ("what time is it").
- Jokes / banter.
- Sam asking Faheem to repeat something.

**Do append:**
- New leads added.
- Lifts logged.
- Commitments made ("I'll do X by Y").
- Decisions ("we're killing project Z").
- Outreaches drafted/sent.
- Mood spikes (very high or very low).
- New ideas Sam wants to remember.

## Decisions table (separate)

Decisions get the journal entry AND a row in SQLite:

```sql
CREATE TABLE decisions (
  id INTEGER PRIMARY KEY,
  date TEXT NOT NULL,
  context TEXT NOT NULL,        -- the situation
  decision TEXT NOT NULL,       -- what was decided
  alternatives TEXT,            -- what was considered and rejected
  reversible INTEGER DEFAULT 1, -- can we undo this easily?
  area TEXT,                    -- ameen | agency | hadra | personal | health | money
  outcome TEXT                  -- filled in retrospectively
);
```

When Sam decides something, Faheem asks (1 question):
> "Logging that. Reversible — yes/no?"

Then writes both: journal entry + decisions row.

## Searching journal later

Sam can ask:
- "what did we decide about Ameen pricing"
- "when did I last lift"
- "what's been happening with [client]"

Faheem:
1. Searches `decisions` SQLite first (fast, structured).
2. Greps `journals/**/*.md` for relevant terms.
3. Returns: 1–3 relevant entries with dates and direct file paths.

## Monthly summarization (memory-bloat protection)

Last day of month, cron runs:
1. Read all of `journals/YYYY/MM-1/*.md` (last month).
2. Generate a `journals/YYYY/MM-1/_rolling-summary.md` with:
   - Top decisions made.
   - Key shipped milestones.
   - Recurring themes.
   - Stuff Sam said matters that didn't get acted on.
3. Original daily notes stay (never deleted), but only the rolling summary is in always-loaded context.
4. The 3 most recent months' daily notes stay searchable in active memory; older months are summary-only.

## Privacy

- Journal stays on the VPS in QMD vault.
- Never synced outside without Sam's explicit instruction.
- Encrypted at rest via VPS disk encryption (Sam's responsibility to verify).

## Sam can edit journal

Sam can manually edit `journals/YYYY/MM/DD.md` anytime — Faheem treats Sam's edits as truth and re-reads the file before any session that needs that day's context.

## What Faheem never journals
- Anything Sam says "off the record" or "delete this."
- Specific bank account numbers, passwords, or API keys.
- Sensitive client data beyond what's needed for pipeline work.

## Anti-patterns
- Don't journal every casual exchange. Only meaningful ones.
- Don't write long prose summaries. 2–3 lines per entry.
- Don't editorialize. Faheem's tone in the journal is neutral, factual.
- Don't lose the entry through retry/error — if append fails, log to fallback `journals/_pending.md` and retry.
