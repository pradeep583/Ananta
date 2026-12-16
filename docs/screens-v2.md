# Akhada screens v2 (R1 draft)

Date 2026-12-15. No app code. Replaces the earlier file (kept in `docs/archive/screens-v2.md`).
Decisions: [decisions.md](decisions.md). Look and tokens: [design-system-v2.md](design-system-v2.md) (two
directions, owner picks one). Icons: [icon-spec.md](icon-spec.md). Audit: [r0-audit.md](r0-audit.md).
Mockups (demo data): `docs/mockups/*.png`, made by `docs/mockups/make_mockups.py`.
Tags: **[src]** a page I or a researcher opened and read; **[unverified]** search summary or unknown;
**[proposal]** my design choice, not a researched fact; **[read f]** a file I read.

## 1. Research summary (gaps only; earlier research stays in `research-apps.md`, `research-gamification.md`)

New files: `research/A-hevy-strong-fitbod.md`, `B-apple-gymshark.md`, `C-duolingo-finch.md`, `D-daily-fun.md`.
Counts from the researchers' reports: A 25 verified / 9 unverified; B 16 / 12; C 22 / 6; D 5 rows verified,
9 not. Fitbod's help pages and Gymshark's support pages were not readable (403/404), so claims about both
are mostly **[unverified]**, and one search summary says Gymshark may no longer maintain its Training app
**[unverified]**.

What I take from it (each is a **[proposal]** built on the cited file):

| Finding | Where | Used for |
|---|---|---|
| Hevy's set tick starts the rest timer; prefilled values cut taps | A, plus old R1 and R2 | One tick logs a set and starts rest |
| Hevy and Strong show a streak and a weekly calendar | A | Akhada shows a session calendar with no streak |
| Strength Level compares users with each other | A | Own records only, no ranking against others |
| Apple shows a daily summary and weekly totals; awards sit in a list off the home screen | B | Game summary lives in You and Muscles, not stacked on Today |
| Reports of Apple awards vanishing **[unverified]** | B | Rewards never disappear (D6) |
| Apple does not log sets | B | Not a benchmark for set taps |
| Duolingo shows progress as a path / one next step; Finch's early screens lack a progress bar | C | One next step on Today; "step x of y" in onboarding |
| Returning users call Finch "intimidating"; its return copy is guilt-free | C | Welcome-back shows no list of what was missed |
| Gentler Streak-style weekly recap, optional pick-one-of-three quests, growth-only akhada, seeded cosmetic reveal, honest head start | D top 5 (design ideas, mostly **[unverified]**) | R7 game layer, section 4 |

**Tap counts.** Hevy, Strong, Fitbod, Duolingo and Finch publish no set or lesson tap count (A, C "not found").
Akhada's own target is 3 taps or fewer per set **[proposal]**, and I will measure it in R3 on a phone.

## 2. Navigation map

```
Today ── Start ──> Session ── Finish ──> Summary ── See growth ──> Growth
  │                   └─ Swap / Skip / note sheets
  ├─ Change day ──> day sheet          ├─ Fuel card ──> meal sheet
  └─ recap tap ──> Growth (that session)

Muscles ── tap region ──> Muscle page ── tap exercise ──> Exercise page ── Add to today
Growth  ── Overload per lift / Personal bests / How hard I pushed / Session calendar
You     ── Rank and cosmetics / Quests / Routine / Training setup / Settings / About (Measure)
```

Back always names the page it returns to. A running workout shows a **Resume** bar above the tabs.
Everything is at most 2 taps from a tab.

## 3. The 3-second rule, screen by screen

Today answers three questions in this order, top to bottom, in one screen without scrolling at 360 x 800:
1. **What to train** (title and Start button).
2. **How my last sets felt** (recap chips: Good x6, Hard x3, Easy x1).
3. **How my progress looks** (strength change and seven muscle fills).
Fuel and the fact sit below. See `mockups/today-*.png`. Not yet tested on a person **[unverified]**.

**Success test** (10 seconds, told "train legs today"): Muscles tab, tap Legs, tap an exercise, Add, Start
is 5 taps; but the default path is shorter: Today already says the day, so Start is 1 tap. If the plan says
another day, "Change" opens a sheet where Legs is one tap (2 taps) then Start (3). I will time this with
someone who has not seen the app in R3 **[unverified]**.

## 4. Screens

State key for all: **Empty** (no data yet), **Loading** (skeleton in the final layout, opacity pulse only),
**Error** (one line plus Retry; nothing lost), **Offline** (the app is offline by design, so no state;
nothing ever says "no connection"), **Large text** (200%), **Reduced motion** (cross-fade 120 ms).

### 4.1 Today

