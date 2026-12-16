# UX and product possibilities for a calm, offline gym logger, and where "glass" should not go

Research date: 2026-12-15. "Seen via search summary" means the page itself was not opened, so treat the claim as weaker. Effort and risk ratings, and everything under "Inferences", are judgement and were not tested.

## What do users of current strength-logging apps praise and complain about in the logging flow?

### Takeaway
Praise centres on speed, a minimal screen, the automatic rest timer and seeing last session's numbers. Complaints centre on not being able to add or fix a workout after the fact, rigid exercise data, and clutter or paywalls. The evidence is thin: the only review text read directly is Apple's page for Strong, with reviews from 2019 to 2023.

### Cited Findings
- Reviewers call Strong quick and intuitive for logging sets, weight and reps. (reviews date 2019 to 2023) — [App Store reviews, Strong](https://apps.apple.com/us/app/strong-workout-tracker-gym-log/id464254577?see-all=reviews)
- The automatic rest timer was the most cited feature in those reviews; users liked not having to track rest themselves. — [App Store reviews, Strong](https://apps.apple.com/us/app/strong-workout-tracker-gym-log/id464254577?see-all=reviews)
- Users valued per-exercise charts and last session's lifts when deciding whether to go heavier. — [App Store reviews, Strong](https://apps.apple.com/us/app/strong-workout-tracker-gym-log/id464254577?see-all=reviews)
- Complaints: cannot add a forgotten workout afterwards; cannot reopen or merge a finished workout; a workout timer that could not be paused; cannot rename built-in exercises, unhide hidden ones or convert records between exercise types. — [App Store reviews, Strong](https://apps.apple.com/us/app/strong-workout-tracker-gym-log/id464254577?see-all=reviews)
- Hevy lets people choose whether "previous" values come from the last time the exercise was done anywhere, or only within the current routine. — [Hevy help/features](https://help.hevyapp.com/hc/en-us/articles/33882110558743-Workout-Settings-Preferences-Timer-Warm-up-calculator-Plate-Calculator-Smart-Superset-Scrolling) (seen via search summary; vendor source)
- Hevy's warm-up calculator (percentage-based sets, rounded to available plates) is a paid feature; its plate calculator is for barbells only. — [Hevy help](https://help.hevyapp.com/hc/en-us/articles/33882110558743-Workout-Settings-Preferences-Timer-Warm-up-calculator-Plate-Calculator-Smart-Superset-Scrolling) (seen via search summary)
- A third-party comparison quotes a user preferring Strong because Hevy has too much going on. — [aitoolsbakery](https://aitoolsbakery.com/blog/hevy-vs-strong-app/) (low-reliability affiliate-style blog, seen via search summary)
- An aggregator lists paid-tier gating as the top Hevy complaint and logging as the top praise. — [marlvel.ai](https://marlvel.ai/intel-report/health-fitness/com-hevyapp-hevy) (machine-generated report site; low reliability, seen via search summary)

### Inferences
- The app's one-button-per-set screen and "Last time" line already match the two most praised things. The gap users elsewhere feel most is correction after the fact.
- A checked fact about this codebase: `lib/screens/session_screen.dart` shows "Last time" and can delete a set. `docs/progress.md` records that a workout not finished before midnight is not recorded as a session. That is the same class of problem as the "forgot to log it" complaint.
- Because users in other apps complain about clutter and paywalls, adding options on the session screen itself is riskier than putting them behind the per-exercise sheet.

### Gaps
- No Google Play review text, Reddit thread or 2025 to 2026 primary review corpus was retrieved. Searches returned vendor pages, blogs and GitHub repos.
- No reliable data on how often each complaint occurs.
- No user research on "one button per set" versus spreadsheet-style set tables.

## Which offline features are most requested (export/backup, rest timer in the notification shade, home screen widget, plate calculator, exercise history, editing past sessions)?

### Takeaway
No source ranks these by demand. The best-supported needs are editing or backfilling past sessions, exercise history, and a rest timer visible outside the app; export/backup is common in competing apps and matters more here because there is no account. Widgets have only weak evidence, and the plate calculator already exists.

### Cited Findings
- Editing past workouts: a Strong reviewer asks to add or edit past workouts because sessions get forgotten or started late. — [App Store, Strong](https://apps.apple.com/sg/app/strong-workout-tracker-gym-log/id464254577) (seen via search summary)
- Export: Strong exports CSV, and its help centre says those files cannot be imported back, so it is an exit path and not a restore. — [Strong Help Center](https://help.strongapp.io/article/235-export-workout-data) (seen via search summary). A Play listing release note mentions "CSV Import", which may conflict. — [Google Play, Strong](https://play.google.com/store/apps/details?id=io.strongapp.strong&hl=en_GB) (unresolved)
- A vendor roundup of Reddit opinion names plate calculator, rest timer with notifications and easy export as often-mentioned. — [Setgraph](https://setgraph.app/es/ai-blog/best-workout-tracker-app-reddit) (competitor marketing; low reliability, seen via search summary)
- Open-source workout apps have issues asking for a lock/home screen widget showing the rest timer, current exercise and next set, and for a one-tap "start next workout" widget plus a rest-timer Quick Settings tile. openGym's releases describe a rest countdown notification with pause, plus/minus 15 s and skip. — [openGym issue](https://github.com/DuarteSantos8/openGym/issues/125), [openGym releases](https://github.com/DuarteSantos8/openGym/releases), [kalimory issue](https://github.com/WildeBeast2521/kalimory/issues/173) (single threads in small projects, seen via search summary; not proof of wide demand)
- Android Live Updates are for ongoing, user-initiated, time-sensitive activities, and starting a workout is named as an example of user initiation. They must not be used just for quick access to app features; Google points to widgets or Quick Settings tiles for that. — [Android Developers: Live Updates](https://developer.android.com/develop/ui/views/notifications/live-update)
- Live Updates need `POST_PROMOTED_NOTIFICATIONS`, an ongoing notification, a supported style and no custom RemoteViews; users can turn them off, and Google says not to repost dismissed ones. They can show a chronometer countdown in a status chip. — [Android Developers: Live Updates](https://developer.android.com/develop/ui/views/notifications/live-update)
- Widgets are meant for small, glanceable information or a few controls, and support only tap and vertical swipe. — [Android Developers: widgets](https://developer.android.com/develop/ui/views/appwidgets/overview)
- Android Auto Backup is on by default for apps targeting API 23+ (`android:allowBackup` defaults to true). It copies app files and databases to the user's Google Drive, up to 25 MB, end-to-end encrypted on Android 9+ with a screen lock, roughly nightly on Wi-Fi when idle, and may never run on a phone with no network. — [Android Developers: Auto Backup](https://developer.android.com/identity/data/autobackup)
- On Android 12+, `allowBackup="false"` may stop cloud backup but not device-to-device transfer on some makers' phones; `data-extraction-rules` controls each separately. — [Android Developers: Auto Backup](https://developer.android.com/identity/data/autobackup)
- Fitness-app harm evidence: a study of social posts about five apps found shame and demotivation among negative posts, including over lost streaks and missed goals; it examined only negative posts. — [UCL](https://www.ucl.ac.uk/news/2025/oct/emotional-strain-fitness-and-calorie-counting-apps-revealed) (seen via search summary; direct fetch returned 403). The apps were fitness and calorie apps, so transfer to this app is limited.
- A preregistered experiment found competition-style gamification raised stress, while self-exploration designs reduced negative outcomes. — [Bai et al., Lancaster eprint](https://eprints.lancs.ac.uk/id/eprint/236648/) (seen via search summary)

### Inferences

#### Checked against the project code
- `android/app/src/main/AndroidManifest.xml` sets no backup attribute (a search for "backup" in the Flutter folder's XML found nothing), so by the documented default the database is probably being backed up to Google Drive on phones with backup on. This has not been tested on a device. It is relevant to any "no accounts, no network, data stays on this phone" claim. The app itself needs no network for it; the system does the upload.
- INTERNET permission appears only in the debug and profile manifests, not the main one.
- A plate calculator (`platesFor` in `lib/domain/overload.dart`, UI in `session_options.dart`), undo, warm-up flags and set notes already exist. Delete-everything exists with no export.

#### Shortlist (ordered by value for effort)
| # | Idea | Problem it solves | Evidence | Effort | Risk: guilt / compulsion / clutter |
|---|---|---|---|---|---|
| 1 | Edit any past set or session (weight, reps, date), and add a forgotten workout | Typos and late or missed logging poison history and targets | Strong reviews (above) | M (XP rules need care: XP never decreases; decide whether backfill earns XP) | Low. Keep it under History; no "missed day" markers |
| 2 | Export and import a file through the system file picker (full JSON to restore, CSV to read) | No account means a lost phone or "delete everything" loses all | Competitors offer it; Strong's is one-way | M (likely a file-picker library: ask first) | None |
| 3 | Decide and state the backup policy: keep Auto Backup and say so in Settings, or opt out | Silent cloud copy versus silent data loss | Android docs | S | None. Opting out without item 2 increases data loss |
| 4 | Finish an unfinished workout from a previous day ("Save yesterday's session?") | Known midnight limitation | Project's own progress log | S | Low if neutral and asked once |
| 5 | Exercise history sheet from the session screen: recent sessions, best set, note | "What did I do, can I go heavier?" without leaving the workout | Strong and Hevy users value history | S to M | Low clutter if one tap away. Avoid red "down" trends |
| 6 | Carry the last exercise note forward ("seat height 4") | Machine settings get forgotten | Judgement; no source found | S | Low |
| 7 | Rest timer in the notification shade or as a Live Update, with skip and plus 15 s, only while a workout is running | Phone locked or in another app; current design keeps the screen on instead | openGym, kalimory; Android Live Update guidance | M (native work or a library; permission) | Conflicts with "notifications off by default": ask in context, opt in, never post anything else. Low compulsion |
| 8 | Show how a target was chosen ("3 x 8 last time at 40, try 42.5") with a one-tap "keep last weight" | Unexplained progression feels like pressure | Judgement | S | Reduces guilt if declining is free |
| 9 | Warm-up set suggestions rounded to real plates | Mental arithmetic before heavy lifts | Hevy sells it | S (plate maths exists) | Clutter if always shown; put behind the sheet |
| 10 | "My plates and bar" setting | Plate calculator suggests plates the gym lacks | Hevy rounding setting; a PWA does it (search summary) | S | None |
| 11 | Home screen widget: today's plan, tap to start | One tap to start | Weak: a few open-source requests | M to L (native Android widget) | A widget that shows a weekly count or "not done today" can read as guilt. Show the plan name only |
| 12 | Quick Settings tile for rest timer | Timer without opening the app | One GitHub issue | S to M | Low, but niche |

- Suggested first group: 3, 1, 2, 4. They protect the user's record and add no pressure.
- Skip: streaks, "you missed" reminders, leaderboards, share prompts, anything about calories or body weight.

### Gaps
- No data ranking offline features by user demand.
- No primary evidence for widgets or exercise notes being widely wanted.
- Flutter library choices, sizes and licences for file picking, notifications or widgets were not researched.
- Storage Access Framework documentation was not retrieved.
- Live Update support on Samsung One UI (the owner's phone) was not checked; Google says phone makers can add eligibility rules.

## Where do design guidelines say to keep surfaces solid rather than translucent?

### Takeaway
Apple says glass belongs only on a floating layer of controls and navigation, never in the content layer, and should be used sparingly. Legibility sources agree that text over busy or text-filled backgrounds needs a more opaque surface, and that glass needs a solid fallback. No official Material page saying where not to blur was found.

### Cited Findings

#### Apple (HIG, Materials, last change listed September 2025)
- Do not use Liquid Glass in the content layer; it adds complexity and muddles hierarchy. Use standard materials there. Exception: sliders and toggles may take the glass look only while being operated. — [Apple HIG: Materials](https://developer.apple.com/design/human-interface-guidelines/materials.md)
- Use it sparingly on custom controls, only for the most important functional elements. — [Apple HIG: Materials](https://developer.apple.com/design/human-interface-guidelines/materials.md)
- Use the more opaque "regular" variant where the background may hurt legibility or the component has a lot of text (alerts, sidebars, popovers). Use "clear" only over visually rich media, with a 35% dark dimming layer if that media is bright. — [Apple HIG: Materials](https://developer.apple.com/design/human-interface-guidelines/materials.md)
- Thicker, more opaque materials give better contrast for text and fine detail; avoid the faintest label level on thin materials. Appearance changes under Reduce Transparency and Increase Contrast. — [Apple HIG: Materials](https://developer.apple.com/design/human-interface-guidelines/materials.md)

#### Legibility and accessibility
- NN/g on glassmorphism: add more blur over complex backgrounds, keep backgrounds behind translucent elements simple, check contrast by sampling the real background, and offer a transparency or contrast control where feasible; otherwise make sure the glass meets WCAG. It gives no numeric blur threshold. — [NN/g: Glassmorphism](https://www.nngroup.com/articles/glassmorphism/)
- WCAG text minimums are 4.5:1 (normal) and 3:1 (large). — [WCAG 1.4.3](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) (cited from the project's ui-principles document; not re-opened)
- WCAG 2.3.3 (Level AAA) asks that interaction-triggered motion can be disabled unless essential; colour, blur and opacity changes that do not move or resize are generally outside its definition. — [accsible.com](https://accsible.com/kb/wcag-2-3-3-animation-from-interactions) (seen via search summary; secondary source)
- Android offers a "Remove animations" accessibility setting. — [Ionic accessibility guide](https://ionic.io/docs/accessibility/motion) (seen via search summary; secondary)

#### Reported criticisms of Liquid Glass
- NN/g found translucent controls often hard to see, text over text unreadable, a pale search bar easy to miss, repeated animation turning from delight into distraction, smaller and crowded tap targets, and controls that appear and vanish by context. — [NN/g: Liquid Glass](https://nngroup.com/articles/liquid-glass)
- Apple added a "Tinted" option in iOS 26.1 after complaints. — [Gulf News](https://gulfnews.com/technology/companies/apple-yields-tinted-control-in-ios-261-beta-4-tones-down-liquid-glass-after-backlash-1.500315176) (seen via search summary)
- At WWDC 2026 Apple announced an iOS 27 slider from ultra-clear to fully tinted, with readability changes; glass cannot be turned off entirely. — [Gear Patrol](https://gearpatrol.com/tech/wwdc-ios-27-liquid-glass-slider), [TechRadar](https://www.techradar.com/phones/ios/liquid-glass-isnt-going-anywhere-in-ios-27-but-theres-good-news-for-its-readability) (seen via search summary; secondary)

#### Google: Material 3 Expressive and motion
- The expressive motion scheme is recommended for prominent elements and hero interactions; the standard scheme is for utilitarian elements and recurring interactions. — [Android Developers: MotionScheme](https://developer.android.com/reference/kotlin/androidx/compose/material3/MotionScheme)
- Spatial specs (position, shape, bounds) may overshoot; colour and alpha should use effects specs, which do not. — [Android Developers: MotionScheme](https://developer.android.com/reference/kotlin/androidx/compose/material3/MotionScheme)
- Google's own research: expressive designs let participants find key elements up to four times faster and reduced age differences in visual search; but usability fell when a familiar list became scattered art and when text labels were removed. A strong minority preferred calmer versions, and Google says it is not one-size-fits-all (a banking app may not suit it). The page reports no separate findings on motion. — [Google Design](https://design.google/library/expressive-material-design-google-research) (vendor research, not independently replicated)

#### Flutter cost of blur
- `BackdropFilter` is documented as relatively expensive, especially for blur; clip it to the area needed, group identical filters with `BackdropGroup`, and use `ImageFiltered` when only one widget needs blurring. — [Flutter API: BackdropFilter](https://api.flutter.dev/flutter/widgets/BackdropFilter-class.html)

### Inferences
- Applying Apple's rule to this app: glass is defensible on the tab bar, a top app bar that content scrolls under, and possibly sheets or a floating rest timer. Keep solid: the session screen's set rows and set button, weight/rep numbers, targets, exercise cues, heat map and charts, food counters, lists, settings rows, dialogs with destructive choices, and any text read at arm's length. "Glass across the app" as content cards would contradict the HIG.
- Motion: use standard (no overshoot) motion for set logging, steppers, rest timer and navigation, which repeat many times per session. Any spring overshoot belongs, if anywhere, to rare moments such as level-up, and never on colour or opacity.
- Project conflict to settle: `docs/design-taste.md` rejects backdrop blur and spring or bounce; `DESIGN_BIBLE.md` (per progress log) allows them and is applied to Settings. `docs/progress.md` and `CLAUDE.md` should end up agreeing on one.
- Code observation, `lib/glass.dart`: fill is 72% opaque, blur sigma 24, and it becomes solid when `MediaQuery.highContrastOf` is true; motion respects `disableAnimations`; the "spring" curve `Cubic(0.22, 1, 0.36, 1)` has no overshoot. Flutter documents `highContrast` as supported on iOS and on Android API 34+ only ([Flutter API](https://api.flutter.dev/flutter/dart-ui/AccessibilityFeatures/highContrast.html)). The owner's phone (API 37) is in range, but older Android phones never get the solid fallback, so an in-app "Solid surfaces" switch is worth considering. Not tested on a device.
- Any blur over scrolling content should be profiled on the real phone; the project's existing frame numbers were measured without it.

### Gaps
- m3.material.io pages were not retrieved. No official Google statement on where not to use blur or translucency was found, nor on Android 17 transparency or blur accessibility settings.
- No independent or peer-reviewed study measuring legibility of Liquid Glass or glassmorphism was found.
- The exact wording of Apple's accessibility and motion pages was not opened; only the Materials page was read.
- No benchmark of BackdropFilter cost on a phone comparable to the owner's Samsung.
