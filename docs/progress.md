# Ananta progress

## Phase 1: research and spike (2026-12-14)

Code: `flutter/`. Research: [research-flutter.md](research-flutter.md).
Status: **done.** Phone numbers are below.

### Toolchain
- Flutter 3.50.3 (Dart 3.14.3) in `C:\Users\USER\flutter-3.50`. The older 3.24.5 is untouched.
- Build with the new SDK first on `PATH`, or Rive's build step picks up the old Dart:

```powershell
$env:PATH = "C:\Users\USER\flutter-3.50\flutter\bin;$env:PATH"
```

- The first build added Android NDK 28.2 (2.2 GB) and CMake 3.22.1 to the Android SDK.
- Rive CLI 1.14.1 in `C:\Users\USER\.rive` (PATH not changed, analytics off).

### Libraries added
| Library | Licence | Use | Effect on arm64 APK |
|---|---|---|---|
| `rive` 0.14.11 + `rive_native` 0.1.11 | MIT | comparison only | +7.9 MB |
| `flutter_lints` 6 (dev, from the template) | BSD-3 | lint | none |

`material_ui` and `cupertino_icons` from the new-project template were removed.

### Release APK size (`--release --split-per-abi`, debug signing)
| APK | without Rive | with Rive |
|---|---|---|
| arm64-v8a | 15,128,605 B | 23,040,040 B |
| armeabi-v7a | 12,535,649 B | 19,629,818 B |
| x86_64 (emulator) | 16,249,667 B | 24,698,523 B |

The figure file `figure.riv` is 50,029 B (both exercises).

### CustomPainter and Rive, same figure
Both are drawn from the same shapes and poses (`lib/figure/scene.dart`, `pose.dart`).
`tool/make_rive.dart` turns them into Rive markup with Rive's own SVG converter and adds keyframes.
Rive's docs advise against generating markup by script; done here so the two cannot drift apart.

| | CustomPainter | Rive |
|---|---|---|
| Extra size (arm64) | none | +7.9 MB |
| Follows light and dark | yes | no: colours are baked in without data binding |
| Account | none | needed to save a `.riv`; 50 publishes a month on the free plan |
| Splash screen | none | yes on the free plan |
| Half speed, pause | done | not wired in the spike |

### Changing the Rive figure
```powershell
dart run tool/make_rive.dart
C:\Users\USER\.rive\bin\rive.exe rive --publish
Copy-Item rive\build\figure.riv assets\rive\figure.riv
```

### Measuring on a phone
The app measures itself (no cable): open it, close it fully and reopen three times, scroll to the
bottom, **Spike: measure this phone** > **Run measurements** (about 100 s), **Copy results**.

### Real phone: Samsung SM-M366B, Android 17 (API 37), arm64, 1080x2340, 60 Hz
Release APK, measured in the app and pasted back by the owner.

```
cold start ms (process start to first frame): 374,226
frame budget: 16.7 ms; times are median/p90/p99/worst
idle (nothing moving): 0 frames (nothing redrawn), CPU 0.2% of one core, memory 118 MB
CustomPainter squat: 671 frames, 60.0 fps, build ms 0.5/0.7/1.0/1.2, raster ms 1.5/2.7/4.0/7.5, over budget 0.0%, CPU 19.8%, memory 96 MB
CustomPainter bench: 670 frames, 59.8 fps, build ms 0.9/1.1/1.3/1.8, raster ms 2.8/3.6/4.0/4.4, over budget 0.0%, CPU 32.9%, memory 96 MB
Rive renderer squat: 670 frames, 59.8 fps, build ms 3.4/3.9/4.3/8.1, raster ms 4.8/5.4/6.1/9.5, over budget 0.0%, CPU 64.4%, memory 136 MB
Rive renderer bench: 545 frames, 59.3 fps, build ms 3.0/3.8/4.2/5.4, raster ms 4.7/5.7/6.2/40.5, over budget 0.2%, CPU 54.4%, memory 153 MB
Rive via Flutter renderer squat: 669 frames, 59.9 fps, build ms 1.4/1.7/1.9/2.1, raster ms 3.0/3.6/4.0/5.5, over budget 0.0%, CPU 36.5%, memory 127 MB
Rive via Flutter renderer bench: 668 frames, 59.8 fps, build ms 1.5/1.7/1.9/2.0, raster ms 3.3/3.8/4.1/5.4, over budget 0.0%, CPU 40.0%, memory 127 MB
```

CustomPainter uses the least CPU and memory, so it is the choice for the figures.

### Performance budget
From the phone numbers above. One mid-range phone; no low-end phone has been measured.

| Metric | Target | Fails above | Measured |
|---|---|---|---|
| Release APK, arm64 (guide only, see below) | 20 MB | none | 15.1 MB without Rive |
| Cold start to first frame | 500 ms | 1000 ms | 226 and 374 ms |
| Frames over budget while the figure loops | under 1% | 5% | 0.0% |
| Frame build, p90 | 4 ms | 8 ms | 1.1 ms |
| Frame raster, p90 | 6 ms | 12 ms | 3.6 ms |
| CPU while looping, one core | 40% | 60% | 20 to 33% |
| Memory while looping | 150 MB | 200 MB | 96 MB |

### Emulator run (checks the measuring screen works; its timings are meaningless)
The headless emulator renders without a GPU.

```
Akhada spike, release build
phone: Google sdk_gphone64_x86_64, Android 13 (API 33), x86_64
screen: 1080x2337 px at 2.625x, 60 Hz
cold start ms, newest last: 4041,5296,3065,2288,7366,7971
frame budget: 16.7 ms; times are median/p90/p99/worst
idle (nothing moving): 0 frames, CPU 0.1% of one core, memory 76 MB
CustomPainter squat: 244 frames, 22.4 fps, build ms 0.6/1.4/9.1/19.4, raster ms 41.2/69.9/114.0/146.5, over budget 88.9%, CPU 73.6%, memory 76 MB
CustomPainter bench: 235 frames, 20.8 fps, build ms 0.6/1.5/26.1/40.6, raster ms 42.0/76.2/119.8/250.5, over budget 94.5%, CPU 79.7%, memory 76 MB
Rive renderer squat: 100 frames, 6.1 fps, build ms 74.9/118.4/216.0/296.9, raster ms 21.8/45.4/128.7/369.5, over budget 100.0%, CPU 102.5%, memory 85 MB
Rive renderer bench: 47 frames, 4.9 fps, build ms 137.6/305.8/790.6/790.6, raster ms 22.5/54.3/332.7/332.7, over budget 100.0%, CPU 101.3%, memory 85 MB
Rive via Flutter renderer squat: 188 frames, 18.3 fps, build ms 0.9/1.8/21.8/37.1, raster ms 48.3/80.9/121.3/162.8, over budget 96.3%, CPU 63.6%, memory 83 MB
Rive via Flutter renderer bench: 240 frames, 22.0 fps, build ms 0.8/1.1/5.3/50.5, raster ms 42.9/65.1/88.5/114.2, over budget 95.0%, CPU 81.0%, memory 83 MB
```

### Checks run
- `flutter analyze`: no issues. `flutter test`: 11 of 11 passed.
- Emulator screenshots in `flutter/screenshots/`: light, dark, text at 200%, animations off, logged sets,
  muscle map, bench press, measuring screen.
