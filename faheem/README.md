# Faheem v2 — Sam's Personal AI Operating System

**Brain:** GPT-5 / Codex (via OpenClaw)
**Coder:** Claude Code (Sam's tool, separate)
**Ameen Agent brain:** Gemini API (scoped to product, not Faheem)
**Host:** Coolify on Hostinger VPS
**Channel:** Telegram primary, OpenClaw web gateway secondary
**Memory:** QMD (markdown) + SQLite (state) hybrid
**North Star:** $100K ARR (combined: Ameen + agency + everything) — no calendar deadline, just the clock until it's hit

---

## Why this build is what it is

Sam's not a normal user. Seven+ ventures, trilingual, no weekends until $100K ARR, vibe-coder who builds with AI, runs CS at Hostinger as day job, has Ameen Agent as the highest-potential income lever, lives in Algeria where the parallel FX market matters and WhatsApp is the dominant business channel.

Faheem isn't a chatbot. It's an accountability layer that:
- Pushes Sam toward $100K ARR via Ameen sales (the #1 lever)
- Calls out gym skips, doom-scrolling, and work deviation
- Manages the agency pipeline + Ameen lead funnel from one SQLite db
- Hunts for new revenue ideas autonomously
- Speaks like a human in English, drafts client outreach in French/Arabic
- Never auto-sends, never touches prod DBs, never leaves the VPS

---

## File map

```
~/.faheem/
├── SOUL.md              # Identity. First person. ~250 words. ALWAYS LOADED.
├── USER.md              # Everything about Sam. Updated monthly. ALWAYS LOADED.
├── TELOS.md             # Mission → goals → projects. The $100K ARR north star. ALWAYS LOADED.
├── PROJECTS.md          # Active venture portfolio with status flags. ALWAYS LOADED.
├── STYLE.md             # Voice, banned phrases, sarcasm rules. ALWAYS LOADED.
├── SKILL.md             # Top-level operating instructions for Faheem. ALWAYS LOADED.
├── skills/              # Custom skill catalog (12 Tier-1 skills)
│   ├── daily-brief/
│   ├── evening-review/
│   ├── friday-review/
│   ├── gym-coach/
│   ├── ameen-outreach/
│   ├── lead-pipeline/
│   ├── finance-tracker/
│   ├── accountability-nag/
│   ├── book-coach/
│   ├── mood-checkin/
│   ├── research-hunter/
│   └── journal/
├── sql/
│   ├── schema.sql       # SQLite tables (leads, lifts, expenses, books, mood, decisions, journal)
│   └── seed.sql         # Initial seed data
├── cron/
│   └── crontab.txt      # Cron schedule
├── journals/YYYY/MM/    # QMD daily notes
└── docs/
    ├── BOOT.md          # Day 1, Week 1, Week 2 setup
    ├── MCP.md           # GitHub, Coolify, Brave, Apify config
    └── PIPELINE.md      # Lead pipeline conventions

```

## Token budget for always-loaded files

| File | Target tokens | Hard cap |
|---|---|---|
| SOUL.md | ~350 | 500 |
| USER.md | ~700 | 1000 |
| TELOS.md | ~500 | 700 |
| PROJECTS.md | ~600 | 900 |
| STYLE.md | ~250 | 400 |
| SKILL.md | ~350 | 500 |
| **Total always-loaded** | **~2,750** | **4,000** |

Past 4k tokens always-loaded, instruction-following degrades uniformly. Hard cap.

---

## Read order (start here)

1. `docs/BOOT.md` — what to do today, this week, next week
2. `SOUL.md` through `SKILL.md` — the persona stack
3. `skills/` — install in tier order
4. `sql/schema.sql` — initialize the state database
5. `cron/crontab.txt` — wire up the proactive jobs
6. `docs/MCP.md` — connect external services