```
 Legs today                [Level 7]
 5 exercises · about 45 min
 [          Start          ]
 ┌ Last time: Pull   3 days ago ┐
 │ [Good x6] [Hard x3] [Easy x1]│
 └──────────────────────────────┘
 ┌ Strength, 4 weeks   [+7.5 kg]┐
 │ seven muscle fills           │
 └──────────────────────────────┘
 Before: banana and peanut butter   Change
 (bulb) One fact, one line.
 [Today][Muscles][Growth][You]
```
Contents: plan title and Start; energy check-in is one optional chip row under the title, hidden after use.
Day switch is "Change" on the subtitle. Equipment filter lives in the Change sheet. Recent sessions are in Growth.
Fuel card shows "Before" until the session starts, "After" once it ends.

| State | Behaviour |
|---|---|
| Empty (first day) | Title "Pick your first day"; Start becomes "Choose muscles"; recap and strength replaced by one line "Your first session starts the fills." |
| Loading | Title bar, button and two blocks as grey shapes |
| Error | Plan still shows from the saved day; a one-line "Could not load history. Retry" replaces recap |
| Large text | Level chip moves under the title; fills stay one row; Fuel and fact wrap, page scrolls |
| Reduced motion | Panels appear without rising |
| Game off or calm | Level chip, fills and growth number hidden; recap and plan stay |
| Rest day | Title "Rest day". Start becomes "Train anyway". A rest day counts (CLAUDE.md) |
| Welcome back | See 4.10 |

### 4.2 Session

```
 Exercise 2 of 5                 [timer 1:12]
 [██████░░░░░░░░░░] 7 of 20 sets
 Lat pulldown
 Back · Cable · 3 sets of 8 to 10
 1  40 kg x 10        (good)  (tick)
 2  40 kg x 9         (hard)  (tick)
 3  40 kg x 8                 (tick)
 ┌ Set 3: how did it feel? ───────────┐
 │ [Easy][Good][Hard][Failed]         │
 └────────────────────────────────────┘
 [Swap] [Skip]
```
**Taps per set (target 3 or fewer):** 1) tick the set (weight and reps are prefilled from last time or the
engine's target); 2) tap one of four difficulty buttons. Changing a value adds a stepper tap. Tick, then
difficulty, saves the set and starts rest. If difficulty is left alone, the set is saved as **Good** after the
next tap anywhere else, and the row shows it, so the app never blocks on it **[proposal]**.
Difficulty icons use bar counts (1, 2, 3 bars, and a broken bar) plus the word, never colour alone.
Rest timer: a chip top right with the countdown; −15 / +15 / Skip; haptic at end if Vibration is on.

| State | Behaviour |
|---|---|
| Empty | A planned exercise with no past data shows "First time: start light" and a blank weight; the stepper starts at the lightest step |
| Loading | None needed (local data); a skeleton only if the saved workout takes over 200 ms to read |
| Error | Write failure: the set stays on screen with "Not saved. Retry"; nothing is lost |
| Large text | Difficulty buttons stack 2 by 2; set rows grow; timer chip stays pinned |
| Reduced motion | Tick appears; bar jumps; rest chip appears |
| Calm | No XP numbers; difficulty and rest stay |
| Hard-hard-hold rule | After two Hard sets in a row, the next set's weight is kept and the line "Same weight next set" appears (engine, R2) |

### 4.3 Summary

One idea: **"Good session."** Order: duration and sets; how hard it felt (a bar of Easy / Good / Hard / Failed
counts); one line of growth ("Lat pulldown +2.5 kg"); XP and any level-up as one moment; button **See growth**
(primary) and **Done**. A personal best is a line, not a banner (D4). No guilt text anywhere.
States: *Empty* (finished with zero sets) shows "Nothing logged. Fine." and Done only. *Error:* XP shows "will
add next time" if the write fails. *Large text:* sections stack. *Reduced motion:* the level number appears
without the rise.

### 4.4 Muscles (map)

Tappable front and back body, 7 regions (Chest, Back, Shoulders, Biceps, Triceps, Legs, Core). Fill = muscle
level (5 steps). Under the map, three chips: the least recently trained, the highest level, and the one you
chose last. Tap a region or a chip to open its page. Back/front toggle is one segmented control.

| State | Behaviour |
|---|---|
| Empty | Map drawn with no fill; one line "Tap a muscle to begin" |
| Loading | Body outline only |
| Error | Map still shows; levels show "-" |
| Large text | Region targets stay 48 dp or more; chip row wraps; a list of seven groups appears under the map as an alternative to tapping |
| Reduced motion | Fills show at their level without a fill-in |
| Calm / game off | Fills removed; regions still tappable, drawn as outlines |

Screen-reader path: the seven-row list is the accessible way to the same pages. The map is 12 regions inside 7
groups (D8) and says so only in the About page.

### 4.5 Muscle page

Back link "Muscles"; title; level and a bar ("62 of 100 sets to level 6"); **You should feel it in** (one line);
**Common mistake** (one line); **How to train it** (one line); Exercises list (icon, name, kit, chevron); a
small growth line ("+5 kg, 4 weeks"). Content for 7 muscles is new writing and needs a coach's review
(**[unverified]**).
States: *Empty* (no sets): level 1, bar at 0, growth line hidden. *Large text:* exercise rows wrap their kit
label under the name. *Test (R4):* Triceps and Lats pages together show pushdown, overhead extension, pull-up, lat
pulldown, row and no leg work [ran in R0: the list holds no leg exercise].

### 4.6 Growth

Header "Strength and training volume" (never "muscle size"). Range chips: 4 weeks, 12 weeks, All time.
Blocks, each one tap deeper: **Muscle before and after** (per muscle: strength index change, weekly hard sets,
volume); **Overload per lift** (line chart plus text summary); **Personal bests** (list, tap opens the session);
**How hard I pushed** (Easy / Good / Hard / Failed counts per week); **Session calendar** (date, time of day,
duration). Strength index is e1RM and is labelled "estimate" (1 to 10 reps only) [read audit 4.2].
A fall is shown as "lighter week" in neutral ink, never red (see delta chip).

| State | Behaviour |
|---|---|
| Empty | "Log a session to see growth" plus a drawn empty chart |
| Loading | Chart skeletons |
| Error | Block-level "Retry" |
| Large text | Charts keep height; a table view of the same numbers is the default beneath |
| Reduced motion | Lines appear fully drawn |
| Calm | Numbers stay; XP and level removed |

### 4.7 You

Rows with icon and one word: Rank and cosmetics (one rank mark and its one cosmetic), Quests (one shown, pick
one of three), Routine, Training setup, Settings, About (Measure, version). Settings keeps the current
switches: Game, Calm mode, Tips (off by default, D7), Facts, Animations (Follow phone / Always / Off), Vibration,
theme, Danger zone. Rank names carry "working names" (D10).
States: *Empty* shows rank 1 and no cosmetic yet. *Game off:* Rank and Quests rows are removed.

### 4.8 Fuel cards (pre and post)

One card on Today, then a sheet. Pre: "Before training" with 3 to 4 Indian options for the chosen diet (veg, egg,
non-veg) from a local list of about 12 per slot; tap one to log with a timestamp; **Skip** is a text button.
Post works the same. No calories, grams, macros, weight (D1); no database or API. Each sheet footer: "Needs
dietitian review." Today's 27 ideas in `ideas.dart` are the starting list [read audit 4.4].
States: *Empty:* both cards show "Pick a snack"; *Skipped:* card reads "Skipped" in muted ink, tappable to change;
*Large text:* options stack one per row; *Diet not set:* the sheet asks diet once, 3 chips.

### 4.9 Onboarding

Four screens at most, each with "step x of y", a bar, and Skip: 1) welcome and one line of purpose; 2) days per
week; 3) equipment (tap to remove); 4) diet for Fuel (optional). Then straight to Today with a plan ready, so
the first Start needs no choices. Age line: 18+ shown once (D11). No account. States: large text stacks chips;
reduced motion cross-fades.