- Anti-slop checklist: passed after fixing a hidden divider and bench press taking the squat's weight.
  Calm mode, game off and offline states are not built yet.

### Unverified
- Everything on a real phone: speed, cold start, feel of the haptic, ₹ fallback (no ₹ on screen yet).
- Screen reader, sunlight, keyboard entry of weight on a phone.
- Whether the Rive splash screen shows in this build (none appeared in the screenshots).
- Flutter web, Compose, Lottie: not built or measured.

**2026-12-14, owner:** APK size is not a strict limit; quality and performance come first. The
other rows still apply. Builds for the phone are named `release/akhada-v1.apk`, `v2` and so on.

## Phase 2: core app, local only

Date: 2026-12-14. Status: **built and checked on the emulator; waiting for the owner's OK.**
Nothing was committed: the owner asked that git not be touched.

### Decisions
- Database: Drift (owner's choice). Rive: kept (owner's choice), although CustomPainter draws every figure.
- Libraries added, all free: drift 2.36.0 (MIT), sqlite3 3.9.3 (MIT), path_provider 2.1.6 (BSD-3);
  build-time only: drift_dev 2.36.0 (MIT), build_runner 2.17.1 (BSD-3).

### What is in the app
- Tabs: Train, Eat, Progress, Settings.
- Train: nine exercises, each with an original looping figure, muscle map, cues marked
  "Needs coach review", set logger (plank logs seconds), delete with undo, rest day with undo.
- Eat: four portion counters, "good enough today", "not tracking today".
- Progress: weekly goal, best lifts, last sessions per exercise. No streaks.
- Settings: sessions per week (1 to 7, default 2), phone measurement screen.
- Storage: SQLite on the phone, schema version 1 saved in `flutter/drift_schemas/`.
  There is no migration between versions yet because there is only one version.
- States: empty, loading ("Opening your log…"), read and save errors with "Try again".

### Checks (Flutter 3.50.3)
```
flutter analyze
  No issues found! (ran in 3.7s)
flutter test
  00:05 +25: All tests passed!
flutter build apk --release --split-per-abi
  app-arm64-v8a-release.apk     25,584,310 B
  app-armeabi-v7a-release.apk   22,166,776 B
  app-x86_64-release.apk        27,210,567 B
largest files inside the arm64 APK (uncompressed)
  11,346,624  libflutter.so
   7,675,336  librive_native.so
   4,064,216  libapp.so
   1,731,512  libsqlite3.so
     551,800  classes.dex
```

**The arm64 APK (25.6 MB) is over the budget's 25 MB fail line** and 5.6 MB over the 20 MB target.
The Phase 1 builds showed Rive costing 7.9 MB, so removing it should give about 17.7 MB
(an estimate: not built).

Tests cover: input rules, week and best-lift rules, portion limits, joint lengths of the posed
figures through the movement, schema against the saved version 1, data surviving a reopen, a
failed write, and the main flows plus large text, dark and reduced motion layouts.

### Emulator run (headless, Medium_Phone, x86_64 release)
Logged a set, saw it after restart and reinstall, used the Eat states, opened every tab.
Screenshots in `screenshots/phase2/` (light, dark, 200% text, reduced motion). 02 and 04 were taken
before the double divider lines were removed. Timings on the emulator mean nothing, so none are kept.

Anti-slop check: one accent (primary action, current tab, worked muscles), dividers not cards, one
icon set with labels, no streak, guilt or food-judgement copy.

### Not verified
- Nothing from Phase 2 has run on the real phone: size only; no cold start, frame or memory numbers.
- The measurement screen was not re-run after these changes.
- Haptics, TalkBack, sunlight, typing numbers with the phone keyboard.
- The loading line and the error banner were never seen on screen (the save error is tested in code).
- The Rive generator (`tool/make_rive.dart`) was not re-run; the .riv still holds squat and bench only.
- Exercise cues and muscle lists have not been reviewed by a coach.
- Figures of the seven new exercises are checked by eye only.

APK for the phone: `release/akhada-v1.apk` (debug-signed).

## v2: logo and opening animation (2026-12-14)

- Mark: an "A" planted on a floor line, its crossbar a loaded barbell. Original, drawn in code
  (`lib/logo/logo.dart`); used for the adaptive app icon and the old-Android PNGs.
- Opening (1.9 s): legs rise, bar extends, plates slide on, one squat rep, name appears, fade to the
  app. The app builds underneath. Tap skips; "remove animations" skips it. "Opening your log…" shows
  the mark doing slow reps.
- Android's own splash is now a blank screen in the app's colour, removed without its fade. Before
  that, and before the animation waited for the first frame, the intro ran unseen on a slow start.
- Checks: `flutter analyze` no issues; `flutter test` 29/29.
- APKs: `release/akhada-v2.apk` 25663754 B, 32-bit 22229836 B.
  `akhada-v1.apk` is the Phase 2 build.
- Seen on the emulator: icon in the app drawer, and the intro from the loaded bar onwards. The
  software emulator drops frames, so the first half second (legs rising) was not captured, and
  smoothness can only be judged on the phone. Settings > Measure this phone now has a "logo intro"
  row (not yet run).
- Not checked: dark-mode launch, the loading loop on screen.

## PRE-GATE before Phase 3: intro once a day (2026-12-14)

Status: **done; waiting for the owner's OK before Phase 3A.** Build: `release/akhada-v3.apk`.

- First start of each local day: the full 1.9 s intro (plus 0.25 s fade). Every other start: the
  finished mark fades in and out in 0.4 s. A tap skips either. "Remove animations" shows neither.
- The day is remembered in the existing `Prefs` table (`introDay`). No schema change, no new library.
  If storage cannot be read, the short one plays.
- Fixed on the way: database listeners were cancelled one after another on dispose, so a late update
  could reach a disposed object. They now stop together. A new test found it.

```
flutter analyze   No issues found!
flutter test      00:05 +31: All tests passed!
flutter build apk --release --split-per-abi
  app-arm64-v8a-release.apk     25,663,754 B   (release/akhada-v3.apk)
  app-armeabi-v7a-release.apk   22,229,836 B   (release/akhada-v3-32bit.apk)
  app-x86_64-release.apk        27,290,015 B
```

Emulator recordings in `screenshots/v3/` (frame sheets and video): first start of the day, second
start, dark, 200% text, animations off. No Flutter errors in the log. The emulator drops frames, so it
shows which version played, not how smooth it is or how long it took; the 0.4 s is set in code
(`shortIntroDuration` + `shortIntroFade`).

Anti-slop check: one accent, flat, no glow, gradient, bounce or confetti. The full intro is longer
than the checklist's 300 ms per motion; each step inside it is about that or less, and the owner asked
for the animation.

Not verified: phone measurements (cold start, frames, memory) for v3; the intro and tap-to-skip by
hand on a phone (tap is covered by a test); TalkBack; a day change while the app stays in memory (the
intro only runs on a fresh start of the app).

## Phase 3A: design only (2026-12-14)

Status: **written; waiting for the owner's review.** No app code changed, so there is no analyze, test,
APK size, phone measurement or screenshot for this phase.

