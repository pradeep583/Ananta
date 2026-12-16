# R4 spec 1 of 3: Map and pages (UI agent)

Goal: the Muscles tab becomes the main navigation: a tappable body map, each muscle group showing its level as a fill, and a muscle page.
Sources: docs/screens-v2.md 4.4 and 4.5 (all states), docs/design-system-v2.md (fill ramp, components), docs/decisions.md (D2 flat, D3 motion, D8 seven groups). No new library. No git.

## Files owned (only these)
`lib/screens/muscles_screen.dart`, new `lib/screens/muscle_page.dart`, new `lib/design/body_map.dart`, `lib/muscle_map.dart` (only to make its existing shapes reusable: export the shape paths and trunk as public constants; the old widgets keep working),
`lib/screens/routes.dart` (add `/muscle/<group name>` only), `test/muscles_test.dart`, `test/shell_test.dart` (small Edit only if the Muscles screen change breaks it), small Edits to `test/screen_test.dart`.
Not yours: tokens.dart, design components other than body_map.dart, exercises.dart, domain, content, figure files.

## Frozen interfaces from the other agents (code against these names; they may not exist for the first minutes: wait and retry, do not create them)
- `lib/content/muscle_guides.dart`: `MuscleGuide {howToTrain, mistake, feelIt}`, `guideFor(MuscleGroup7) -> MuscleGuide?` (exists as a skeleton; text arrives from the Content agent).
- `lib/domain/library.dart` (Content agent): `List<Exercise> exercisesFor(Set<MuscleGroup7> groups, {Set<Gear>? gear})`.
- Existing: `data.muscleLevels` (Map<MuscleGroup7, MuscleLevel>), `data.sets`, `strengthIndex`/`beforeAfter` in lib/domain/muscle_stats.dart, `Tokens.fill(int step)`, `MuscleGroup7`, `AkBar`, `Ico`, `AkPanel`, `MuscleCard`.

## Body map (lib/design/body_map.dart)
`BodyMap({required Map<MuscleGroup7,int> steps /*0..4*/, required ValueChanged<MuscleGroup7> onTap, bool flat = false})`: front and back views with a Front / Back switch (a segmented control built from existing design pieces).
Draw with the real region shapes already in lib/muscle_map.dart (12 `Muscle` regions) mapped to the 7 groups through `MuscleGroup7.muscles` (D8). Fill each region with `Tokens.fill(step)`, outline in `control`; hit-test taps with `Path.contains`; each group is one
`Semantics` button ("Chest, level 3"). `flat` (game off or calm) = outlines only, still tappable. No gradient, glow or shadow. A fill step comes from the muscle level: 0 when the group has no sets ever, 1 level 1 with sets, 2 level 2, 3 level 3 to 4, 4 level 5 or more (write it as a pure function with a unit test).
Regions that are too thin to tap reliably get a generous hit slop (at least 48 dp tall around the region centre).

## Muscles screen
Title "Muscles", one line "Tap a muscle to see its page". BodyMap on top, then the seven `MuscleCard` rows (the accessible alternative; same taps). Empty: no fills, line "Your first sets fill the map." Loading: `Skeleton` body. Error: map drawn, levels "-". Large text: the list is the main path and the map scales down but stays visible.
Game off or calm: outline map, rows show names only.

## Muscle page (`/muscle/<MuscleGroup7.name>`)
Back link "Muscles"; title (group label); level badge and `AkBar` ("62 of 100 sets to level 6", from `MuscleLevel`); three one-line blocks from `guideFor`: "How to train it", "Common mistake", "You should feel it in"; the Exercises list from `exercisesFor({group}, gear: user's gear)` (icon of the kit, name, level icon, chevron; tap opens `/exercise/<id>`); a growth line from `beforeAfter(...)` for 4 weeks ("+5 kg in 4 weeks", hidden when null or not positive; a fall is never shown). Empty (no sets): level 1, bar at 0, growth hidden. Large text: rows wrap. Game off: no level or bar.
Labels 8 words or fewer; guide lines come from content as written.

## Acceptance (run; raw tails max 20 lines)
1. `flutter analyze lib test` no issues in your files. 2. `flutter test test/muscles_test.dart test/shell_test.dart test/screen_test.dart`: pass. muscles_test: fill-step function; tapping Legs opens its page; the page lists exercises, none outside the group's main muscles; game-off shows outlines; 200% text, dark, reduced motion, Chalk and Mitti build without overflow;
the seven rows exist; Semantics label on a region.
3. Grep your files for BackdropFilter, Gradient, BoxShadow and text-glyph icons: none. Report in 150 words. Out-of-scope issues: one line in docs/issues.md.
