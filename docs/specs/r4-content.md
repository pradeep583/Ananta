# R4 spec 2 of 3: Content and library (agent "Content")

Goal: seven short muscle guides, shorter exercise cues (D9), and a pure library query; prove the triceps + lats case. No UI. No new library. No git.
Decisions: docs/decisions.md. Voice: docs/design-system-v2.md section 8. Hard rules: original wording only; no medical claims, no body shaming, no "no pain no gain", no calories or body weight; plain words; every text needs a coach's review (say so in docs/r4-notes.md).

## Files owned (only these)
`lib/content/muscle_guides.dart` (fill `muscleGuides`; keep the class and `guideFor` exactly), `lib/domain/exercises.dart` (cue and movement text only; plus `drawing:` flags only where the Figures agent tells you, see below),
new `lib/domain/library.dart`, new `test/library_test.dart`, new `test/content_test.dart`, `docs/r4-notes.md`.
Not yours: screens, design, figure files, other domain files.

## 1. Muscle guides
For each of the seven `MuscleGroup7` values write `MuscleGuide`: `howToTrain`, `mistake`, `feelIt`, each one line and 12 words or fewer. Example shape (write your own): howToTrain "Pull your elbows down and back, not your hands."
Test (content_test.dart): all seven present; each field 1 to 12 words, no double spaces, ends with a full stop or none consistently; no banned words (reuse the banned-phrase regex style from test/lines_test.dart and add: "no pain", "burn fat", "calorie", "ripped", "shred", "bulk", "skinny", "fat" , "weight loss", "cure", "injury", "heal", "doctor", "diagnos"); each text unique.

## 2. Shorter cues (D9)
Every `cues` entry of every exercise becomes 8 words or fewer, plain, one action each (keep the meaning; keep 3 cues). `movement` sentences used by the figure captions: 14 words or fewer, same meaning. Do not rename exercises, ids, gear, level, muscles, kg or labels (saved data uses the enum names).
Test: for all exercises, every cue 1..8 words and every movement 1..14 words; every exercise has at least one main muscle, a gear and a level; 25 or more exercises exist (there are 63; just assert >= 25).

## 3. Library query (lib/domain/library.dart, pure Dart)
`List<Exercise> exercisesFor(Set<MuscleGroup7> groups, {Set<Gear>? gear})`: exercises whose `main` muscles intersect the union of the groups' muscles (helping muscles do not qualify); filtered by `gear` when given; ordered: more main-group matches first, then Level easy to hard, then label.
Also `Set<MuscleGroup7> groupsOf(Exercise e)` (the groups of its main muscles).
**Required test** (library_test.dart): `exercisesFor({triceps, back})` with all gear includes pushdown, overhead extension, pull-up, lat pulldown and a row (find the enum names by grep: pushdown, overheadExtension, pullUp, pulldown, row), and contains no exercise whose main muscles are only legs (quadriceps, hamstrings, glutes, innerThighs). Also: `exercisesFor({legs})` contains no triceps-only exercise; empty set returns empty; gear filter works; every one of the 63 exercises appears for at least one group or is documented in r4-notes.md.

## Figures coordination
The Figures agent adds poses in lib/figure/moves.dart and may flip a `drawing:` flag on an exercise it finished. It edits only that single line in exercises.dart with a small Edit. You edit cue text lines only. Both use small Edit calls, never a rewrite, never a formatter on exercises.dart.

## Acceptance (run; raw tails max 20 lines)
`flutter analyze lib/content lib/domain test`; `flutter test test/library_test.dart test/content_test.dart test/rules_test.dart test/plan_test.dart test/screen_test.dart` (cue text may appear in screen tests: fix test expectations only if a cue string they match changed; tell me which). Report in 150 words, plus the list of texts needing a coach in docs/r4-notes.md.