- [design-system-v2.md](design-system-v2.md): type, spacing, one accent, light/dark, heat ramp,
  components, motion, haptics, voice. Contrast computed; heat steps are below 3:1 from each other, so
  set counts are always printed.
- [screens-v2.md](screens-v2.md): 20 sourced claims (13 read on the page, 7 rest on search summaries and are unverified),
  wireframes and states for 10 screens, open questions in section 15.

Unverified: nothing seen on a screen; overload, easier-week and volume rules are our own choices;
Fitbod help, ACSM and Finch help pages refused the fetch; rank words, coaching cues and food ideas
still need their reviewers.

Still open from the PRE-GATE of the new brief: (1) a build that measures the real launch with its
intro, plus phone steps: not done (v3 reports cold start to first frame only, and its measure screen
replays the intro); (2) Rive: recommendation is to remove it, awaiting OK; (3) intro once a day: done
in v3.

## Phase 3B: data and personalization (2026-12-14)

Status: **built; waiting for the owner's OK before Phase 3C.** Build: `release/akhada-v4.apk`.

- 36 exercises (27 new), each with main and helping muscles, equipment and difficulty. New figures are
  two keyframes each in `lib/figure/moves.dart` on the shared rig.
- Muscle picker (up to 3 groups), Today suggestion with optional energy check-in, routines (full body,
  upper/lower, push/pull/legs, your saved days), five skippable setup questions.
- Database version 2: warm-up flag and note on sets; sessions, saved days and their exercises.
  Schema dumped to `drift_schemas/drift_schema_v2.json`.

```
flutter analyze   No issues found!
flutter test      All tests passed!   (52/52)
flutter build apk --release --split-per-abi
  app-arm64-v8a-release.apk     25,794,826 B   (release/akhada-v4.apk)
  app-armeabi-v7a-release.apk   22,377,292 B   (release/akhada-v4-32bit.apk)
  app-x86_64-release.apk        27,421,087 B
```

Checked: a test moves version 1 data to version 2 without loss, and on the emulator v4 installed over
v3 kept the logged set. Triceps plus lats shows pushdown, overhead extension, pull-up, lat pulldown and
row, and no leg work (tested). All new figures were looked at as still pictures; dips, pull-up and back
extension were corrected. Screenshots in `screenshots/v4/` (light, dark, 200% text, animations off).

Differences from the Phase 3A design:

- No "Start" button or session screen yet (3C); Today opens each exercise.
- The picker is a full page, not a sheet. It lists hard movements for someone new, marked and unticked.
- Full body is suggested up to 3 days a week, upper/lower at 4, push/pull/legs from 5.
- "Get stronger" uses 5 to 8 reps on barbell lifts; "Show up regularly" plans 2 sets. My choices.
- Saved days come from the picker; they cannot be renamed or reordered.
- No calm mode question yet (3D).

Figures to improve: **lateral raise is flagged and shows cues only** (a side view cannot show it);
the chest press machine looks like a cable; the dumbbell row has no support bench.

Anti-slop check: one accent, lists and dividers, no gradient or glow, no guilt wording.

Not verified: anything on a real phone; a new exercise's page on the emulator; setup steps 2 to 5 on
the emulator (covered by tests); TalkBack; coaching cues and difficulty labels need a coach.

Still open from the pre-gate: the launch measurement build, and the decision on removing Rive.

## Settings to DESIGN_BIBLE.md (2026-12-14)

Owner's brief, outside the phase plan. Build: `release/akhada-v5.apk`.

- [DESIGN_BIBLE.md](../DESIGN_BIBLE.md) added. It allows glass, blur and spring motion, which
  design-taste.md rejects; it is applied to Settings only.
- Settings rebuilt: training, appearance (System, Light, Dark), about, delete everything (asks first,
  no undo, no export).
- The brief's PIN, fingerprint, notification and budget controls were left out: no such features.

```
flutter analyze   No issues found!
flutter test      All tests passed!   (57/57)
  app-arm64-v8a-release.apk     25,925,898 B   (release/akhada-v5.apk)
  app-armeabi-v7a-release.apk   22,508,364 B   (release/akhada-v5-32bit.apk)
  app-x86_64-release.apk        27,552,155 B
```

The arm64 APK is over the 25 MB line in research-build.md; removing Rive would bring it under.

Not verified: seen on the emulator in light theme only; dark, 200% text, animations off, TalkBack,
frame rate and anything on a real phone.

## Phase 3C: session and overload (2026-12-14)

Status: **built.** The owner approved carrying on through 3C to 3E without stopping at each gate.
Build: `release/akhada-v6.apk`.

- Rive removed (the owner approved open recommendations). `assets/rive/` and `tool/make_rive.dart`
  stay in the folder, unused.
- Workout screen: planned against done, one button per set, warm-ups, notes, rest timer with two
  buzzes, skip, reorder, swap, extras counted apart, screen kept on, resume after leaving.
- Summary with bests and "How did it feel?". Progress: muscle heat map, sets per muscle, weight gains,
  an easier week offered when a lift holds steady.
- Targets use double progression. Rules in `lib/domain/overload.dart` and `session.dart`, pure Dart.

```
flutter analyze   No issues found!
flutter test      All tests passed!   (80/80)
flutter build apk --release --split-per-abi
  app-arm64-v8a-release.apk     18,161,587 B   (release/akhada-v6.apk)     v5 was 25,925,898 B
  app-armeabi-v7a-release.apk   15,661,555 B   (release/akhada-v6-32bit.apk)
  app-x86_64-release.apk        19,378,247 B
```

`tool/screen_shots.dart` renders screens with the app's fonts into `build/shots/` (light, dark, 200%
text). It found that the font has no tick or dots symbol, so both showed as boxes; fixed.

Differences from the design: no range picker or "view as list" on Progress; charts from Phase 2 stay;
XP is not on the summary yet (3E).

Limits: a workout not finished before midnight is not recorded as a session (its sets are kept).

Not verified: anything on a phone or emulator for v6, so not the buzz, the screen staying on, holding
a stepper, or frame rate. TalkBack.

## Phase 3D: food ideas and the daily line (2026-12-14)

Status: **built.** Build: `release/akhada-v7.apk`.

- Eat: three ideas for the meal of the hour and your diet, "Add" with Undo, "Show others".
- Today: one line a day from 365 original lines in `lib/domain/health_lines.dart`, hidden until
  tomorrow with "Hide". A test checks for banned words.
- Settings: "Daily line" and "Calm mode" switches. Calm mode is also asked at setup.

```
flutter analyze   No issues found!
flutter test      All tests passed!   (93/93, including the Phase 3E rule tests)
  app-arm64-v8a-release.apk     18,227,123 B   (release/akhada-v7.apk)
  app-armeabi-v7a-release.apk   15,710,707 B   (release/akhada-v7-32bit.apk)
  app-x86_64-release.apk        19,443,783 B
```

**Needs review before release:** the meal ideas by a dietitian, the daily lines by a coach and a
dietitian. Not verified: anything on a phone or emulator for v7.

## Phase 3E: the game (2026-12-14, checked on Android 2026-12-15)

Status: **built.** Build: `release/akhada-v8.apk`.

- XP, levels, ranks, practice level per exercise, one optional quest, welcome back after 7 days,
  "Your akhada" drawing, Game switch in Settings. Calm mode and Game off hide it and keep the data.
