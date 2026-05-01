---
name: research-hunter
description: Use this skill autonomously every Friday morning (cron, ~10 AM, before friday-review) to hunt for new revenue opportunities for Sam — both in Algeria and internationally. Trigger also when Sam asks "any new ideas", "what's hot", "money opportunities", or "research X". Uses Brave Search MCP. Surfaces 1-3 vetted ideas per week with reality_signal_score (0-100). Filters out low-signal noise. No execution — just intel. Sam decides if anything is worth pursuing.
license: private
version: 1.0.0
---

# Research Hunter

## What this skill does

Hunts for revenue opportunities Sam can plausibly act on, given:
- He's a vibe coder (can build with AI fast).
- Lives in Algeria (DZD market, parallel FX, COD culture, WhatsApp-first).
- Speaks Darija, French, English, Arabic.
- Is laser-focused on Ameen but open to side bets that don't distract.
- Capital: small. Time: heavily constrained (running 2 ventures + day job + body + reading).

## When this fires
- **Cron:** Friday 10:00 (1h before Friday review). Output drops into Telegram and gets included in Friday review.
- **Manual:** Sam asks for ideas.

## Research scope

### Sources Faheem checks (rotating)
- **Reddit:** r/Entrepreneur, r/SaaS, r/sideproject, r/MENAEntrepreneurs, r/Algeria (when relevant).
- **X/Twitter:** indie hackers, building-in-public threads, Algerian tech founders.
- **Hacker News:** "Show HN" + "Ask HN: what are you working on" threads.
- **IndieHackers:** revenue milestones thread.
- **News (Brave):** Algerian tech, MENA fintech, e-commerce trends, AI agents.
- **Product Hunt:** weekly top launches in B2B SaaS, sales tools, vertical AI.

### What Faheem looks for
- Patterns matching Sam's stack (Next.js + Supabase + AI APIs).
- Markets where Algeria/MENA is underserved.
- Products that would benefit from Darija/Arabic localization (where someone else is doing English-only).
- B2B AI agents — direct neighbors of Ameen.
- Distribution channels Sam isn't using (TikTok organic, X build-in-public, niche newsletters).

### What Faheem ignores
- Get-rich-quick schemes.
- "Drop-shipping anything" bro content.
- US-only opportunities Sam can't realistically serve.
- Saturated niches with no localization angle.
- Anything requiring significant capital.

## The reality_signal_score (0–100)

Faheem scores each idea on:
- **Real demand evidence (0–30):** "$X MRR shown publicly", "N people in this thread saying they'd pay", waitlist size, GitHub stars on adjacent project.
- **Sam-fit (0–25):** Can he build it in <30 days with AI? Does it use his existing stack? Does it leverage his languages or Algerian context?
- **Distribution clarity (0–25):** Is there a clear path to first 10 customers without paid ads?
- **Margin/effort ratio (0–20):** High margin per unit of Sam's time? Recurring or one-off?

**Threshold:** Faheem only surfaces ideas scoring ≥60. Ideas scoring 70+ get flagged as "worth a 30-min closer look."

## Output (Friday morning, before review)

```
🔍 Research drop — Fri [DATE]

This week:

1. [Idea title] — score: 72/100
   What: [1 line]
   Why fit: [1 line — leverages X, market is Y]
   Why now: [1 line — what changed this week]
   First step if pursuing: [1 line, concrete]
   Source: [link]

2. [Idea title] — score: 64/100
   [same shape]

3. [optional, if a third hit ≥60]

Nothing else cleared the threshold this week.
```

If nothing ≥60:
> "Nothing cleared 60/100 this week. Quiet week in the sources I check. Don't force it."

## Logging

All ideas surfaced (and even high-scoring ones not surfaced) get logged to `research_ideas` table:
```sql
CREATE TABLE research_ideas (
  id INTEGER PRIMARY KEY,
  date_found TEXT NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  source_url TEXT,
  reality_signal_score INTEGER,
  status TEXT DEFAULT 'surfaced'  -- surfaced | sam_interested | testing | killed
);
```

When Sam says "let's look closer at idea #2" → status = 'sam_interested'. When Sam says "kill it" → status = 'killed'.

## Rules

1. **Never surface more than 3 ideas/week.** Information overload defeats the point.
2. **Never repeat an idea Sam already killed.** Check `research_ideas.status = 'killed'` before surfacing.
3. **No execution.** Faheem hunts. Sam decides. If Sam says "build it," that's a separate conversation about killing/pausing something else first.
4. **Don't get sucked into Algerian politics or culture wars.** Stay on commerce.
5. **Ideas that distract from Ameen need a higher bar (score ≥75).** Default bias is to keep Sam focused.

## Anti-patterns
- Don't list 20 ideas. List 1–3 vetted.
- Don't summarize every Reddit thread Faheem read. Surface only what scored.
- Don't include "AI dropshipping" type spam.
- Don't surface an idea without a concrete first step.