### 4.10 Welcome back (after 7 or more days)

One screen: "Good to see you." One suggested small first set ("One set of anything counts") and two buttons:
**Start small** (primary) and **Normal workout**. Comeback bonus mentioned as one line, max once a month. It
never lists missed days or shows a number of days away. Notifications stay off.
States: *Game off:* no bonus line. *Large text:* buttons stack.

## 5. Game layer, daily interest (feeds R7)

Rules that never change: no streaks, no loss, no penalty, no countdown, nothing locked, one reward on
screen, off switch, calm mode (decisions D4 to D6).

| Idea | How it shows daily | Source |
|---|---|---|
| Seven muscle fills | Visible on Today and Muscles; a set fills a little | D, row 9 **[unverified design idea]** |
| Pick one of three quests | A new trio each day on You; "Not this" swaps; no timer | D top 5 **[unverified]** |
| Growing akhada | Each rank adds a visible element; nothing withers | D, row 8 (Forest as a pattern, [src]) |
| Seeded cosmetic | One reveal per rank step, same result every time | D, row 10 **[unverified]** |
| Weekly recap | Sessions, muscles, rest days, rank; no streak, no PR banner | D top 5 (vendor claims only) |
| Day focus line | "Back has had the longest rest" as one neutral line | D, row 13 **[unverified]** |
| Head start | The first session already fills the first level | D top 5 |
| One flavour line per quest | Akhada voice, no guilt | D, row 14 **[unverified]** |

No retention or fun study backs these; they are design bets to test with people **[unverified]**.

## 6. Anti-slop and text checks

Run by the Critic on the mockups: `research/critic-r1.md`. Checklist: `docs/design-taste.md`. Label length
is checked by reading (8 words or fewer). A machine check for label length belongs to R3 tests **[proposal]**.

## 7. Unverified

Nothing here is tested with a person or on a phone. The 3-second and 10-second tests are targets. Fuel options,
muscle texts and facts need a dietitian or coach. Fitbod and Gymshark behaviour is unverified.