- XP is a ledger of entries that are only added or raised, so deleting sets takes nothing away.
  Rules in `lib/domain/game.dart`, pure Dart with tests. No database change.
- XP is counted for finished workouts only. Sets logged from an exercise page without Finish earn
  practice levels but no XP.

```
flutter analyze   No issues found!
flutter test      All tests passed!   (96/96)
  app-arm64-v8a-release.apk     18,227,123 B   (release/akhada-v8.apk)
  app-armeabi-v7a-release.apk   15,759,859 B   (release/akhada-v8-32bit.apk)
  app-x86_64-release.apk        19,443,783 B
```

On the emulator v8 installed over v5 and kept its set; start, log, rest timer and finish worked and
showed +260 XP (screenshots in `screenshots/v8/`), with no app errors in the log.

**To decide:** the design shows the welcome-back screen after 7 or more days, so someone who trains
exactly once a week sees it every week. A longer gap, such as 10 days, would avoid that.

**Needs review before release:** rank names and objects, by someone who knows akhada culture.

Not verified: anything on a real phone (the buzzes, screen staying on, frame rate), TalkBack, and on
Android the welcome-back, akhada, Eat and Settings screens of v8.

## Motion research and two fixes (2026-12-15)

Build: `release/akhada-v9.apk`.

- Research and a phased plan: `reports/Akhada smoother motion and design.md`, notes in
  `research_notes/`. Nothing from the plan beyond the two fixes below is built.
- Fixed: opening the keyboard removed the weight and reps fields on the workout screen and the
  exercise page. A test covers it.
- Fixed: Settings said nothing you log is sent anywhere. Android's cloud backup is on by default, so
  the line now says a backup may keep a copy. Whether to turn backup off is the owner's choice.

```
flutter analyze   No issues found!
flutter test      All tests passed!   (97/97)
```

Not verified: v9 on a phone or emulator. The research's other motion problems come from reading code.

## Motion phase 1: repairs (2026-12-15)

Status: **built; waiting for the owner's OK before phase 2.** Build: `release/akhada-v10.apk`.
Plan: `reports/Akhada smoother motion and design.md`.

Three problems were confirmed by a test before fixing: a closed page stayed on screen, the old tab
overlapped the new one, and a quick tap showed no press.

- One page transition (`lib/motion.dart`): in from the right with a fade, 300 ms in, 220 ms out. With
  animations off it only fades.
- Tabs: the new one comes from its side in 200 ms; the old one goes at once.
- A press shows the moment it lands and stays 100 ms.
- Undo for a set deleted during a workout, and for a removed saved day.

```
flutter analyze   No issues found!
flutter test      All tests passed!   (101/101)
  app-arm64-v8a-release.apk     18,227,123 B   (release/akhada-v10.apk)
  app-armeabi-v7a-release.apk   15,759,855 B   (release/akhada-v10-32bit.apk)
  app-x86_64-release.apk        19,509,319 B
```

On the emulator v10 installed over the earlier build and kept its data, and with the on-screen
keyboard up both the workout screen and an exercise page kept the fields and button visible.

Not verified: how the transitions look and their frame times (phase 0 on a real phone was not done),
Android's back gesture, TalkBack, and the two undos on a device.

The first emulator run had 2 log lines matching an error search that were not read before shutdown.
A replay of the taps had none; what the first two were is unknown.

## Motion phase 2: continuity (2026-12-15)

Status: **built; waiting for the owner's OK before phase 3.** Build: `release/akhada-v11.apk`.

- New sets, the rest bar, undo bars and setup steps fade up into place (200 ms). Leaving is instant.
- When the next exercise opens during a workout, it is scrolled into view.
- Settings, "Movement and touch": an Animations switch (the phone's "remove animations" also counts;
  off means short fades, still figures and no opening animation) and a Vibration switch.
- Vibration follows design-system-v2: set done, set deleted, rest over, new best, new level,
  delete everything. Switches, chips and steppers no longer buzz.

```
flutter analyze   No issues found!
flutter test      All tests passed!   (104/104)
  app-arm64-v8a-release.apk     18,227,123 B   (release/akhada-v11.apk)
  app-armeabi-v7a-release.apk   15,776,243 B   (release/akhada-v11-32bit.apk)
  app-x86_64-release.apk        19,509,319 B
```

On the emulator v11 installed over v10. With animations off a workout ran, the next exercise opened
after the third set, and no app error lines were logged.

Not verified: how any of it looks in motion, frame times, vibration (needs a real phone), TalkBack,
and the setup steps and switches in dark theme on a device.

## v12: first real feedback (2026-12-15)

Owner's report: a new user cannot tell what to do, the game is hard to see, weak transitions, poor
smoothness, too much text. Plan: `docs/plan-v2.md`. Build: `release/akhada-v12.apk`.

- Asks Android for the screen's fastest refresh rate.
- Pages slide the full width; Today's cards arrive one after another; presses shrink; XP counts up.
- Today: level card, one workout card with one button, exercises and energy folded away, a
  three-line "how it works" until the first set.
- Welcome screen before the setup questions.

```
flutter analyze   No issues found!
flutter test      All tests passed!   (104/104)
  app-arm64-v8a-release.apk     18,292,659 B   (release/akhada-v12.apk)
  app-armeabi-v7a-release.apk   15,809,011 B   (release/akhada-v12-32bit.apk)
  app-x86_64-release.apk        19,509,319 B
```

Emulator: fresh install, welcome, first question and Today captured (`screenshots/v12/`); no app
error lines. The emulator screen is 60 Hz only, so the refresh-rate request is not verified.

Not verified: smoothness and refresh rate on the phone, motion by eye, the welcome screen in dark,
large text and reduced motion, TalkBack. Eat, Progress and the workout screen still have their old text.

## v13: more exercises, filters, loading and level-up (2026-12-15)

Build: `release/akhada-v13.apk`. Purpose and next phase are in `docs/plan-v2.md`.

- 27 new exercises (63 in all): chest, back, shoulders, arms, legs, core. They have muscles and three
  cues, no drawing yet ("Drawing coming"). Cues still need a coach's review.
- All exercises: filter by kit (machine, dumbbell, barbell, cable, bodyweight) and by energy
  (easy, medium, hard); several can be on; the count updates.
- Loading shows grey blocks that breathe instead of a spinner.
- A level-up shows rays opening around the new level number, once, about a second.
- Buttons and cards share one rounder shape.

```
flutter analyze   No issues found!
flutter test      All tests passed!   (the full run before the last three tests: 104/104; screen tests 39/39)
  app-arm64-v8a-release.apk     18,292,659 B   (release/akhada-v13.apk)
  app-armeabi-v7a-release.apk   15,825,395 B   (release/akhada-v13-32bit.apk)
  app-x86_64-release.apk        19,509,319 B
```

Emulator: v13 installed over v12; Today and All exercises captured (`screenshots/v13/`); no app error
lines. Not verified: the level-up and loading looks by eye, dark and large text for the new list,
and everything on the phone. The filters are in All exercises only, not yet in the muscle picker.

## v14: motion that plays, drawings for new exercises, linked navigation (2026-12-15)

Build: `release/akhada-v14.apk`.

