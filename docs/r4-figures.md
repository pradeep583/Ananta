# R4 figures report

Sheets: `docs/mockups/r4-figures-new.png` (all post-legRaise figures, start and bottom side by side) and
`docs/mockups/r4-figures-core.png` (squat, bench, deadlift, row, pulldown, curl, pushdown, pullUp, lunge, plank,
lateralRaise). Everything below marked "seen" was read from those sheets.

## Now drawn (flag set to true)
benchDip, superman, birdDog, cableCrunch, stepUp, bulgarianSplitSquat. Plank was already drawn (rig, not a Move).

## Not drawn
- lateralRaise: flag stays false. A side view cannot show the arm moving out sideways; its Move is the same
  forward swing as frontRaise (seen), so it would be a wrong picture.
- sidePlank: the side-on rig cannot show a body lying on its side (hip lift is in the frontal plane).
- adductorMachine: legs move apart and together, again in the frontal plane.

## Rig changes (why)
`Move` gained `backFoot` (start and end of the far foot), `backTurn` and `footTurn`. Step-up and the Bulgarian
split squat need a second leg (trailing foot, rear foot on a bench), and kneeling or prone feet must point back
along the floor, not down through it. `rig.dart` draws the existing lunge back leg for any Move with `backFoot`.
Existing figures are unchanged.

## Flagged existing figures (exercise | problem | severity)
- lateralRaise | draws a front raise, wrong for the name | high (kept off)
- deadBug, legRaise, gluteBridge | foot angle follows the shin, toes point up or down oddly (seen, small) | low
- pulldown | bar is a small dot on the cable, no visible bar width | low
- squat, bench, deadlift, row, curl, pushdown, pullUp, lunge, plank | no limb through body, bar floating or
  impossible joint seen | none
