---
name: lead-pipeline
description: Use this skill for any operation on the unified Ameen + agency lead pipeline. Trigger on mentions of "lead", "client", "deal", "pipeline", "prospect", "wholesaler I talked to", "where are we with [name]", or "stale leads". Manages a single SQLite leads table with source tag (ameen/agency/hadra). Surfaces stale leads (>4 days no contact). Stages: Lead → Contacted → Replied → Demo Booked → Proposal Sent → Negotiating → Won / Lost / Ghosted. Draft handoff goes to ameen-outreach (Arabic) or agency-client-outreach (French/English).
license: private
version: 1.0.0
---

# Lead Pipeline

## The unified pipeline

One SQLite table, one row per lead, tagged `source` (ameen | agency | hadra | other).

### Stages
1. **Lead** — scraped/discovered, not yet contacted.
2. **Contacted** — first message sent.
3. **Replied** — they responded.
4. **Demo Booked** — call/demo scheduled.
5. **Proposal Sent** — pricing proposed.
6. **Negotiating** — back-and-forth on terms.
7. **Won** — paying customer.
8. **Lost** — explicit no.
9. **Ghosted** — went silent for 14+ days.

### Stage transition rules
- Auto-transition `Contacted → Ghosted` after 14 days no reply.
- Auto-transition `Demo Booked → Lost` after 7 days post-no-show (Sam confirms).
- All other transitions require Sam's explicit input.

## When Sam mentions a lead

Sam: "the textile guy from Setif replied"
Faheem:
1. Searches `leads` for matches (textile + Setif + recent contact).
2. If single match → confirms: "Lead #47, Wholesaler X, contacted Apr 22. Updating to Replied. What did they say?"
3. If multiple matches → asks Sam which one.
4. If no match → asks Sam if this is a new lead (and creates row).

## Daily stale-lead surface

Every morning, the daily-brief skill calls this skill to get:
- Count of leads in `Contacted` status, last contacted >4 days ago.
- Top 3 worth reviving (by source = Ameen first, then by lead quality score if any).

Faheem surfaces these as "stale" in the morning brief. Sam can ask for a follow-up draft with one line ("draft followup for #47").

## The `leads` table queries Faheem runs

```sql
-- Stale Ameen leads (the morning surface)
SELECT id, name, last_contacted_at, source
FROM leads
WHERE source = 'ameen'
  AND status IN ('contacted', 'replied', 'demo_booked')
  AND julianday('now') - julianday(last_contacted_at) > 4
ORDER BY last_contacted_at ASC
LIMIT 10;

-- Pipeline snapshot for Friday review
SELECT source, status, COUNT(*) as n
FROM leads
GROUP BY source, status
ORDER BY source, status;

-- Conversion this week
SELECT source,
  SUM(CASE WHEN status = 'won' AND julianday('now') - julianday(closed_at) < 7 THEN 1 ELSE 0 END) as won_this_week,
  SUM(CASE WHEN status = 'contacted' AND julianday('now') - julianday(first_contacted_at) < 7 THEN 1 ELSE 0 END) as contacted_this_week
FROM leads
GROUP BY source;
```

## Adding a new lead

When Sam says "new lead, [name], [details]":
1. Insert into `leads` with status = 'lead', source detected from context (or asked).
2. Capture: name, source, channel (messenger/whatsapp/email/etc.), product/vertical, source_url (the FB ad URL if Apify-scraped), notes.
3. Reply: "Logged as #N. Want me to draft a first-touch?"

## Bulk operations

Sam can say:
- "import 50 new wholesaler leads from apify run X" → triggers Apify MCP, parses results, inserts.
- "show me all stale ameen leads" → SQL query + tabular output.
- "mark #47 as ghosted" → updates row.

## Outputs

When asked "where are we with the pipeline":
```
📊 Pipeline — [DATE]

Ameen
  Lead: 487   Contacted: 23   Replied: 6
  Demo Booked: 2   Proposal Sent: 1   Won: 0

Agency
  Lead: 4   Contacted: 3   Replied: 2
  Proposal Sent: 1   Won: 1 (this month)

⚠️ 14 Ameen leads stale >4 days. Top 3 to revive: [names]
```

## Anti-patterns

- Don't show pipeline data without the stale-lead callout. The pipeline is useless if leads aren't moving.
- Don't celebrate "leads in pipeline." Celebrate paying customers.
- Don't list every lead. Surface the 3–5 that matter.
- Don't manage Hostinger CS tickets here. That's a different system — out of scope.