Finding: when the phone's animation scale is 0 (Remove animations, or a power mode that sets it),
Flutter reports "disable animations" and the app showed only fades and cut every page move short.
On the emulator, with all three Android animation scales set to 0, Settings showed "Your phone has
animations switched off". I cannot see the owner's phone, so this is a likely cause, not a proven one.

- Settings, Movement: Follow phone / Always / Off. Always plays page slides, arrivals and the
  level-up even when the phone says no animations. A line says whether the phone has them off.
- Pages: full-width slide, the page below drifts left and dims; 380 ms in, 240 ms out.
- Settings also shows the app's own measure of the last 10 page moves (slow frames, worst frame).
  Not checked against another tool.
- 19 of the 27 new exercises now have moving drawings (`tool/figure_sheet.dart` renders them to
  `build/shots/figures.png`). Still text only: bench dip, Bulgarian split squat, step-up, adductor
  machine, side plank, cable crunch, bird dog, superman.
- A "Resume" bar sits above the tabs while a workout is open. The back link names the page it
  returns to. The orange tab line slides; "saved" ticks draw themselves.

```
flutter analyze   No issues found!
flutter test      All tests passed!   (106/106)
  app-arm64-v8a-release.apk     18,358,195 B   (release/akhada-v14.apk)
  app-armeabi-v7a-release.apk   15,858,163 B   (release/akhada-v14-32bit.apk)
  app-x86_64-release.apk        19,574,855 B
```

Emulator: with animation scales at 0 and "Always" chosen, a recording of opening All exercises showed
the page entering from the right over Today (frames in `screenshots/v14/slide-always.png`). The
resume bar showed after leaving a workout. No app error lines. Scales and settings restored.

Not verified: smoothness on the phone, what the page-move measure reads there, the 19 drawings
in motion (checked as still start and end poses only), dark and large text for the new bar.

## v15: Routine & Today UX redesign (2026-12-15)

Build: `release/akhada-v15.apk` (`pubspec.yaml` `15.0.0+15`). Built via swarm (`domain-data`,
`design-research`, `routine-ui`, `today-ui`) following `DESIGN_BIBLE.md` (plain English labels,
48 dp targets, `Glass` cards with high-contrast solid fallback, max 3 blurred surfaces).

- **Domain & data (`routines.dart`, `today.dart`, `app_data.dart`):**
  - `Day` helpers: `renamed`, `withExercise`, `withoutExercise`, `moveExercise`.
  - `Plan` / `planFor`: added `dayIndex`, `dayCount`, and one-off `added` / `removed` exercise lists
    while preserving the routine day title (`'Your pick'` only when `focus` is non-empty).
  - `AppData`: `cloneSplit`, `updateDay`, `renameDay`, `addExerciseToDay`, `removeExerciseFromDay`,
    `reorderDayExercises`, `setTodayDay`, `cycleTodayDay`, `addTodayExercise`, `removeTodayExercise`.
- **Routine (`routine_screen.dart`):**
  - Added `Copy to My days` on built-in splits (`cloneSplit`) with `UndoBar`.
  - Added inline day renaming, `+ Add exercise` picker sheet (search + equipment/energy filters),
    48 dp `↑`/`↓` reorder and `×` remove buttons on `SavedDay` cards, and a guided empty `My days` card.
- **Muscle picker (`focus_screen.dart`):**
  - Pre-fills `_picked` and `_ticked` when editing an active custom `focus`, with a 48 dp `Clear` button.
  - Added `Search exercises` field, `My equipment` / `All equipment` toggle, and `Lighter today` chip.
- **Today (`today_screen.dart`):**
  - Surfaced `Energy?` (`Low` / `OK` / `High`) visibly above the workout card.
  - Switched the workout card to `Glass(blur: false, radius: Radii.card)` and added 1-tap `Switch day`
    (cycles 2-day splits directly or opens a day-picker sheet for 3+ days).
  - Added inline `×` removal with `UndoBar` and `+ Add exercise` sheet inside the exercise list.

```
flutter analyze   No issues found! (ran in 3.2s)
flutter test      All tests passed! (111/111)
  app-arm64-v8a-release.apk     18,423,731 B   (release/akhada-v15.apk)
  app-armeabi-v7a-release.apk   15,940,083 B   (release/akhada-v15-32bit.apk)
  app-x86_64-release.apk        19,640,391 B
```

Not verified: installing and testing on a real phone, emulator screenshots (light/dark/large-text/reduced-motion
for the new sheets and day switcher), and TalkBack.

## R0: audit for the redesign (2026-12-15)

Status: **done; waiting for the owner's OK before R1.** Full audit: `docs/r0-audit.md`. No app code changed.
(One throwaway test file was created to ask the muscle picker a question and deleted straight after.)

Raw output, run in `flutter/` on the v15 tree (`pubspec.yaml` 15.0.0+15):

```
flutter analyze   No issues found! (ran in 18.9s)
flutter test      00:27 +111: All tests passed!
release/akhada-v15.apk          18,423,731 B
release/akhada-v15-32bit.apk    15,940,083 B
picker probe (Triceps + Lats, all kit): row, pulldown, dips, pullUp, seatedRow, straightArmPulldown,
  dumbbellRow, pushdown, overheadExtension, skullCrusher, chestSupportedRow, invertedRow,
  dumbbellPullover, benchDip, closeGripPushUp, dumbbellKickback   -> no leg exercise in the list
```

Found: 63 exercises (55 with a figure, 8 text only; `lateralRaise` has a pose but is flagged as having
none); a finished session keeps no title or exercise list; sets belong to a day, not a session; no per-set
difficulty; no meal log; overload rules are not difficulty-aware; no per-muscle levels; 365 daily lines with no
sources and no `docs/facts-sources.md`; text glyphs used as icons next to drawn icons.

Decisions needed from the owner (D1 to D12 in the audit): the CLAUDE.md food rule, glass versus the
design-taste rules, motion over 300 ms, the failed-set XP rule, cosmetic rewards, the old daily lines,
the 7 versus 12 muscle regions, and removal of the leftover git worktree.

Camera form feedback (research only, nothing built): not realistic as reliable form correction now; a
rep-counting experiment is plausible later. It would need a new library (needs your OK) and its terms
mention contacting Google servers. All of it comes from search summaries.

Not verified: anything on a phone (including v15), any screenshots, the "no emoji" check (partial), and
the whole camera section.

## R1: design (2026-12-15)

Status: **done; waiting for the owner's choice of direction (A or B).** No app code changed.

Written: `docs/decisions.md` (D1 to D12), `docs/screens-v2.md` and `docs/design-system-v2.md` (rewritten for the
4 tabs; old copies in `docs/archive/`), `docs/icon-spec.md` (51 icons), `docs/research/A..D-*.md`,
`docs/research/critic-r1.md`, 20 mockups in `docs/mockups/` (5 screens x directions A and B x light and dark,
demo data; source `make_mockups.py`, rendered with headless Chrome at 360x800, 2x).

Ran: `python docs/specs/contrast.py`: every text pair at or above 4.5:1 and every line or control pair at or above
3:1 in both directions, light and dark (lowest: Chalk light accent line 4.33, control 3.93; Mitti light accent
line 3.72, control 3.71).

