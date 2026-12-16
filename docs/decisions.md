# Ananta decisions

Set by the owner on 2026-12-15 (R1 brief). A decided item is **not reopened or asked again**. Changing one
needs the owner to say so. Source of each row: the owner's R1 brief, section 2. IDs match
`docs/r0-audit.md` section 1.

| ID | Decision |
|----|----------|
| D1 | Food is only pre and post workout meal choices. No calories, grams, macros, body weight or whole-day tracking. (CLAUDE.md still says "food is portions"; the owner edits that file. Until then this table wins for the redesign.) |
| D2 | **Clarified 2026-12-16 (owner):** No glass, blur, glow or gradient (an optional switch only; off by default). Tonal surfaces are flat and allowed: cards, a hero card and pill controls separated by tone, with no shadow. |
| D3 | Page moves are 380 ms in and 240 ms out. Micro motion is 300 ms or less. Level-up: one step, 1 s or less, once, no elastic, no looping rays. **Amended 2026-12-16 (owner):** critically damped springs (no overshoot, no bounce) are allowed for interaction motion (press release, sheets, segmented thumb, set confirm) and a shared-element transition (Hero); settle time 300 ms or less. |
| D4 | e1RM and personal records are display only, never XP. |
| D5 | A failed set earns normal XP. It only changes the next suggestion. |
| D6 | One cosmetic per rank step, shown in You. Nothing is locked behind levels. |
| D7 | Keep the 365 daily lines as "Tips" (off by default). Build 60 to 80 sourced facts in R6, each sourced in `docs/facts-sources.md`. Drop any fact without a source. |
| D8 | The UI shows 7 muscle groups (Back = lats + upper back). Saved enums (`Muscle`, `Group`) are unchanged. |
| D9 | Shorten exercise cues. Keep "Needs coach review". |
| D10 | **Revised 2026-12-15 (owner):** ranks use standard-game names that anyone understands: Bronze, Silver, Gold, Platinum, Diamond (same level thresholds as before). The old akhada names (Naya, Shagird, Pattha, Pehlwan, Ustad) are retired. The "working names" label is dropped. |
| D11 | The app is for people 18 and over. |
| D12 | Leave the leftover folder under `.claude` alone. |

## Standing rules (unchanged)

Original art and text only. No Solo Leveling IP. The game has an off switch. XP and levels never decrease.
No streak loss and no punishment. "Weight progress" means lifting load only. Ask before adding any library,
noting its size and licence. Do not touch git unless the owner says to.

## Notes that follow from these decisions (not new decisions)

- D2 supersedes the glass parts of `DESIGN_BIBLE.md`. Where they disagree, flat wins.
- D3 resolves the audit's motion conflict: current page times (380 in / 240 out) already match.
  The level-up animation (1.1 s, elastic pop, rays) does not match and changes in R7.
- D8 means Back is a UI group that maps to `Muscle.lats` and `Muscle.upperBack`. Lower back stays in Core.
- D11 removes the age question in `docs/ui-principles.md` section 8.

## Added 2026-12-15 (owner request during R5)

| ID | Decision |
|----|----------|
| D13 | Users can choose an accent colour in Settings > Look (independent of the Chalk / Mitti style). Choices: Orange, Saffron, Teal, Blue, Green. No purple. Every choice must pass the contrast rules in all style and theme combinations. Default: Orange for Chalk, Saffron for Mitti. |
| D14 | More motion is allowed inside D3 (micro motion 300 ms or less, transform and opacity only, reduced motion respected). A small drawn loader may loop only while something is loading. |

## Added 2026-12-16 (owner: "Yes, all five")

| ID | Decision |
|----|----------|
| D15 | Chalk and Mitti both stay selectable. Chalk+ (tonal cards, hero per screen) becomes Chalk's look; Mitti stays the rounder alternative. |
| D16 | The seven muscle icons may use a filled highlighted region on a small body (a solid fill is allowed for these seven only). |
| D17 | A dedicated task draws one clean body (front and back) and restyles the exercise figures to match. |

## Added 2026-12-16 (owner: pause R-phases, run S1)

| ID | Decision |
|----|----------|
| D18 | Amends D2 (and D13/D15). Dark-first, game-like look; content stays calm. Earned or active things (rank emblem, XP bar fill, a trained muscle) may glow or animate, 300 ms or less per step. No gradients on surfaces, no glass or blur. Original HUD-style panels, bold condensed type, no franchise names, art or terms. One look only: the Chalk/Mitti/accent options are dropped for now (hidden, code kept until S2). R-phases (theming, accent, body art, icons) are PAUSED. |
| D19 | The weekly planner is the product's core. Everything else serves: plan, train, growth. |
| D20 | Personalisation is on-device and rule-based. The app says so. No cloud, no AI claims. |
| D9 (amended) | Every "Needs coach review" label is removed from the app UI and replaced by a sourced suggestion ("Why this?"). Where no source can be verified, the text says "General guidance", never an invented citation. |

| D3 (v21 note, owner) | The bar / XP fill takes 400 ms (the one micro motion above 300 ms). Page push 380/240 slide+fade with NO drift or dim of the page below; sheet 260 ms rise; tab crossfade 160 ms; list stagger 40 ms. |

## D21 (2026-12-16): name, planner-led Today, three small changes
- **Name:** the app is called **Ananta** (owner's choice, "for now"). Only visible text changed (launcher label, intro wordmark, Setup, About). The package id `app.akhada.akhada`, the database file `akhada.sqlite` and Dart class names keep "akhada" on purpose: renaming them would stop updates installing over the old app and would hide saved data. The page "Your akhada" is now "Your ground".
- **Today follows the planner (finding F2):** unless the user picks a routine day or muscles by hand, Today offers the week planner's next day, with the planner's minutes and reason. The routine rotation (`planFor`) is the fallback and the manual path. When the planned day is not today the hero says "Next planned · Thu".
- **"Back to my heavy weight" (F4):** after a lighter week the aim follows the last session. If a heavier working weight was lifted in the last 8 weeks (not a warm-up, not a Too heavy set), Session offers one tap, "Back to 30 kg". A suggestion only; nothing is forced.
- **Rating name (F6):** the fourth rating is now **Too heavy** (was "Failed"). The meaning is unchanged (D5: it earns normal XP). Internal enum name stays `failed`.
- **Abandoned workouts (F5):** sets earn their 10 XP at once; only the 100 session bonus needs a finished workout. XP still never decreases.
- **Add an exercise** is one row on the Change day sheet.
- **Held:** customisation (weekly targets per muscle, training days, kg/lb, reminders, rest default) waits until the overall build is complete; Core strength index and a gentler first day after 14+ days away are deferred.
