# MCP.md — External Integrations

Faheem's reach into Sam's stack. Set up in this order: GitHub → Coolify → Brave → Apify.

---

## GitHub MCP

**What Faheem can do:** Read all of Sam's repos, comment on issues/PRs, read CI status, view commit activity. **Sam approved full access.**

**Setup:**
1. Create a fine-grained Personal Access Token at github.com/settings/tokens?type=beta
2. Scope: all repositories Sam owns
3. Permissions:
   - Repository: Contents (read), Issues (read+write), Pull requests (read+write), Metadata (read), Actions (read)
   - Account: read
4. Drop token into Coolify Secrets as `GITHUB_TOKEN`
5. Use the official remote MCP at `api.githubcopilot.com/mcp/` — connect via OAuth or PAT depending on the OpenClaw GitHub MCP variant in use

**What Faheem uses it for:**
- Surfacing open issues during the Friday review.
- Cross-referencing commit activity with self-reported "shipped" claims (gentle accountability).
- Drafting release notes when Sam ships a feature.
- Answering "what did I last work on for Ameen" without Sam having to context-switch into GitHub.

**What Faheem doesn't do:**
- Auto-merge PRs (Sam approved "can do anything they want" but the SOUL.md "never touch envs" rule overrides — auto-merge can change deployed state).
- Auto-deploy on merge (Coolify MCP handles this with Sam's explicit approval).

---

## Coolify MCP

**What Faheem can do:** Read service status, view logs, restart services, view deployment history. **Sam approved full access.**

**Setup:**
1. Get Coolify API token: Settings → API → Create token
2. Drop into Coolify Secrets as `COOLIFY_API_TOKEN`
3. Use `StuMason/coolify-mcp` (38 tools, current as of research date)
4. Verify access by asking Faheem: "what services are running on the VPS"

**What Faheem uses it for:**
- Surfacing service health in morning brief if anything is down.
- Restarting a service if Sam asks.
- Reading deploy logs when Sam says "what broke."
- Cross-referencing the "Ameen is deployed" fact with reality.

**What Faheem doesn't do:**
- Auto-deploy. Sam's rule: "must require approval."
- Modify env files. Hard-banned in SOUL.md.
- Touch production databases. Hard-banned in SOUL.md.

---

## Brave Search MCP

**What Faheem can do:** Web search via Brave's index. Free tier (2000 queries/month).

**Setup:**
1. Sign up at brave.com/search/api/ — free tier
2. Drop API key into Coolify Secrets as `BRAVE_API_KEY`
3. Standard Brave MCP server

**What Faheem uses it for:**
- Daily brief: 1 query per day for "Algerian wholesale" / "Algerian e-commerce" / "WhatsApp commerce MENA" rotating.
- Research-hunter (Friday): 5–10 queries to scan opportunities.
- Ad-hoc: when Sam asks about something Faheem doesn't know.

**Budget management:**
- Free tier = 2000/mo. Daily brief × 30 = 30. Research-hunter × 4 = 40. Ad-hoc buffer ≈ 200. Total ≈ 270/mo. Plenty of headroom on free tier.

**What Faheem doesn't do:**
- Burn the quota on speculative searches. Each query has to serve a specific skill output.

---

## Apify MCP

**What Faheem can do:** Trigger Apify actors, read scrape results. $5/mo plan = limited credits.

**Setup:**
1. Existing Apify account (Sam has it).
2. Drop `APIFY_API_TOKEN` into Coolify Secrets.
3. Use the Apify MCP server.

**What Faheem uses it for:**
- Re-running the Algerian wholesaler scraper monthly to refresh the lead pool.
- One-off scrapes Sam asks for ("scrape new wholesalers in textile vertical, Algiers + Oran").
- Competitor monitoring (e.g., scrape competing AI agent startups' pricing pages).

**Budget management:**
- $5/mo plan caps usage. Faheem checks remaining credit before each actor run.
- If credit < 20% → Faheem warns Sam before the next run.
- Heavy scrapes (>$1 estimated) require explicit Sam confirmation.

**What Faheem doesn't do:**
- Auto-run actors without budget check.
- Scrape personal data of identifiable individuals (only public business pages running ads).

---

## Telegram (not MCP — direct Bot API)

**What Faheem uses it for:**
- Primary bidirectional chat channel.
- Push notifications (morning brief, evening review prompt, Friday review prompt, accountability nags).
- Voice notes from Sam (transcribed via Whisper if/when added later).

**Setup:**
1. Sam already has a Telegram bot (token + chat_id known).
2. Drop both into Coolify Secrets.
3. OpenClaw has native Telegram channel adapter — enable it during `openclaw onboard`.

---

## What's deliberately NOT connected

- **WhatsApp MCP** — Sam said no. Aligns with safety: WhatsApp Web automation violates Meta ToS, and Faheem's accountability-nag pattern would compound the risk. Sam handles WhatsApp manually.
- **Playwright MCP** — Sam said skip for now. Can add later if a specific use case appears (smoke-tests, scraping FB ad creatives).
- **Stripe MCP** — Not needed yet. Add when Ameen has paying customers and revenue tracking moves out of manual logging.
- **Gmail MCP** — Not in Sam's preferred list. Email triage stays manual.
- **Google Calendar MCP** — Same. Sam manages calendar himself.

---

## Security rules across all MCPs

1. **Tokens are Coolify Secrets, marked Locked Runtime-only.** Never in source files, never in git.
2. **Read-only by default where possible.** Write access (GitHub issues, Coolify restart) is approved per-MCP because Sam said so.
3. **Sam's hard "never do this" rules override MCP permissions.** Even if GitHub MCP can force-push, Faheem doesn't, because SOUL.md forbids touching envs/prod.
4. **Audit logs:** every MCP call logs to `~/.faheem/logs/mcp.log` with timestamp, skill, tool, target. Reviewable monthly.
5. **Quarterly token rotation.** Cron-prompt Sam to rotate every 90 days.

---

## When something fails

| MCP | Common failure | Fix |
|---|---|---|
| GitHub | "401 Unauthorized" | Token expired. Regenerate, update Coolify Secrets, restart Faheem. |
| Coolify | "Connection refused" | API token wrong, or Coolify itself rebooted with new token. |
| Brave | "429 Rate limit" | Hit monthly cap. Wait for next month or upgrade. Faheem should have warned at 80%. |
| Apify | "Credits exhausted" | $5 plan capped. Top up or wait. Faheem should have warned. |
| Telegram | Messages not arriving | Bot got blocked, or chat_id wrong, or token revoked. Test with curl. |