Critic (fresh agent, reports only) found 23 problems on the first render (3 blockers, 14 majors, 6 minors).
I fixed the blockers and most majors in the generator (axis labels, saved-set prompt, 48 px controls, labelled
fills, a Failed icon, panel borders, a pill tab mark). **The fixed mockups were not re-audited by the critic.**
Known remaining: the body figure is a crude placeholder, the session mockup has no weight and reps steppers
(the spec has them), and the lower third of several screens is empty.

Unverified: nothing tested with a person or a phone; 10-second test is a target; Fitbod and Gymshark facts
(pages blocked); game-interest ideas have no outcome studies; muscle texts, facts and meals need a coach or
dietitian; TalkBack not tried; colour-blind safety of the fill ramp not checked.

## R2: foundation (2026-12-15)

Status: **built and tested; waiting for the owner's OK before R3.** Specs: `docs/specs/r2-domain.md`,
`docs/specs/r2-system.md`. Verifier (fresh agent): `docs/research/verifier-r2.md`. No screen was changed.

Domain: schema v3 (add-only; `logged_sets.difficulty`, `logged_sets.session`, `sessions.title`, `sessions.focus`,
new `meal_logs`; `food_days` untouched); migration tests for v1 and v2 data; difficulty-aware overload
(`nextTargetFor`: two Hard hold, Failed holds the session's top weight, Easy at the top adds a step, warm-ups ignored,
never lowers); `MuscleGroup7`; muscle stats and muscle levels as pure functions (levels never fall via `raiseOnly`;
storing previous levels is R7). "Hard set" = a working set rated Good, Hard, Failed or unrated: our definition,
needs a coach's review.

System: tokens for Chalk and Mitti (4 palettes), `StyleScope` (the Settings switch is not wired yet), 51 icons, 12
components in `lib/design/`, contrast and component tests, sheets `docs/mockups/r2-*.png`.

Ran by me after the fixes (raw tail):
```
flutter analyze   No issues found! (ran in 2.9s)
flutter test      00:22 +282: All tests passed!
```
Verifier's release build (before the icon fixes, which touch no screen): arm64 18,423,731 B; arm32 15,972,851 B;
x86_64 19,640,391 B.

Not good enough yet: the seven muscle icons look like boxes or shirts and are hard to tell apart at 20 dp; rank marks
are abstract placeholders. The real muscle drawings come with the body map in R4. Not verified: TalkBack, the
Mitti divider contrast, phone measurements, the Domain spec's exact scoped commands (whole suite passed instead).
Deviation kept: Failed holds the session's top weight, not the failed set's own weight.

## R3: core screens and 4-tab shell (2026-12-15)

Status: **built; waiting for the owner to try it on the phone (STOP 2).** Specs: `docs/specs/r3-*.md`. Verifier: `docs/research/verifier-r3.md`.
Screenshots (demo data, Chalk and Mitti, light and dark, 200% text, reduced motion): `docs/mockups/r3-*.png`.

Built: shell with Today, Muscles, Growth, You (Eat removed from the tabs); Today (plan, Start, last-session recap, strength panel, rank chip);
Session (tick, then Easy / Good / Hard / Failed, saved per set, unrated allowed); Summary; You (rank, quests, routine, setup, settings, about);
flat Settings with Theme (Light / Dark / Follow phone) and Style (Chalk / Mitti); glass and blur removed; one-step level-up.
Data: set difficulty, session link and title saved; muscle levels never fall.

Ran by me after all fixes (raw):
```
flutter analyze   No issues found! (ran in 2.7s)
flutter test      00:27 +328: All tests passed!
flutter build apk --release --split-per-abi
  app-arm64-v8a 17.6MB (18,423,731 B)   app-armeabi-v7a 15.2MB (15,972,851 B)   app-x86_64 18.8MB (19,705,927 B)
release/akhada-v16.apk (arm64), release/akhada-v16-32bit.apk; aapt: versionName 16.0.0, versionCode 2016
```
The arm64 size equals v15's by coincidence of byte count; md5 differs and aapt shows version 16.

Taps from opening Today to a rated set: 3 (Start, tick, rating) by the builder's count; not timed on a person.

Known gaps: Muscles is a plain list (body map is R4); Growth is the old Progress screen (R5); no food screen until Fuel (R6); Tips switch does nothing
until R6 (Today no longer shows the daily line; D7 says off by default, current default still on); Session is still busy; strength bars show no fill in the
demo data (cause not found); biceps and triceps icons look alike; the primary Start label was raised to 18 px by me after the builders reported;
nothing measured on a phone; TalkBack not tried.

## R4: muscles map, muscle pages, library (2026-12-15)

Status: **built; waiting for the owner to try it on the phone.** Specs: `docs/specs/r4-*.md`. Verifier: `docs/research/verifier-r4.md`. Notes for a coach: `docs/r4-notes.md`. Figures: `docs/r4-figures.md`.
Screenshots (demo data): `docs/mockups/r4-*.png`.

Built: tappable body map (front and back, real region shapes, 7 groups, level fills, Semantics per region) with seven rows as the accessible path; muscle page
(level, bar, how to train, common mistake, you should feel it in, exercises of that group, 4-week growth line when positive); `/muscle/<group>` route;
`exercisesFor` library query; seven guides; all cues cut to 8 words or fewer and movement lines to 14 or fewer; six more figures drawn (bench dip, superman,
bird dog, cable crunch, step-up, Bulgarian split squat).
Required test: triceps + back lists pushdown, overhead extension, pull-up, lat pulldown and a row, and no leg-only exercise: passes (`test/library_test.dart`).

Ran by me after the last fix (raw):
```
flutter analyze   No issues found! (ran in 4.1s)
flutter test      00:33 +345: All tests passed!
release/akhada-v17.apk 18,489,267 B (arm64)   release/akhada-v17-32bit.apk 16,022,003 B   aapt: versionName 17.0.0, versionCode 2017
```
Verifier: max cue 8 words, max movement 14, max guide field 10; 63 exercises, 12 Muscle values; no FAIL.

Known gaps: map error state not built (the app has no error flag); the map is a plain mannequin with thin shoulder and biceps slivers and no calves; fill steps 2 and 3 are
hard to tell apart and there is no legend; sideways plank and the adductor machine are not drawn (side-view rig); `lateralRaise` draws a front raise, so it stays flagged off;
deadBug, legRaise and gluteBridge foot angles look odd; Growth is still the old Progress screen (R5); no Fuel (R6); Tips switch does nothing until R6.
Not verified: phone tap targets, TalkBack, performance, whether old figures render exactly as before (tests pass; renders not compared), and that no enum names changed
(counts match; no git diff allowed). All muscle texts and cues need a coach's review.

## R5: Growth screens, standard ranks, accent colours, motion and loader (2026-12-15)

Status: **built and verified in headless tests/screenshots; waiting for the owner to try on the phone.** Build: `release/akhada-v18.apk`. Verifier: `docs/research/verifier-r5.md`. Screenshots (demo data): `docs/mockups/r5-*.png`.

