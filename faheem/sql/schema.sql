-- Faheem v2 — SQLite schema
-- Path: ~/.faheem/state.db
-- Initialize: sqlite3 ~/.faheem/state.db < schema.sql

PRAGMA foreign_keys = ON;

-- ============================================================
-- LEADS / PIPELINE
-- ============================================================

CREATE TABLE IF NOT EXISTS leads (
  id INTEGER PRIMARY KEY,
  source TEXT NOT NULL CHECK(source IN ('ameen','agency','hadra','other')),
  name TEXT NOT NULL,
  channel TEXT,                       -- messenger | whatsapp | instagram | email | facebook | other
  vertical TEXT,                      -- textile | electronics | food | cosmetics | etc.
  source_url TEXT,                    -- the FB ad URL or scrape source
  status TEXT NOT NULL DEFAULT 'lead' CHECK(status IN (
    'lead','contacted','replied','demo_booked','proposal_sent','negotiating','won','lost','ghosted'
  )),
  language TEXT,                      -- ar | fr | en
  notes TEXT,
  outreach_variant TEXT,              -- A | B | etc. for testing
  last_message_sent TEXT,
  first_contacted_at TEXT,
  last_contacted_at TEXT,
  closed_at TEXT,
  mrr_dzd INTEGER,                    -- monthly recurring revenue if won
  created_at TEXT DEFAULT (datetime('now')),
  updated_at TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_leads_source_status ON leads(source, status);
CREATE INDEX IF NOT EXISTS idx_leads_last_contacted ON leads(last_contacted_at);

-- ============================================================
-- LIFTS / GYM
-- ============================================================

CREATE TABLE IF NOT EXISTS lifts (
  id INTEGER PRIMARY KEY,
  date TEXT NOT NULL,
  day TEXT,                           -- A (upper push) | B (lower squat) | C (upper pull) | D (lower deadlift)
  exercise TEXT NOT NULL,
  weight_kg REAL,
  reps INTEGER,
  sets INTEGER,
  rpe INTEGER,                        -- 1-10 if Sam reports it
  is_pr INTEGER DEFAULT 0,
  notes TEXT,
  created_at TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_lifts_date ON lifts(date);
CREATE INDEX IF NOT EXISTS idx_lifts_exercise ON lifts(exercise);

-- ============================================================
-- INCOME / EXPENSES
-- ============================================================

CREATE TABLE IF NOT EXISTS income (
  id INTEGER PRIMARY KEY,
  date TEXT NOT NULL,
  amount REAL NOT NULL,
  currency TEXT NOT NULL CHECK(currency IN ('EUR','DZD','USD')),
  source TEXT NOT NULL,               -- salary | agency | ameen | stripe | etsy | other
  client_or_lead_id INTEGER,          -- optional link to leads.id
  note TEXT,
  created_at TEXT DEFAULT (datetime('now')),
  FOREIGN KEY(client_or_lead_id) REFERENCES leads(id)
);

CREATE TABLE IF NOT EXISTS expenses (
  id INTEGER PRIMARY KEY,
  date TEXT NOT NULL,
  amount REAL NOT NULL,
  currency TEXT NOT NULL CHECK(currency IN ('EUR','DZD','USD')),
  category TEXT NOT NULL,             -- ai_tools | gemini_api | apify | personal | food | rent | etc.
  note TEXT,
  created_at TEXT DEFAULT (datetime('now'))
);

-- ============================================================
-- BOOKS
-- ============================================================

CREATE TABLE IF NOT EXISTS books (
  id INTEGER PRIMARY KEY,
  title TEXT NOT NULL,
  author TEXT,
  language TEXT,                      -- en | fr | ar
  status TEXT NOT NULL CHECK(status IN ('queued','reading','finished','abandoned')),
  started_at TEXT,
  finished_at TEXT,
  last_progress_at TEXT,
  progress_pct INTEGER DEFAULT 0,
  notes TEXT,
  takeaway TEXT,                      -- Sam's one-line "what stuck"
  rating INTEGER CHECK(rating BETWEEN 1 AND 5),
  created_at TEXT DEFAULT (datetime('now'))
);

-- ============================================================
-- MOOD
-- ============================================================

CREATE TABLE IF NOT EXISTS mood (
  id INTEGER PRIMARY KEY,
  date TEXT NOT NULL UNIQUE,
  mood_score INTEGER CHECK(mood_score BETWEEN 1 AND 10),
  energy_score INTEGER CHECK(energy_score BETWEEN 1 AND 10),
  note TEXT,
  created_at TEXT DEFAULT (datetime('now'))
);

-- ============================================================
-- TASKS (commitments + open items)
-- ============================================================

CREATE TABLE IF NOT EXISTS tasks (
  id INTEGER PRIMARY KEY,
  title TEXT NOT NULL,
  project TEXT,                       -- ameen | agency | hadra | personal | body
  status TEXT NOT NULL DEFAULT 'open' CHECK(status IN ('open','done','dropped','blocked')),
  source TEXT,                        -- daily_brief | friday_review | sam_added | auto
  due_by TEXT,                        -- ISO date
  done_at TEXT,
  notes TEXT,
  created_at TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_tasks_status_due ON tasks(status, due_by);
CREATE INDEX IF NOT EXISTS idx_tasks_project ON tasks(project);

-- ============================================================
-- DECISIONS (lightweight ADR)
-- ============================================================

CREATE TABLE IF NOT EXISTS decisions (
  id INTEGER PRIMARY KEY,
  date TEXT NOT NULL,
  context TEXT NOT NULL,
  decision TEXT NOT NULL,
  alternatives TEXT,
  reversible INTEGER DEFAULT 1,
  area TEXT,                          -- ameen | agency | hadra | personal | health | money | tech
  outcome TEXT,                       -- filled in retrospectively
  created_at TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_decisions_area_date ON decisions(area, date);

-- ============================================================
-- CONTACTS (people Sam mentions)
-- ============================================================

CREATE TABLE IF NOT EXISTS contacts (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  role TEXT,                          -- client | lead | family | friend | colleague | other
  affiliation TEXT,
  channel TEXT,                       -- whatsapp | messenger | email | etc.
  language_pref TEXT,
  notes TEXT,
  last_mentioned_at TEXT,
  created_at TEXT DEFAULT (datetime('now'))
);

-- ============================================================
-- RESEARCH IDEAS (from research-hunter)
-- ============================================================

CREATE TABLE IF NOT EXISTS research_ideas (
  id INTEGER PRIMARY KEY,
  date_found TEXT NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  source_url TEXT,
  reality_signal_score INTEGER,
  status TEXT DEFAULT 'surfaced' CHECK(status IN ('surfaced','sam_interested','testing','killed','shipped')),
  notes TEXT,
  created_at TEXT DEFAULT (datetime('now'))
);

-- ============================================================
-- HABITS (gym streak, hydration, etc.)
-- ============================================================

CREATE TABLE IF NOT EXISTS habits (
  id INTEGER PRIMARY KEY,
  date TEXT NOT NULL,
  habit TEXT NOT NULL,                -- gym | water_2L | read | review | etc.
  done INTEGER NOT NULL DEFAULT 0,    -- 0 or 1
  note TEXT,
  created_at TEXT DEFAULT (datetime('now'))
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_habits_date_habit ON habits(date, habit);

-- ============================================================
-- VIEWS for common queries
-- ============================================================

CREATE VIEW IF NOT EXISTS v_stale_ameen_leads AS
SELECT id, name, vertical, last_contacted_at,
  CAST(julianday('now') - julianday(last_contacted_at) AS INTEGER) AS days_stale
FROM leads
WHERE source = 'ameen'
  AND status IN ('contacted','replied','demo_booked')
  AND julianday('now') - julianday(last_contacted_at) > 4
ORDER BY last_contacted_at ASC;

CREATE VIEW IF NOT EXISTS v_pipeline_snapshot AS
SELECT source, status, COUNT(*) as n
FROM leads
GROUP BY source, status;

CREATE VIEW IF NOT EXISTS v_gym_streak AS
SELECT
  COUNT(DISTINCT date) AS sessions_last_7,
  MAX(date) AS last_session_date,
  CAST(julianday('now') - julianday(MAX(date)) AS INTEGER) AS days_since_last
FROM lifts
WHERE date >= date('now','-7 days');

CREATE VIEW IF NOT EXISTS v_recent_mood AS
SELECT date, mood_score, energy_score, (mood_score + energy_score)/2.0 AS avg_score
FROM mood
WHERE date >= date('now','-7 days')
ORDER BY date DESC;
