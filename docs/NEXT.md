# NEXT (written 2026-12-16, v20 built; quota low)

## Current state
- v20 = S1 planner: engine (lib/domain/planner, 51 tests), This week + Why this? + Adjust, coach-review labels removed, Style/Accent hidden (D18).
- [ran] analyze: No issues found. [ran] test: +639 all passed. [ran] build: release/akhada-v20.apk (arm64, 18.75 MB, versionName 20.0.0) and -32bit.
- Decisions D1 to D20 in docs/decisions.md. Evidence: docs/research/evidence.md (48 h gap, rest times, set tiers NOT supported: shown as "App default, adjustable").
- Nothing seen on a phone or emulator since v19. Owner will test v20 on the phone.

## Known issues (not fixed)
- BUG: Adjust/any bottom sheet shifts the page behind it left; title clipped ("eek"). Reported by owner, not yet reproduced in a test.
- v19 look defects not re-checked: Session dead space and covered rows, empty Chest bar on Muscles, tab labels touch at 200% text, blocky body hands/feet.
- Rating row sits below the fold at 200% text on Session (test only scrolls).
- Look is flat/muddy brown hero; chips are black pills; text-glyph icons remain in places.
- Emulator was left running by an earlier agent (still using memory).
- Learning rules need N sessions: unproven on real data. Nutrition/Fuel is on hold (D1; dishes unverified).

## Single next task
Do docs/specs/v21-task.md exactly (Look and feel foundation, steps 1 to 6, then STOP).
Start with step 1 (the sheet bug): reproduce in a widget test, then fix.
Rules: no git, no new packages, targeted tests per step, full suite once at the end, APK = release/akhada-v21.apk.

## After v21 (see docs/mission.md section 6)
v22 fixes from the owner's real workouts; v23 game look for Today only (two mockups first); v24 Growth/Muscles polish; Fuel stays held.