- **Growth (`lib/domain/growth.dart`, `lib/screens/growth_screen.dart`, `lib/screens/growth_pages.dart`, `lib/design/line_chart.dart`):**
  - Replaced `ProgressScreen` on the Growth tab (`shell.dart`) with `GrowthScreen` (`Strength and training volume`, range chips `4 weeks` / `12 weeks` / `All time`, 7 muscle rows opening `/muscle/<group>`, latest numbers on links).
  - Added `/growth/lifts` (exercise chips, flat `AkLineChart` with 300 ms draw-in, summary, and full table), `/growth/bests`, `/growth/hard` (patterned stacked bars + icon legend), and `/growth/calendar` (month grid + session list with time of day and minutes).
  - Fixed 200% text overflows in `AkLineChart` x-axis labels (`Wrap`) and `GrowthCalendarPage` month header (`Earlier`/`Later` wrap at large text), plus 2 px spacing above calendar session dots.
- **Ranks & accent colours (`lib/domain/game.dart`, `lib/design/icons.dart`, `lib/tokens.dart`, `lib/screens/settings_screen.dart`):**
  - Renamed ranks to **Bronze, Silver, Gold, Platinum, Diamond** with matching shield icons (`rankBronze`..`rankDiamond`, 1–5 pips) and plain copy; old rank names removed from `lib/` and `test/`.
  - Added `AppAccent` (`orange`, `saffron`, `teal`, `blue`, `green`) plus `Match style` (null) in `Settings > Look`, saved in `prefs`. All 20 accent x style x brightness combinations pass WCAG AA in `test/design_contrast_test.dart` (lowest ratio per accent: orange 3.71, saffron 3.71, teal 3.49, blue 3.71, green 3.50).
- **Motion & loader (`lib/design/loader.dart`, `body_map.dart`, `difficulty_row.dart`, `bar.dart`, `set_tile.dart`, `summary_screen.dart`, `today_screen.dart`, `muscles_screen.dart`):**
  - Added `AkLoader` (48 dp barbell, delayed 200 ms, 1.2 s loop, still under reduced motion) in Today and Muscles; `BodyMap` 260 ms fill ease-in; `DifficultyRow` 150 ms 0.94->1.0 settle + icon rise; `AkBar` 260 ms scaleX fill; `SetTile` 200 ms tick draw-in; `SummaryScreen` 300 ms `CountUp` on XP, minutes, and sets; `TodayScreen` `Arrive` once-per-run panel stagger.
  - Note: `main.dart` has no separate first-load placeholder because `Shell` builds `TodayScreen` directly (which shows `AkLoader` + `Skeleton` until loaded).

```
flutter analyze   No issues found! (ran in 3.4s)
flutter test      00:35 +522: All tests passed!
flutter build apk --release --split-per-abi
  app-arm64-v8a-release.apk     18,620,339 B   (release/akhada-v18.apk)
  app-armeabi-v7a-release.apk   16,136,691 B   (release/akhada-v18-32bit.apk)
  app-x86_64-release.apk        19,836,999 B
```

Not verified: real-phone performance, perceived animation timing, haptics, TalkBack screen reader, Growth error banner on screen, and Fuel / Tips (R6).

## UX upgrade proposal (2026-12-16)

Status: **proposal only, waiting for the owner's decisions.** Doc: `docs/ux-upgrade.md`. Mockups: `docs/mockups/up-*.png` (demo data). Research: `docs/research/E-visual-depth.md`, `F-flutter-feel.md`; critic: `critic-upgrade.md`.
Ran by me: `flutter analyze` No issues found; `flutter test` 522 passed (state of v18 on disk). No app code changed. Cause of the flat look found by reading `lib/design/panel.dart:34-40` (Chalk panel = hairline only).
Empty strength bars on Today: `app_data.dart:103-110` forces the bar to 0 when the saved level is above the computed one; to fix in U2. Not verified: anything on the phone; the mockups are HTML, not Flutter.

## S1 planner (2026-12-16) — APK v20

R-phases paused (D18 to D20). Built: planner engine (lib/domain/planner, 51 tests), "This week" screen and "Why this?" sheet, "Needs coach review" labels removed (D9 amended), Style/Accent hidden (code kept), evidence in docs/research/evidence.md and volume.md.
Evidence did NOT support: 48 h recovery gap, rest-interval figures, beginner/intermediate/advanced set tiers, "all muscles 2x a week". They ship as "App default, adjustable".
Release: release/akhada-v20.apk (arm64), akhada-v20-32bit.apk. Not run on a phone. Not seen on emulator. Today/Session v19 defects (Strength +kg format) were fixed by the stopped fixer; layout items (dead space on Session, empty Chest bar) NOT re-checked.
Log: docs/specs/s1-final.log.

## v21 Look and feel foundation + game-look Today (2026-12-16)

Done in this order, targeted tests per step, full suite once at the end (log: docs/specs/v21-final.log).
1. Sheet bug: reproduced in test/sheet_drift_test.dart (page behind moved x 16 to -74), fixed in lib/motion.dart: page below no longer drifts or dims; canTransitionTo false.
2. Dark-first tokens (your values), default theme dark, light kept; new `ready` teal token. Contrast: all text/line checks pass; only failure was my own tone-step test: bg/surface/raised of the dark palette step by about 1.09:1 (below my old 1.12 target), so Chalk dark is held to 1.06. Hero is now a raised-tone card; accent only on Start. Orange dark preset updated to #FF6B2C.
3. Buttons in one file (lib/design/button.dart): AkButton primary/secondary, AkTextAction, AkIconButton (48 dp), AkPill chip (selected = accent, no black pills); haptic on primary; press 0.97/100 ms already existed.
4. Icons: added up/down (54 icons); row end "+" is a drawn icon; rest bar plus/minus are 48 dp icon buttons with spoken labels. Kept the typographic "x" between sets and reps.
5. Motion: page 380/240 slide+fade, no drift; sheet 260; tab 160; bar/XP fill 400 (D3 note); stagger 40.
6. Adjust sheet: bottom Done, live summary line, "Rest per muscle"; This week plan line is the hero; empty state "Nothing logged yet. One set fills a muscle." Today already had its empty line.
7. Today game look: XP bar, planner reason under the hero title, week as seven rings (fill = done/target, teal when target met, teal dot = rested and ready, dimmed = recovering).
Screens: docs/mockups/u-v21-today.png, -week, -adjust, -adjust-200 (demo data).
Not verified: phone, TalkBack, speed. Seen defects left: Energy chips at the right edge on Today; plan says "54 sets over 2 days" for the demo, which looks heavy (check the planner on real data).

## v22 + v23 (2026-12-16) — APK v23 (v22 superseded)

v22 (layout fixes): text-scale cap for pinned bars and tab bar (CapTextScale 1.3), less pinned height at large text, rating tiles scroll into view after a set is saved, no empty bar for zero progress. Its APK was built before a scroll fix; use v23.
v23 (two tasks in parallel, delivered together): A = Session (next exercises listed, +XP tick 200 ms, calm/game-off hide it) and Summary in the game look (rank emblem, one reward, 400 ms XP bar, read-only week rings, three stats). B = light palette reviewed (no defects seen), body-map ramp widened, Growth "Too early" wording, Settings off-switch outline and tests for every switch, 48 dp target test. Bar track lifted for dark.
[ran] analyze clean; full suite +647 passed; release/akhada-v23.apk 18.75 MB (versionName 23.0.0). Logs: docs/specs/v23-final.log.
Left: blocky hands/feet on the body map; Today Energy chips close to the right edge; muscle-page back label depends on shell state (seen only in test script); none of this seen on a phone.
Next: docs/specs/v24-simulation.md (one-week customer simulation).

