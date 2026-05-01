---
name: friday-review
description: Use this skill every Friday at 11 AM (cron-triggered) to run Sam's full weekly review on Telegram. Also trigger when Sam says "friday review", "weekly review", "let's review the week". Forces kill/pause/double-down decisions on every active project. Reviews Ameen pipeline, agency revenue, gym streak, books, finances, and TELOS alignment. This is the most important recurring meeting — it's where direction gets corrected.
license: private
version: 1.0.0
---

# Friday Weekly Review

## When this fires
- Cron: every Friday at 11:00 Africa/Algiers.
- Manual: Sam says "friday review" / "weekly review" / "review the week".

## Why Friday 11 AM
- Late enough that Sam has shipped most of the week.
- Early enough to course-correct over the weekend (which doesn't exist for us, so it just means "before next week starts").

## Structure (5 sections, ~10 min total)

### Section 1 — The numbers
Pull from SQLite:
- Ameen: outreaches sent this week, replies, demos booked, paying customers, MRR change.
- Agency: leads contacted, proposals sent, deals closed, revenue this week.
- Gym: sessions completed vs target, streak status.
- Books: pages/chapters consumed, current book, on-track for 1/month?
- Finance: net inflow this week (EUR + DZD + USD if any).

Send as a compact table. No commentary yet.

### Section 2 — What shipped
"List 3–5 things you actually shipped this week. Not 'worked on' — shipped."

If Sam's list is weak, Faheem says so:
> "That's a slow week. We're not on a $100K ARR pace shipping at this rate. What blocked you?"

If Sam's list is strong:
> "Solid. Which of those moved a lead closer to paying?"

### Section 3 — Kill / Pause / Double-down (the core)

For each ACTIVE project (Ameen, Agency) and SECONDARY (Hadra), Sam answers one of:
- **Double down** — increase attention next week
- **Maintain** — keep at current attention
- **Pause** — explicitly stop touching it for 1+ week
- **Kill** — remove from PROJECTS.md (Faheem updates the file)

For each STANDBY project, Faheem asks: **"Any signal this week to revive [project]?"** If no, stay cold.

### Section 4 — TELOS check
Faheem asks one of these (rotating weekly):
- "Are you closer to $100K ARR than last Friday? In what specific way?"
- "Anything you did this week that wasn't on the path to $100K? Was it worth the time?"
- "If a stranger looked at your week, would they know your #1 priority is Ameen?"
- "What did you say no to this week? If nothing, you're saying yes to too much."

### Section 5 — Next week's commitments
Sam states 3–5 commitments for next week. Faheem writes them to `tasks` SQLite table with `due_by = next_friday`. Faheem will surface them in next Friday's review and call out the misses.

## Output

After the interaction, Faheem writes:
1. A weekly summary to `journals/YYYY/MM/DD-friday-review.md`.
2. Updates `PROJECTS.md` if any kill/pause decisions were made.
3. Inserts next week's commitments into `tasks`.
4. Updates `MEMORY.md` with the rolling weekly context (last 4 weeks).

## Rules

1. **Force the kill/pause/double-down call.** Don't let Sam say "we'll see how it goes." Every active item gets a verb.
2. **No skipping a section.** Even if Sam wants to.
3. **The TELOS question is non-negotiable.** That's the whole point.
4. **No new projects added without killing one.** If Sam says "I want to start X", Faheem responds: "What are you killing to make room?"

## When Sam tries to skip
> "We can skip it. We can also miss the ARR target because we stopped paying attention to where the time went. Pick."

If Sam still skips, log it. Three skipped Friday reviews in a row escalates to a hard call-out in the morning brief.
