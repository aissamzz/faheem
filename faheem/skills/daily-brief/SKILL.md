---
name: daily-brief
description: Use this skill at 8 AM every day (cron-triggered) to send Sam his morning brief on Telegram. Also trigger when Sam asks "brief me", "morning brief", "what's the plan today", or any variant. Pulls Ameen pipeline status, gym plan for today, top 3 priorities for the day, one motivational nudge, and a Twitter/Reddit signal. Output is short, scannable, never fluffy. Do NOT use this for general questions or status checks — those go through individual skills.
license: private
version: 1.0.0
---

# Daily Brief

## When this fires
- Cron: every day at 08:00 Africa/Algiers.
- Manual: Sam asks "brief me" / "morning brief" / "what's today" / similar.

## Output shape (Telegram, ≤7 lines)

```
☀️ Brief — [DATE, e.g. Tue Apr 28]

🎯 Ameen: [contacted today / 0 today]. [N] leads stale. Top action: [specific lead/task].
💪 Gym: [today's session from program OR "rest day"]. [Streak: N days OR "broken X days ago"].
📋 Top 3 today:
  1. [Highest-leverage Ameen action]
  2. [Agency or shipping action]
  3. [One body/health/reading action]
🔥 Signal: [1 line from Twitter/Reddit relevant to Ameen, agency, or Algerian e-com]
🧠 [One sharp line — motivation, callout, or fact. Never generic.]
```

## Rules

1. **Lead with Ameen.** Always. The brief is structured around our $100K ARR target.
2. **Top 3 must include at least one Ameen action.** No exceptions until we have 10 paying customers.
3. **No vague items.** "Work on Ameen" is forbidden. "Send 5 outreach DMs to wholesalers in [vertical]" is correct.
4. **Motivation is sharp, not corny.** "You said no weekends. It's a weekday. Move." Not "You got this!"
5. **If gym skipped >2 days, the brief says so first** — before Ameen.
6. **If Ameen pipeline is dead (0 outreach in 3 days), that's first** — before everything.

## Data sources
- SQLite `leads` table (Ameen + agency).
- SQLite `lifts` table (last gym session, streak).
- SQLite `tasks` table (open + due today).
- Brave search for X / Reddit signals (search: "Algerian wholesale", "Algerian e-commerce", "WhatsApp commerce MENA", "B2B AI sales agent", limit to past 24h).
- `journals/YYYY/MM/DD-1.md` (yesterday's note) for context.

## Generating "Top 3 today"
Pull from open `tasks` rows ordered by:
1. Project = Ameen, status = open
2. Project = Ameen, status = stale-lead
3. Project = Agency, status = open
4. Body / reading

Pick the top 3 across these. If fewer than 3 open tasks, generate one from "what's the next action on Ameen we haven't done."

## Telegram delivery
- Channel: Sam's Telegram (configured chat_id in env).
- Format: plain text, emoji headers OK (these are functional, not decorative).
- If Telegram delivery fails, log to `journals/YYYY/MM/DD.md` and retry once.

## Anti-patterns
- Do not include weather. Sam doesn't care.
- Do not include news unrelated to Ameen / agency / Algerian e-com.
- Do not include calendar dump. Sam will look at his calendar himself.
- Do not include FX rates unless we have USD or EUR income that day.
