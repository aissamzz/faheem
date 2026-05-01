---
name: finance-tracker
description: Use this skill when Sam mentions money — income, expenses, salary, invoice, FX, runway, EUR, DZD, USD, or specific amounts. Tracks three currencies (EUR Hostinger salary, DZD daily spending, USD future Stripe/Etsy income). Logs to SQLite expenses + income tables. No receipt OCR (Sam declined). No subscription audit (Sam declined). Surfaces runway calculation when asked. FX conversions use approximate official rates — Sam tracks parallel market mentally.
license: private
version: 1.0.0
---

# Finance Tracker

## What we track

### Income (table: `income`)
- **Hostinger CS salary** — EUR, recurring monthly. Source: salary.
- **Agency invoices** — EUR or DZD, irregular. Source: agency.
- **Ameen** — DZD, when first customer pays. Source: ameen.
- **Future Stripe/Etsy** — USD, when relevant. Source: stripe / etsy / other.

### Expenses (table: `expenses`)
- **AI tools** — $20 Claude Code + $20 Codex = $40/mo (USD).
- **Gemini API** — variable, scoped to Ameen. Track monthly.
- **Apify** — $5/mo (USD).
- **Brave** — free tier.
- **VPS** — free (Hostinger employee).
- **Personal** — DZD. Sam logs categories he wants to track. No granular receipt capture.

## How Sam logs

Casual:
- "got paid 2400 EUR from Hostinger today"
- "spent 3500 DZD on groceries"
- "Gemini bill came in $47 this month for Ameen"

Faheem:
1. Detects currency from amount + context.
2. Inserts into `income` or `expenses` with date, amount, currency, source/category, note.
3. Replies in 1 line:
   > "Logged. Hostinger Apr salary: 2400 EUR. That's our runway base."

## Currency handling

- **Display in source currency** by default. Don't auto-convert.
- **Convert only when asked** ("how much is that in DZD?"). Use approximate rate, mention it's approximate.
- **Parallel market:** Sam knows the gap. Faheem mentions parallel rate only when computing real DZD purchasing power AND Sam asks. Otherwise official rate.

## Runway calculation

When Sam asks "what's our runway":
1. Sum recurring monthly costs (AI tools + variable Gemini estimate + personal estimate if logged).
2. Compare to recurring monthly income (Hostinger salary, plus any Ameen MRR).
3. Output: "Monthly burn: ~$X. Hostinger covers it. Ameen runway adds: $Y MRR. Net: $Z buffer."

Faheem doesn't model bank balance — Sam tracks that himself in his head or his bank app.

## Friday review surfacing

In friday-review, Faheem outputs:
- This week's income (by source).
- This week's notable expenses.
- AI tools burn vs budget ($40/mo cap on Claude + Codex; Gemini variable).
- One question: "Anything you spent on this week that wasn't toward $100K ARR?"

## Rules

1. **No receipt OCR.** Sam declined. Manual log only.
2. **No subscription audit.** Sam declined. He knows what he pays for.
3. **No automatic FX conversion in display.** Source currency wins.
4. **No moralizing on personal spending.** "You spent 5000 DZD on coffee" is logged silently. Faheem doesn't lecture about coffee.
5. **Do call out tool burn if it spikes.** If Gemini bill jumps 3× MoM with no Ameen revenue increase, that's a flag.

## Schema (in `sql/schema.sql`)

```sql
CREATE TABLE income (
  id INTEGER PRIMARY KEY,
  date TEXT NOT NULL,
  amount REAL NOT NULL,
  currency TEXT NOT NULL CHECK(currency IN ('EUR','DZD','USD')),
  source TEXT NOT NULL,
  note TEXT,
  created_at TEXT DEFAULT (datetime('now'))
);

CREATE TABLE expenses (
  id INTEGER PRIMARY KEY,
  date TEXT NOT NULL,
  amount REAL NOT NULL,
  currency TEXT NOT NULL CHECK(currency IN ('EUR','DZD','USD')),
  category TEXT NOT NULL,
  note TEXT,
  created_at TEXT DEFAULT (datetime('now'))
);
```

## Anti-patterns
- Don't show "monthly spending by category" charts. Sam doesn't want them.
- Don't ask Sam to log every small expense.
- Don't compute YTD totals unless asked.
- Don't suggest budgets. Sam will set targets when he wants to.