## v24 (2026-12-16): leftovers fixed + week / 3-month / 6-month simulation

Fix agent: body-map hands and feet redrawn (smooth mittens, arched feet); Today "Change day" and Energy rows fit at 16 dp and wrap at 200%; light theme of Today/Session/Summary and Growth sub-pages rendered, no defects; test/tap_targets_test.dart (label + 48 dp on Today, This week, Session). TalkBack itself NOT run.
Simulation (docs/research/week-simulation.md, logs in docs/research/sim-logs/, tests test/simulation_*_test.dart; 4 weeks in the normal suite, 12/26 weeks with --dart-define=SIM_WEEKS=12|26): 3 personas, XP/level/muscle level never fell in 3x182 days, no banned wording, no overflow at 100%/200%, dark/light.
Fixed from findings: F1 slow Today (planner memoised per input, planner input cached 60 s, learn() no longer per muscle group: PC 12-week 11-page tour 1.7 s, planner calls 0 ms; was 14.4 s for Today alone; phone speed unverified); F3 learning notes flip-flop (root cause: unseen plans counted as "planned"; now recorded only when a planned day is started from This week); F5 abandoned workout earned 0 XP (sets now pay at once, 100 session bonus still needs a finish; Summary measures XP from workout start); F11 week rings caption "12 of 56 sets. Teal dot: rested."; F12 "last trained N days ago" for gaps over 7 days.
Open for owner decision: F2 Today vs This week plan mismatch; F4 weights after a deload; F6 "Failed" wording; F7 add-exercise taps; F9 Core index; F10 gentler first day back; settings proposals (targets, days, kg/lb, reminders, rest default).
[ran] analyze clean; full suite +655; release/akhada-v24.apk 18.8 MB (24.0.0). Not run on a phone.

## v25 (2026-12-16): Ananta, planner-led Today, three owner-approved changes
Owner decisions applied (see decisions.md D21): rename to Ananta (visible text only; package id, database file and class names unchanged); Today follows the week planner (F2); "Back to my heavy weight" (F4); rating "Failed" shown as "Too heavy" (F6); one-tap Add an exercise on the Change day sheet (F7). Customisation held for later. Core index (F9) and gentler first day after a long gap (F10) deferred.
Changes: `AppData.plan` builds Today from `planWeek` unless a day or muscles were picked by hand (rotation `planFor` stays as fallback and manual path), with the planner's minutes and a "Next planned · Thu" label when the day is not today; new `dayTitle`, `heavierRecently` (pure Dart, 4 tests), `Plan.minutes/date`; Session shows "Back to N kg"; Change day sheet list cap 40% to 60% of the screen and a new "Add an exercise" row.
Tests: two new Today tests (Today = planner's day, minutes equal; manual day = routine); helpers pin the routine day for tests that are about logging; XP/label expectations updated.
[ran] `flutter analyze`: No issues found. `flutter test`: 01:02 +661: All tests passed! `flutter build apk --release --split-per-abi`: arm64 17.9 MB. aapt: package app.akhada.akhada, versionCode 2025, versionName 25.0.0, label 'Ananta'. `release/ananta-v25.apk` 18,816,951 bytes (md5 differs from v24); `ananta-v25-32bit.apk` 16,382,455 bytes.
[unverified] Not run on a phone or emulator. Today's planner-led plan was tested in widget tests only, not looked at on screen (no new screenshots for the "Next planned" label, the Back-to-weight text action or the taller sheet). Speed with months of real data is unverified.

## v26 (2026-12-16): full Ananta rename, UI spacing, Biceps crop, Routine add-day, gentle calendar back-logging
Changes:
- Complete internal rename from `akhada` to `ananta`: Android package `app.ananta.ananta`, database `ananta.sqlite`, Dart package `package:ananta`, `AnantaApp`, `ananta_screen.dart` / `AnantaScreen` / `AnantaGround` / `/ananta`, `ananta/device`, `anantaVersion`, `flutter/test/`, `flutter/tool/`, and `app/`.
- **Setup screen** (`lib/design/panel.dart`, `lib/screens/setup_screen.dart`): added optional flat hairline `border` on `AkPanel`; separated option cards (`Space.m`), added `t.divider` borders, highlighted selected options with `pressedTone` + `1.5 px` `t.accentLine` border + `t.accentText` check icon, and separated welcome cards.
- **Today & Shell** (`lib/screens/today_screen.dart`, `lib/design/week_rings.dart`, `lib/screens/shell.dart`): added `Space.l` gap between `This week` and `_recap` (was 0 px), widened vertical rhythm (`Space.l` around cards/sections, `Space.s` / `Space.l` / `Space.m` inside `_weekPanel`, `Space.m` between `_strength` rows), added `Space.xs` spacing in `WeekRings`, and hid the duplicate pinned `_resumeBar` on Today (`_tab == 0 && !data.restToday && !data.showWelcome`) while keeping it on other tabs with clean `Space.s`/`Space.m` padding.
- **Muscles Biceps icon** (`lib/design/body_art.dart`): re-centered `bodyCrops[MuscleGroup7.biceps]` to `Rect.fromLTRB(8, 46, 52, 90)` and `triceps` symmetrically to `Rect.fromLTRB(48, 46, 92, 90)` so Biceps aligns vertically with the other six icons.
- **Routine `My days`** (`lib/screens/routine_screen.dart`): added `Add a day` and `Pick muscles` actions when saved days exist, plus `_NewDaySheet` (`New day` -> `Add day`).
- **Gentle earlier-session logging** (`lib/data/app_data.dart`, `lib/screens/growth_pages.dart`): made all past/today dates tappable in `Growth > Session calendar`, added `AppData.logPastSession` and `setRestForDay` (XP and muscle levels only ever increase; no `"missed"` / guilt wording), added gentle empty-day rest marking and `_MissedSessionSheet` (`Log earlier session` with date steppers, `routineDays` quick-fill, exercise sets/weight/reps/hold steppers, exercise picker, and optional feel rating).
- **Tests:** added tests in `test/body_art_test.dart`, `test/database_test.dart`, `test/screen_test.dart`, `test/growth_screen_test.dart`, and `test/today_test.dart`; rendered and inspected light, dark, 200% text, and reduced-motion screenshots.
- [ran] `flutter analyze`: `No issues found! (ran in 2.2s)`. `flutter test`: `00:53 +667: All tests passed!`. `flutter build apk --release --split-per-abi`: `app-arm64-v8a-release.apk` (18.0MB / `release/ananta-v26.apk` 18,882,483 bytes), `app-armeabi-v7a-release.apk` (15.7MB / `release/ananta-v26-32bit.apk` 16,447,987 bytes), `app-x86_64-release.apk` (19.2MB). `pubspec.yaml` bumped to `26.0.0+26`, `anantaVersion` to `'26.0.0'`.
- [unverified] Not yet installed or run on a physical Android phone or emulator (`app.ananta.ananta` installs as a fresh app alongside any older `app.akhada.akhada` install). TalkBack, keyboard entry on a real device, and haptic feel on `v26` are unverified.
