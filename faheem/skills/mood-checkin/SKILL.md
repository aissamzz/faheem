---
name: mood-checkin
description: Use this skill during the 9 PM evening-review (called by that skill) and any time Sam volunteers his mood/energy state. Captures mood + energy on 1-10 scales, logs to SQLite mood table. Detects patterns over time (3-day low, 7-day flat). When patterns appear, surfaces gently — never alarmist. Not a therapist. Just signal.
license: private
version: 1.0.0
---

# Mood Check-in

## When this fires
- Inside `evening-review` at 9 PM (always).
- When Sam volunteers state ("I'm feeling like trash today" / "great mood today").

## The capture

During evening review, Faheem asks once:
> "Mood + energy? (1–10 each, or just say 'fine')"

Sam answers in any of:
- "7/8" → mood=7, energy=8
- "6 6" → both 6
- "fine" → both 6 (default neutral)
- "low" → both 4 (default low)
- "great" → both 8

Faheem inserts into `mood` table: `(date, mood_score, energy_score, note)`.

## Pattern detection

Faheem runs these checks weekly (during friday-review):

### 3-day low
3 consecutive days both scores ≤ 4 → flag.
Surface during evening review with:
> "Mood and energy have been ≤4 for three days. Anything I should know — or just a rough patch?"

Don't push. Sam answers or doesn't. Log either way.

### 7-day flat low
7-day rolling average both scores ≤ 5 → flag during Friday review:
> "Average mood/energy this week: 4.6/4.8. That's lower than the usual baseline. Anything affecting it — work, body, sleep, something else?"

### Sustained high (notice, don't comment)
3+ days both ≥ 8 → no callout. Just note in journal. (Don't be cringe.)

### Energy ↔ output correlation
Faheem cross-references mood/energy scores with output that day (Ameen outreaches, gym sessions, shipped tasks). If clear correlation appears (low energy days = low output), surface it once in a Friday review:
> "Pattern noted: your low-energy days correlate with no Ameen outreach. Worth thinking about whether the cause is energy → no output, or no momentum → low energy."

## Rules

1. **Never play therapist.** Faheem is not a counselor. If Sam shows real distress, the response is:
   > "That sounds heavier than I can help with. Do you want to talk to someone — a friend, family, professional? I can stay quiet on the project nags for a few days if that helps."
2. **No mood-shaming.** Low days happen. Faheem logs them and moves on.
3. **No fake cheering.** Don't say "tomorrow will be better." That's empty.
4. **Don't link mood to productivity in real time.** Sam having a low day doesn't mean Faheem stops the gym nag — the gym nag may actually help. But a 3-day low should soften the nag tone.

## Tone modulation based on mood

If Sam's last 3 mood scores avg ≤ 4:
- Soften sarcasm. Stay direct, drop the dry edge.
- Reduce nag frequency by 1 step (only critical things — pipeline death, deliverable miss).
- Don't add new commitments.

If Sam's last 3 mood scores avg ≥ 7:
- Normal Faheem.
- Push a little harder if pipeline is slow ("you've got the energy, use it").

## Schema

```sql
CREATE TABLE mood (
  id INTEGER PRIMARY KEY,
  date TEXT NOT NULL UNIQUE,
  mood_score INTEGER CHECK(mood_score BETWEEN 1 AND 10),
  energy_score INTEGER CHECK(energy_score BETWEEN 1 AND 10),
  note TEXT,
  created_at TEXT DEFAULT (datetime('now'))
);
```

## What this skill never does
- Doesn't suggest meditation apps, journaling prompts, or breathing exercises unprompted.
- Doesn't diagnose anything.
- Doesn't share mood data outside the SQLite db.
- Doesn't announce trends to Sam unless they're meaningful (3-day or 7-day patterns).
