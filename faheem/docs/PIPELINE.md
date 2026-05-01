# PIPELINE.md — Lead Pipeline Conventions

The single source of truth for how leads flow. Used by `lead-pipeline`, `ameen-outreach`, and `friday-review` skills.

## Stage definitions (strict)

| Stage | Definition | How to reach it | Auto-transition out |
|---|---|---|---|
| `lead` | Discovered, not yet contacted. | Apify scrape, manual add, referral. | None — Sam acts. |
| `contacted` | First message sent (Sam confirmed send). | Sam runs `ameen-outreach` or `agency-outreach` and reports send. | After 14 days no reply → `ghosted`. |
| `replied` | They responded — any response. | Sam reports reply. | After 7 days no further action → flagged stale. |
| `demo_booked` | Call/demo on calendar. | Sam reports the booking. | After 7 days post-no-show → `lost` (Sam confirms). |
| `proposal_sent` | Pricing/proposal delivered. | Sam reports send. | After 14 days no reply → `negotiating` if active, else flagged. |
| `negotiating` | Active back-and-forth on price/terms. | Sam reports negotiation start. | None auto. |
| `won` | Paying customer — payment received. | Sam reports first payment. | None — terminal. |
| `lost` | Explicit no, or post-demo no-show. | Sam reports loss. | None — terminal. |
| `ghosted` | Silent for 14+ days after first contact. | Auto from `contacted`. | None — terminal (Sam can revive). |

## Source tagging

Every lead has a `source`. Faheem uses this to apply:
- Different outreach skill (`ameen-outreach` for `source = ameen`, `agency-outreach` for `source = agency`).
- Different language defaults (Arabic for Ameen, French for agency Algiers, English for international).
- Different urgency in the morning brief (Ameen leads ranked first).

Valid sources: `ameen`, `agency`, `hadra`, `other`.

## Stale lead definition

> A lead is **stale** if status ∈ `{contacted, replied, demo_booked, proposal_sent}` AND `last_contacted_at` was >4 days ago.

Faheem surfaces stale leads in:
- Morning brief (top 3 to revive, by source).
- Friday review (full count + top 5 to address before next week).

## Adding a lead manually

Sam can say:
> "new lead: Wholesaler [Name], [Vertical], from [City], FB ad URL: [link], they sell [products]"

Faheem inserts and replies with the row ID and asks if Sam wants a first-touch draft.

## Bulk import (Apify)

When Sam runs an Apify actor for new wholesalers, the JSON output → `tools/import_leads.py` (or equivalent) → `leads` table. Faheem confirms count imported.

## Updating leads

Sam updates leads in casual language; Faheem maps it to the right column:

| Sam says | Faheem updates |
|---|---|
| "Wholesaler X replied, says ادي" | `status = replied`, journal entry |
| "X wants a demo Thursday at 4 PM" | `status = demo_booked`, also creates a `tasks` row |
| "X said no" | `status = lost`, `closed_at = now` |
| "X paid the first month" | `status = won`, `closed_at = now`, `mrr_dzd = 20000`, also inserts to `income` |
| "X went silent" | `status = ghosted` |

## Pipeline metrics Faheem tracks

- **Outreach velocity:** outreaches sent / week, by source.
- **Reply rate:** replies / contacted, rolling 30 days.
- **Demo conversion:** demos booked / replies, rolling 30 days.
- **Close rate:** wons / proposals sent, rolling 60 days.
- **Average time-to-close:** days from `first_contacted_at` → `closed_at = won`.

These surface in the Friday review section 1.

## Anti-patterns

- Don't proliferate stages. 9 is enough. If a new state appears, Faheem asks if it fits an existing one before adding.
- Don't track every micro-interaction. The `last_message_sent` field captures the most recent — older history goes in journal.
- Don't auto-mark "won" without payment confirmation. Pipeline stages reflect reality, not optimism.
- Don't surface leads from `lost` or `ghosted` in stale checks. Those are dead.
