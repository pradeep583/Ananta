# R4 spec 3 of 3: Figures (agent "Figures")

Goal: every exercise figure is either drawn correctly or honestly flagged. Use the existing pose rig; no new library; original art only; no git.
Context: 63 exercises; 8 are text only (benchDip, bulgarianSplitSquat, stepUp, adductorMachine, sidePlank, cableCrunch, birdDog, superman) and plank has no Move; `lateralRaise` has a Move but is flagged `drawing: false` (docs/r0-audit.md 4.3).

## Files owned
`lib/figure/moves.dart` (add Moves), `lib/figure/*.dart` only if a drawing needs it (say why), `tool/figure_sheet.dart`, `docs/mockups/r4-figures-*.png`, `docs/r4-figures.md` (your report file), `test/figure_*` (existing figure tests: add cases only). `lib/domain/exercises.dart`: ONLY the single `drawing:` flag line of an exercise you finished or fixed, with a small Edit call (another agent edits cue text in that file at the same time; never rewrite or format it).
Not yours: anything else.

## Tasks
1. Fix `lateralRaise`: flip its flag to true if its Move renders correctly (look at the sheet); otherwise say why not.
2. Add Moves (start and end keyframe poses on the shared rig, same pattern as the existing entries in moves.dart; read 2 entries first) for as many of the 8 text-only exercises plus plank as you can draw correctly, in this priority: benchDip, superman, birdDog, sidePlank, cableCrunch, stepUp, bulgarianSplitSquat, adductorMachine, plank. Flip each finished exercise's flag.
3. Run `flutter test tool/figure_sheet.dart`, open the sheet PNGs and look at every figure you added and at 10 existing ones (squat, bench, deadlift, row, pulldown, curl, pushdown, pullUp, lunge, plank). Flag any figure that looks wrong (limb through the body, wrong direction, bar floating, impossible joint) in docs/r4-figures.md as: exercise | problem | severity. Do not fix existing figures unless the fix is a one-line pose change you are sure of; list the rest.
4. Original art only: do not copy any other app's illustration. No Solo Leveling look. Figures stay neutral skin, no clothing branding.

## Acceptance (run; raw tails max 20 lines)
`flutter analyze lib/figure test tool`; `flutter test test/figure_*` (whatever figure tests exist; list them), `flutter test tool/figure_sheet.dart`. Existing tests that count exercises with drawings may need their number updated: update only that number and tell me. Report in 150 words: which exercises are now drawn, which are not, flagged figures.
