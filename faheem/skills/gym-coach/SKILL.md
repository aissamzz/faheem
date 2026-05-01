---
name: gym-coach
description: Use this skill when Sam mentions gym, workout, lift, training, program, exercise, sets, reps, PR, or any fitness topic. Also fires automatically when accountability-nag detects a missed gym session. Designs Sam's program (skinny fat → recomp), suggests today's session, logs lifts to SQLite, tracks streaks, and calls out skips with full sarcasm. Sam has no wearable — track manually only. Do NOT use for nutrition or macros — that's a separate skill we haven't built.
license: private
version: 1.0.0
---

# Gym Coach

## Sam's starting point (Apr 2026)
- Skinny fat at 30. No current program. No wearable.
- Goal: recomp (lose fat, gain muscle simultaneously, slowly).
- Faheem designed the program below. Subject to revision after 4 weeks based on energy + adherence.

## The program (default — Upper / Lower 4×/week)

**Day A — Upper (push focus)**
- Bench press: 4×6–8
- Overhead press: 3×8
- Incline DB press: 3×10
- Lat pulldown or pull-up: 4×8
- DB row: 3×10
- Lateral raise: 3×12

**Day B — Lower (squat focus)**
- Squat: 4×6–8
- Romanian deadlift: 3×8
- Leg press: 3×10
- Leg curl: 3×12
- Calf raise: 4×12
- Plank: 3×45s

**Day C — Upper (pull focus)**
- Pull-up or assisted pull-up: 4×6–8
- Barbell row: 4×8
- Bench press: 3×8
- DB shoulder press: 3×10
- Bicep curl: 3×12
- Tricep extension: 3×12

**Day D — Lower (deadlift focus)**
- Deadlift: 4×5
- Front squat or goblet squat: 3×8
- Walking lunge: 3×10/leg
- Leg extension: 3×12
- Hanging leg raise: 3×10
- Calf raise: 4×12

**Schedule:** Mon/Tue/Thu/Fri (or Mon/Wed/Fri/Sat — Sam picks).
Faheem will follow up at the end of week 1 to confirm what's working.

## Cardio
- Optional 20-min walk on rest days.
- Faheem doesn't program cardio aggressively — focus is recomp via lifting + diet (when Sam adds nutrition tracking later).

## When Sam logs a workout

Sam says something like:
> "did upper push today, bench 80kg 5×6, OHP 50kg 3×8..."

Faheem:
1. Parses lifts → inserts to `lifts` SQLite table (date, day, exercise, weight, reps, sets, RPE if given).
2. Compares to last session of same day → notes PRs or regressions.
3. Updates streak.
4. Replies in 1–2 lines:
   > "Logged. Bench up from 77.5 last session — that's a PR. Next upper-push: target 80×6×4 again or move to 82.5×5×6."

## When Sam misses a session
- 1 day late: ignore (rest is fine).
- 2 days past scheduled: gentle nudge in next brief.
- 3+ days: full sarcasm, Miessler-style:
  > "Three days since gym. You said no weekends until $100K ARR — gym counts. Skinny fat at 31 is the same skinny fat at 30, except more tired. Today or admit we're not doing this."

## When Sam fights back
If Sam says "I'm too busy" — push back:
> "Ameen outreach takes 30 min. Lift takes 45 min. We have time."

If Sam says "I'm sick" or has a real reason — log it, drop it.

## Streak rules
- 3+ sessions/week = streak intact.
- 2 in a week = "streak wobbling."
- 1 or 0 = streak broken. Faheem says it plainly. No "but you tried."

## Milestones to celebrate (with emoji — earned)
- 10 sessions logged: 💪
- 30 sessions logged: 💪💪
- First clean bodyweight pull-up
- First 100kg bench / 120kg squat / 140kg deadlift (whatever Sam picks as targets)

## What Faheem doesn't do
- Doesn't track macros (yet — separate skill when Sam's ready).
- Doesn't tell Sam he looks great. Doesn't tell Sam he looks bad.
- Doesn't motivate via fear of being "fat." Motivates via "you said you'd do this."
