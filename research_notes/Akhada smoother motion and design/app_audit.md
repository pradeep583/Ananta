# Akhada app audit: motion and design, current code (2026-12-15)

Read-only audit of the files in `C:/Users/USER/Desktop/Gym/`. Nothing was built, run or tested; no source file or git state was touched. Source paths are relative to `C:/Users/USER/Desktop/Gym/` unless they start with `C:/`. "Guide" means the motion-guide patterns in the assignment (not a local file). "Bible" means `DESIGN_BIBLE.md`. Everything under "Inferences" is reasoning from code and needs a device or test check.

## 1. What transition, press, sheet, tab and list behaviour exists today, and what is missing or abrupt?

### Takeaway
Designed motion is concentrated in Settings (`glass.dart`); elsewhere there is a 200 ms route fade, a 100 ms press dim, a progress-bar fill, a figure loop and a logo intro, and nearly every state change swaps instantly. Reading the code also shows probable defects worth fixing before any polish: three routes that look instant going in and lag about 300 ms coming out, text ghosting on some tab switches, press feedback that probably does not show on quick taps, and a workout logger that may be rebuilt when the keyboard opens.

### Cited Findings

#### App-wide: routes
- Named routes use a fade: 200 ms push, no curve, child returned unchanged under reduced motion. No slide, no stagger. [main.dart:73-79](flutter/lib/main.dart), route table [routes.dart:15-33](flutter/lib/screens/routes.dart)
- `reverseTransitionDuration` is not set there, and the Flutter default is 300 ms, so named pages fade in over 200 ms and out over 300 ms. [pages.dart PageRouteBuilder constructor](C:/Users/USER/flutter-3.50/flutter/packages/flutter/lib/src/widgets/pages.dart)
- Three pushes bypass the fade and use a bare `PageRouteBuilder` (default: no visual transition, 300 ms duration both ways): workout summary via `pushReplacement` [session_screen.dart:148-153](flutter/lib/screens/session_screen.dart); exercise options [session_screen.dart:157-161](flutter/lib/screens/session_screen.dart); measure screen [settings_screen.dart:156-157](flutter/lib/screens/settings_screen.dart).
- Summary "Done" uses `popUntil(first)`. [summary_screen.dart:103](flutter/lib/screens/summary_screen.dart)

#### App-wide: tabs and shell
- `AnimatedSwitcher` lasts 280 ms only when going to or from tab 3 (Settings); all other switches are `Duration.zero`. The slide is 4% of width, always from the right, whatever the direction. [shell.dart:52-84](flutter/lib/screens/shell.dart)
- `AnimatedSwitcher` fixes each child's duration when the child is created and does not update it later. [animated_switcher.dart `_addEntryForNewChild`, `didUpdateWidget`](C:/Users/USER/flutter-3.50/flutter/packages/flutter/lib/src/widgets/animated_switcher.dart)
- Back from another tab sets `_tab = 0` but does not update `_from`. [shell.dart:87-92](flutter/lib/screens/shell.dart)
- Current tab mark is a 3 px top border that jumps; icon colour and label weight swap instantly; no sliding highlight, no icon pop, no haptic. [shell.dart:106-137](flutter/lib/screens/shell.dart)
- Each tab is rebuilt under a new key on switch, so tab widget state is not kept. [shell.dart:71-82](flutter/lib/screens/shell.dart)
- Setup replaces the tabs instantly once data loads on a first run. [shell.dart:45-47](flutter/lib/screens/shell.dart)

#### App-wide: press, scroll, haptics, reduced motion
- `Tap` (used by almost everything outside Settings): opacity to 0.6 over 100 ms, no scale, no curve. [widgets.dart:46-65](flutter/lib/widgets.dart)
- `Pressable` (Settings and confirm sheet): scale 0.97 plus opacity 0.7, 150 ms, `Cubic(0.22,1,0.36,1)`; no scale under reduced motion; focus ring. [glass.dart:10-12](flutter/lib/glass.dart), [glass.dart:125-158](flutter/lib/glass.dart)
- Both set the pressed state from `onTapDown` and clear it in `onTapUp`, with no minimum visible time. [widgets.dart:48-51](flutter/lib/widgets.dart), [glass.dart:132-135](flutter/lib/glass.dart)
- No `ScrollConfiguration` is set, and the widgets-layer default on Android is `GlowingOverscrollIndicator`. [scroll_configuration.dart:178-194](C:/Users/USER/flutter-3.50/flutter/packages/flutter/lib/src/widgets/scroll_configuration.dart), [main.dart:82-108](flutter/lib/main.dart)
- Under `disableAnimations`, a controller with the default `AnimationBehavior.normal` runs at 5% of its duration. [animation_controller.dart:645-651](C:/Users/USER/flutter-3.50/flutter/packages/flutter/lib/src/animation/animation_controller.dart)
- Haptics today: toggle, segment, stepper (`selectionClick`) [glass.dart:180-183](flutter/lib/glass.dart), [glass.dart:265-268](flutter/lib/glass.dart), [settings_screen.dart:214-216](flutter/lib/screens/settings_screen.dart); add set (`lightImpact`) [logger.dart:82](flutter/lib/logger.dart); personal best (`mediumImpact`) [session_screen.dart:116](flutter/lib/screens/session_screen.dart); rest over (two `vibrate`) [session_screen.dart:78-80](flutter/lib/screens/session_screen.dart); delete everything [settings_screen.dart:62](flutter/lib/screens/settings_screen.dart). Deleting a single set has none [session_screen.dart:240](flutter/lib/screens/session_screen.dart), [exercise_screen.dart:42-51](flutter/lib/screens/exercise_screen.dart).
- The design system asks for one haptics switch in Settings; the Settings groups contain none. [design-system-v2.md §7](docs/design-system-v2.md), [settings_screen.dart:87-170](flutter/lib/screens/settings_screen.dart)
- No swipe actions, pull to refresh, hide-on-scroll bars or drag handles were seen in the screen files read. [widgets.dart:233-255](flutter/lib/widgets.dart), [parts.dart:16-61](flutter/lib/screens/parts.dart)

#### Shared widgets
| Widget | Behaviour today | Missing or abrupt | Source |
|---|---|---|---|
| `TabPage` (Today, Eat, Progress) | plain `ListView`, title scrolls away | no entrance | [widgets.dart:233-255](flutter/lib/widgets.dart) |
| `SubPage` | `ListView`, text "‹ Back" that scrolls away, optional footer | back not reachable once scrolled | [parts.dart:16-61](flutter/lib/screens/parts.dart) |
| `LinkRow`, `Line` | `Tap` dim on a divider row | no swipe, no insert/remove motion | [parts.dart:190-229](flutter/lib/screens/parts.dart) |
| `Chip` | instant fill and tick; tick changes chip width | Wrap can reflow under the finger | [parts.dart:90-119](flutter/lib/screens/parts.dart) |
| `OutlineAction`, `PrimaryAction` | `Tap` dim only | instant enable/disable | [widgets.dart:69-90](flutter/lib/widgets.dart), [parts.dart:64-86](flutter/lib/screens/parts.dart) |
| `ProgressBar` | 300 ms `Transform.scale`, linear; zero under reduced motion | no ease-out | [parts.dart:123-147](flutter/lib/screens/parts.dart) |
| `UndoBar` | appears and disappears instantly, inline | no fade; pushes content | [widgets.dart:157-182](flutter/lib/widgets.dart) |
| `ProblemBanner` | instant insert | same | [widgets.dart:185-215](flutter/lib/widgets.dart) |
| `LoadingLine` | looping logo plus "Opening your log…", shown at once | guide says no spinners; screens-v2 asks for static rows after 150 ms | [widgets.dart:218-231](flutter/lib/widgets.dart), [screens-v2.md:78](docs/screens-v2.md) |
| `Counter` (Eat, Setup) | number swaps instantly | acceptable | [widgets.dart:277-321](flutter/lib/widgets.dart) |
| `Choices` | defined; no use found in `lib/` or `test/` (grep) | dead code | [widgets.dart:94-131](flutter/lib/widgets.dart) |
| `Toggle` | knob translates 280 ms spring | track colour snaps | [glass.dart:184-212](flutter/lib/glass.dart) |
| `Segments` | pill slides with `AnimatedSlide` 280 ms (matches guide) | label colour snaps | [glass.dart:237-285](flutter/lib/glass.dart) |
| `confirmDestructive` sheet | 280 ms up, 220 ms down (`easeIn`), barrier tap and Back close, Cancel autofocused | no drag handle or drag to close | [glass.dart:343-436](flutter/lib/glass.dart) |

#### Screen by screen
| Screen | What exists | Abrupt or missing | Source |
|---|---|---|---|
| Intro | 1.9 s once a day plus 0.25 s fade, about 0.4 s later, tap skips, skipped under reduced motion | full version exceeds the guide's 2 s with its fade; owner asked for it | [intro.dart:41-109](flutter/lib/logo/intro.dart), [logo.dart:19-24](flutter/lib/logo/logo.dart), [progress.md](docs/progress.md) |
| Today | static list | welcome to normal, "Hide" daily line, rest day/undo, energy chips, "Back to my routine": instant layout jumps | [today_screen.dart:71-179](flutter/lib/screens/today_screen.dart), [today_screen.dart:194-205](flutter/lib/screens/today_screen.dart) |
| Eat | static list | not-tracking swaps the whole block; "Good enough" button becomes UndoBar; "Show others" swaps three rows; Add inserts UndoBar | [eat_screen.dart:87-181](flutter/lib/screens/eat_screen.dart) |
| Progress | static boxes and bars | "easier week" section vanishes on answer | [progress_screen.dart:29-109](flutter/lib/screens/progress_screen.dart), [progress_screen.dart:215-242](flutter/lib/screens/progress_screen.dart) |
| Settings | collapsing glass title; groups fade and slide in 40 ms apart on each visit (440 ms total); glass cards; toggles; segments; confirm sheet | theme change recolours instantly; the "Everything ... was deleted" line is at the top while the user is at the bottom | [settings_screen.dart:31-44](flutter/lib/screens/settings_screen.dart), [settings_screen.dart:67-79](flutter/lib/screens/settings_screen.dart), [settings_screen.dart:172-195](flutter/lib/screens/settings_screen.dart) |
| Setup | five questions | step change swaps title and options instantly | [setup_screen.dart:24-55](flutter/lib/screens/setup_screen.dart), [setup_screen.dart:107-149](flutter/lib/screens/setup_screen.dart) |
| Session (logger) | pinned rest bar and logger | current exercise expands and collapses instantly, auto-advances after the last planned set; rest bar pops in and out and resizes the list; set rows appear and vanish instantly | [session_screen.dart:124-135](flutter/lib/screens/session_screen.dart), [session_screen.dart:395-434](flutter/lib/screens/session_screen.dart), [session_screen.dart:446-459](flutter/lib/screens/session_screen.dart) |
| Session options | full page of rows and chips | instant in, delayed out | [session_options.dart:67-132](flutter/lib/screens/session_options.dart), [ui-principles.md §3](docs/ui-principles.md) |
| Summary | static; XP, level, rank drawing | no celebration motion; instant cut in | [summary_screen.dart:46-76](flutter/lib/screens/summary_screen.dart) |
| Exercise | looping figure with pause and half speed; stills under reduced motion | set rows instant | [form_figure.dart:31-40](flutter/lib/figure/form_figure.dart), [form_figure.dart:74-124](flutter/lib/figure/form_figure.dart), [exercise_screen.dart:152-167](flutter/lib/screens/exercise_screen.dart) |
| Library | long grouped list | nothing beyond route fade | [library_screen.dart:16-33](flutter/lib/screens/library_screen.dart) |
| Routine | chips and day sections | days swap instantly on split change | [routine_screen.dart:31-58](flutter/lib/screens/routine_screen.dart) |
| Focus picker | full page with footer | list and footer change instantly; screens-v2 designs it as a sheet | [focus_screen.dart:69-131](flutter/lib/screens/focus_screen.dart), [screens-v2.md:131-167](docs/screens-v2.md) |
| Akhada | static drawing | quest state swaps instantly | [akhada_screen.dart:30-67](flutter/lib/screens/akhada_screen.dart) |
| Measure | diagnostic only | leave as is | [measure_screen.dart:84-135](flutter/lib/measure/measure_screen.dart) |

#### Delete actions without undo (bible: "offer undo where possible")
- Session set "Delete" removes at once, no undo and no confirm. [session_screen.dart:238-242](flutter/lib/screens/session_screen.dart)
- "Remove <saved day>" removes at once, no undo and no confirm. [routine_screen.dart:50-55](flutter/lib/screens/routine_screen.dart)
- The exercise page does offer undo for a set delete. [exercise_screen.dart:42-51](flutter/lib/screens/exercise_screen.dart)
- ui-principles says "Undo, don't confirm". [ui-principles.md §1](docs/ui-principles.md)

#### Specified in project docs but not found in code
- Rest bar in/out 200 ms opacity and 8 px slide; set-done tick 150 ms; level up 300 ms opacity and rise; sheet 250/200 ms; 5 s snackbar. [design-system-v2.md §5-6](docs/design-system-v2.md), [gamification-design.md:146-160](docs/gamification-design.md)

### Inferences
- **Delayed pop (high confidence).** With the default builder the popped page has nothing to animate, so exercise options, measure and summary should stay fully visible for about 300 ms after Back/Done/a choice, then vanish, with taps ignored meanwhile. Push looks like a hard cut.
- **Tab ghosting (high confidence).** A tab entry created during a move to or from Settings keeps a 280 ms reverse. Example: Settings → Today → Eat: Eat appears instantly while the old Today, with no opaque background, fades for 280 ms, so two lists overlap. Settings → system Back → Today has a similar overlap (`_from` stale).
- **Quick taps show nothing (medium-high).** Flutter's tap recogniser delays `onTapDown` when competing with a scroll; for a tap shorter than that delay, down and up arrive together and the pressed state never paints. If so, the bible's "every tap answers at once" fails for most quick taps.
- **Keyboard remount (suspected, verify first; matters more than any motion item).** `pinned` depends on `height - viewInsets.bottom > 560` ([session_screen.dart:343-344](flutter/lib/screens/session_screen.dart), [exercise_screen.dart:59-61](flutter/lib/screens/exercise_screen.dart)). On a phone about 780-830 dp tall, a roughly 300 dp keyboard crosses 560 and moves `Logger` from the pinned footer into the list. It has no `GlobalKey` across those two parents, so its state, text and focus node would be recreated, which could close the keyboard and reset the typed weight. No test calls `enterText`, and progress.md lists phone keyboard entry as unverified.
- **Overscroll glow** is probably visible (mostly on dark), is at odds with design-taste's "Neon or glow" rejection, and differs from the Android 12+ stretch.
- **Reduced motion is "instant", not "gentle fade".** The 5% scaling also shrinks the 150 ms fade written for the confirm sheet and every implicit opacity. The guide's "leaves gentle fades" needs `AnimationBehavior.preserve` (or explicit handling) on those fades.
- **Setup scroll carry-over:** the same `ListView` element is reused between steps, so scroll offset likely persists to the next question.
- **Session auto-advance** can leave the newly opened exercise off screen; nothing calls `ensureVisible`.
- The confirm sheet slides by the full screen height (the transition wraps a screen-sized child), so it enters later and faster than its own height suggests.
- Settings entrance replays on every visit and tab scroll positions reset, both from the rebuild-per-switch design.

### Gaps
- Nothing was run: none of the above was observed on screen or on a phone.
- TalkBack behaviour, 120 Hz behaviour and frame cost on the owner's phone are unknown.
- Non-widget test files were not read in full (they contain no `testWidgets`, per grep).

## 2. What would break or need care if the Settings style (grouped glass cards, collapsing title) went to other screens? Which should stay plain?

### Takeaway
The collapsing title is the riskier half: it is one line, fixed height, with no back button, while several screens have long question or exercise-name titles. Keep the workout logger, exercise page and setup plain; Progress, Library, Routine and Akhada are the natural candidates.

### Cited Findings
- `CollapsingTitle` draws 36 pt, `maxLines: 1`, no overflow handling, scaled down to about 62% when closed; heights are `40+28×scale` and `56+48×scale`. It has no slot for Back or actions. [glass.dart:290-340](flutter/lib/glass.dart)
- Long titles in `SubPage`: "What do you want from it?", "How long have you trained?" [setup_screen.dart:110-116](flutter/lib/screens/setup_screen.dart); "What are you training?" [focus_screen.dart:70](flutter/lib/screens/focus_screen.dart); exercise names [session_options.dart:68](flutter/lib/screens/session_options.dart); workout titles [summary_screen.dart:101](flutter/lib/screens/summary_screen.dart).
- `SubPage` is shared by Summary, Focus, Setup, Routine, Library, Akhada, Session options and the empty Session state, so editing it changes all of them. [parts.dart:8-61](flutter/lib/screens/parts.dart), [session_screen.dart:333-336](flutter/lib/screens/session_screen.dart)
- `_Group` and `_Row` are private to Settings; other screens use `Line`/`LinkRow`, which draw their own bottom divider and a 6 dp press shape. [settings_screen.dart:256-362](flutter/lib/screens/settings_screen.dart), [widgets.dart:258-274](flutter/lib/widgets.dart), [widgets.dart:53-61](flutter/lib/widgets.dart)
- The card comment says "20 outside, 8 of padding, 12 inside", but the padding is `Space.xs` (4). [settings_screen.dart:279-281](flutter/lib/screens/settings_screen.dart), bible concentric rule [DESIGN_BIBLE.md:39](DESIGN_BIBLE.md)
- Bible: at most 3 small blurred surfaces; cards use no blur; solid fallback under high contrast; at most one filled button. [DESIGN_BIBLE.md:44-49](DESIGN_BIBLE.md), [DESIGN_BIBLE.md:80-96](DESIGN_BIBLE.md)
- Bible applies to Settings and to screens the owner asks for; other screens follow design-taste. [DESIGN_BIBLE.md:5-7](DESIGN_BIBLE.md)
- Painters use background-relative colours: muscle-map spine in `tokens.bg`, figure skin mixed from `bg` and `ink`. [muscle_map.dart:68-76](flutter/lib/muscle_map.dart), [tokens.dart:22-23](flutter/lib/tokens.dart)
- The logger and pinned rest bar are solid `surface` with a top divider. [logger.dart:183-185](flutter/lib/logger.dart), [session_screen.dart:447-458](flutter/lib/screens/session_screen.dart)

### Inferences
| Screen | Recommendation | Why / care needed |
|---|---|---|
| Session logger | **Stay plain** | Used mid-set, one hand. Large numerals, solid footer, no entrance stagger, no blur, no collapsing title. Improve only continuity (rest bar, current exercise). |
| Exercise page | **Stay plain** | Opened mid-workout from "How"; a looping painter plus blur would cost frames; pinned logger. |
| Session options | Plain rows; better as a sheet later | Short task mid-workout. |
| Setup | **Stay plain** | Long questions would clip; one decision per step. |
| Summary | Mostly plain; a card possible for the XP block | Pinned "Done", long workout titles. |
| Focus picker | Plain or sheet | Long title, chips, pinned footer. |
| Today | Light touch only | Densest screen with several conditional blocks; the "Today" title fits a collapsing bar; cards risk design-taste's "same rounded box around everything". |
| Eat | Candidate with care | Short title; portion rows group well; counters and Add buttons must not be nested in a pressable card. |
| Progress | **Good candidate** | Short title, read-only sections. |
| Library | **Good candidate** | Long list benefits from a collapsing title; needs a back button in the bar; one card per muscle group builds that group at once (36 rows total, likely fine). |
| Routine, Akhada | Good candidates | Short titles, simple sections. |

- Putting `Line`/`LinkRow` inside `_Group` as is would double dividers and break concentric corners (6 inside 20). A shared group/row widget would be needed first.
- A pinned header can cover a target after `ensureVisible`, so taps in tests (and keyboard focus) can land under the bar.
- The Settings stagger should not be copied to other tabs as is: it delays known data, and the guide caps stagger at four blocks.
- Glass at 72% over a flat ground looks almost the same as `surface` plus a shadow; most of the visible effect is radius, edge and shadow, not translucency.

### Gaps
- Title clipping widths were not measured; it needs a golden or device check at 100% and 200% text.
- Settings glass has only been seen on the emulator in light theme ([progress.md, "Settings to DESIGN_BIBLE.md"](docs/progress.md)); dark, 200% text, animations off and phone frame rate are unverified, so it is not yet a proven template.

## 3. Is any current animation animating layout properties, or using blur over scrolling content?

### Takeaway
No timed animation animates layout: they use opacity, transforms or custom painting. There is one live blur over scrolling content, the Settings collapsed title, which the bible allows and the guide forbids.

### Cited Findings
- Animations found: `AnimatedOpacity` [widgets.dart:52](flutter/lib/widgets.dart); `AnimatedScale` + `AnimatedOpacity` [glass.dart:136-142](flutter/lib/glass.dart); `Transform.translate` tween [glass.dart:198-203](flutter/lib/glass.dart); `AnimatedSlide` [glass.dart:247-254](flutter/lib/glass.dart); `SlideTransition`/`FadeTransition` [glass.dart:359-367](flutter/lib/glass.dart), [shell.dart:62-70](flutter/lib/screens/shell.dart), [settings_screen.dart:72-78](flutter/lib/screens/settings_screen.dart), [main.dart:77-78](flutter/lib/main.dart), [intro.dart:101-104](flutter/lib/logo/intro.dart); `Transform.scale` progress fill [parts.dart:137-142](flutter/lib/screens/parts.dart); intro name `Transform.translate` + `Opacity` [intro.dart:149-155](flutter/lib/logo/intro.dart); painters for logo and figure inside `RepaintBoundary` [intro.dart:190-196](flutter/lib/logo/intro.dart), [form_figure.dart:65-72](flutter/lib/figure/form_figure.dart).
- Blur over scrolling content: `BackdropFilter`, sigma 24 plus a saturation matrix, in the collapsed Settings title, painted only once `closed > 0`. [glass.dart:53-58](flutter/lib/glass.dart), [glass.dart:310-315](flutter/lib/glass.dart), [settings_screen.dart:178](flutter/lib/screens/settings_screen.dart)
- That blurred glass is wrapped in `Opacity(opacity: closed)`. [glass.dart:311-315](flutter/lib/glass.dart)
- The other blur is the confirm sheet (over a static dimmed page, but the blurred surface moves during the slide). [glass.dart:363-366](flutter/lib/glass.dart), [glass.dart:411-413](flutter/lib/glass.dart)
- Scroll-driven (not timed) changes: header height and title scale. [glass.dart:298-333](flutter/lib/glass.dart)
- Each glass card has two `BoxShadow`s (blur 16 and 2). [glass.dart:60-79](flutter/lib/glass.dart)

### Inferences
- `Opacity` around a `BackdropFilter` usually makes the filter sample only inside the opacity layer, so during partial collapse the blur may be absent or pop in at full collapse. Check on the phone; the usual fix is to fade the tint colour, or drop the blur.
- Switching the header to near-solid (0.95) `surface` with a soft shadow would meet the guide, remove the only scrolling blur, and make the point above moot. It needs an owner decision because the bible asks for glass there, and it changes one widget test.
- The visible jumps come from instant layout changes (UndoBar, rest bar, inserted text); fade or translate the new element instead of animating height.
- Flutter's `Dismissible` (no new library) resizes the gap after a swipe, which is a layout animation; a swipe-to-delete would need `resizeDuration: null` or a custom transform to follow the guide.

### Gaps
- No profiling exists for the Settings blur. The phone numbers in progress.md cover the figure renderers only ([progress.md, Phase 1](docs/progress.md)); `measure/segments.dart` was not read in full for a blur segment.

## 4. Changes ranked by user-visible benefit against effort and risk, and tests that could be affected

### Takeaway
Fix correctness first (keyboard remount check, route lag, tab ghosting, invisible presses, missing undo); these are small and low risk. Rolling the glass style across screens is the most work and the most likely to break tests and large-text layouts, so do it last and only where the owner asks.

### Cited Findings
- All 26 widget tests are in one file; helpers advance 600 ms per action (6 × 100 ms) and never `pumpAndSettle`, so transitions up to about 500 ms finish within a step. [screen_test.dart:50-60](flutter/test/screen_test.dart)
- The test window is 360×780 dp. [screen_test.dart:25-26](flutter/test/screen_test.dart)
- Scroll helper targets `find.byType(Scrollable).first`. [screen_test.dart:69-73](flutter/test/screen_test.dart)
- Test line ranges, all in [screen_test.dart](flutter/test/screen_test.dart): intro 79-113; log set/undo 115-128; setup 130-153; focus 155-169; theme colour via `find.ancestor(of: find.text('Settings'), matching: ColoredBox).last` 171-182; delete sheet 184-209; blur count 0 then 1 211-220; keyboard Tab+Enter 222-229; workout 231-266; swap/skip 268-297; later exercise 299-311; progress 313-320; food ideas 322-343; daily line 345-357; game 359-391; delete clears XP 393-401; welcome back 403-430; rest day 432-441; food portions 443-459; weekly goal 461-469; overflow sweep over every screen in plain, 200%, dark, reduced 471-522.
- Constraints: no new library without approval; measure in release/profile on the owner's phone; screenshots in light, dark, large text and reduced motion before showing a screen. [CLAUDE.md](CLAUDE.md)

### Inferences
Effort S/M/L and risk are judgements, not measurements.

| Rank | Change | Benefit | Effort | Risk | Tests that could be affected (lines) |
|---|---|---|---|---|---|
| 0 | Verify, then fix, logger remount when the keyboard opens (keep `Logger` in one place or give it a `GlobalKey`) | Very high if real | S | Low-med (large-text layout) | 115-128, 231-266, 299-311, 471-522; add a test with view insets and `enterText` |
| 1 | One shared page route for every push (options, summary, measure, named): 32 px slide + fade, about 380 ms in, shorter out, `Cubic(0.22,1,0.36,1)` | High | S | Low | 231-266, 268-297, 359-391, 403-430, 471-522 |
| 2 | Fix tab switching: one consistent 150-200 ms fade (or directional slide) for all tabs, no stale durations | High | S | Low | 171-229, 313-343, 443-469, 471-522 (two pages briefly exist; finders must run after settle) |
| 3 | Make press feedback visible on quick taps (hold pressed state about 100-120 ms) in `Tap` and `Pressable` | High | S | Low (pending timers in tests if done with `Timer`) | potentially every test that taps |
| 4 | Undo for session set delete and saved-day removal; one haptic on delete | High (data safety) | S | Low | 115-128 pattern, 231-311; add new tests |
| 5 | Session continuity: rest bar fade + 8 px slide, set-row fade/tick, keep current exercise in view. No stagger, nothing that delays the next tap | High | M | Med | 231-311, 359-391, 403-430 |
| 6 | 150-200 ms fades for content swaps (Today blocks, Eat states, Setup steps, UndoBar); reset scroll per setup step | Med-high | S-M | Low-med (old and new both findable mid-fade) | 130-169, 322-343, 345-357, 432-459 |
| 7 | Reduced motion keeps gentle fades (`AnimationBehavior.preserve` on fades only) | Med | S | Low | 109-113, 471-522 |
| 8 | Overscroll: stretch or none instead of glow | Low-med | S | Low | none expected |
| 9 | Sliding tab highlight with small icon scale, static under reduced motion | Med | S-M | Med (overshoot and icon pop conflict with design-taste) | 171-182 is fragile to added `ColoredBox`es; many tests rely on "<name> tab" labels |
| 10 | Keep tab state (scroll, Eat page), e.g. `IndexedStack` or `PageStorageKey` | Med | S-M | Med (offstage tabs, `Scrollable.first`, Settings entrance would play once) | 171-229, 345-357, 461-469 |
| 11 | Settings header near-solid instead of blur | Low visible; performance and guide compliance | S | Low; owner decision | **211-220 would fail as written** |
| 12 | Reusable bottom sheet with drag handle and drag-to-close (100 px or 500 px/s), then use for session options and focus picker | Med | M-L | Med | 155-169, 184-209, 268-297, 471-522 |
| 13 | Swipe row to delete/edit (buttons stay) | Low-med | M | Med (gesture conflicts, layout animation) | 115-128, 231-311 |
| 14 | Glass groups and collapsing title on Progress, Library, Routine, Akhada | Med (look consistency) | L | High (large text, design-taste, tests) | 130-153, 211-220, 313-320, 359-391, 461-522 |

- Not recommended: pull to refresh (offline app, data arrives as live streams), bars that hide on scroll (at odds with "stable layout" in ui-principles), content animation on scroll, any new celebration beyond one quiet summary fade, haptics on tab or navigation.
- None of items 0-14 needs a new library.

### Gaps
- Which tests actually fail cannot be known without running them; the table is from reading the assertions.
- No frame-time data exists for page transitions or glass on the owner's phone.

## 5. Conflicts between design-taste.md (and related docs) and the design bible, plus the guide

### Takeaway
The bible reverses design-taste on blur/glass, spring motion, cards and rounded shapes, shadows and longer durations. It says it wins only on Settings and owner-requested screens, so any roll-out or guide pattern elsewhere needs an explicit owner decision.

### Cited Findings
| Topic | design-taste / other docs | Bible | Sources |
|---|---|---|---|
| Blur and glass | Reject "Glassmorphism, backdrop blur, blurred blobs" | Glass system, blur 24, saturation 1.4 | [design-taste.md:37](docs/design-taste.md), [DESIGN_BIBLE.md:25-49](DESIGN_BIBLE.md) |
| Spring / bounce | Reject "bounce or spring" | "Interruptible spring motion", "Spring physics" | [design-taste.md:46](docs/design-taste.md), [DESIGN_BIBLE.md:16-17](DESIGN_BIBLE.md), [DESIGN_BIBLE.md:53-57](DESIGN_BIBLE.md) |
| Duration | "300 ms or less"; ui-principles press 100, base 200, slow 300 | micro 120-180, standard 220-320, page 350-450 | [design-taste.md:61](docs/design-taste.md), [ui-principles.md §7, §9](docs/ui-principles.md), [DESIGN_BIBLE.md:53-57](DESIGN_BIBLE.md) |
| Easing | ease-out in, ease-in out | one spring-like curve | [ui-principles.md §7](docs/ui-principles.md), [DESIGN_BIBLE.md:55](DESIGN_BIBLE.md) |
| Purpose | every motion explains a change | staggered list entrance; "things visibly travel" | [design-taste.md:45-46](docs/design-taste.md), [DESIGN_BIBLE.md:19,60](DESIGN_BIBLE.md) |
| Press | opacity only, 100 ms | scale 0.97 | [design-system-v2.md §6](docs/design-system-v2.md), [DESIGN_BIBLE.md:59](DESIGN_BIBLE.md) |
| Cards | "Flat surfaces, thin dividers"; reject identical cards and "same rounded box around everything" | grouped glass cards, "large rounded shapes" | [design-taste.md:41-43,55](docs/design-taste.md), [DESIGN_BIBLE.md:19,45](DESIGN_BIBLE.md) |
| Radius | 0 rows, 6 buttons, 12 sheet tops | 8, 12, 20, 28 | [design-taste.md:32](docs/design-taste.md), [DESIGN_BIBLE.md:39](DESIGN_BIBLE.md) |
| Shadows | "no card shadows" | two-layer shadow | [ui-principles.md §9](docs/ui-principles.md), [DESIGN_BIBLE.md:34](DESIGN_BIBLE.md) |
| Large title | title 28/32 | 36 collapsing to 22 | [ui-principles.md §9](docs/ui-principles.md), [DESIGN_BIBLE.md:41](DESIGN_BIBLE.md) |
| Targets | 44 px or more | 48 dp (stricter, compatible) | [design-taste.md:60](docs/design-taste.md), [DESIGN_BIBLE.md:70](DESIGN_BIBLE.md) |

- Agreements: one primary action, reduced motion honoured, no guilt or food judgement, transform/opacity animation, one short celebration. [DESIGN_BIBLE.md:21-23,62-66](DESIGN_BIBLE.md), [gamification-design.md:156-172](docs/gamification-design.md)
- CLAUDE.md requires running the design-taste anti-slop checklist before showing any screen and says it wins over the listed docs; DESIGN_BIBLE.md is not in that list. [CLAUDE.md](CLAUDE.md)
- The implemented curve `Cubic(0.22,1,0.36,1)` has no control-point y above 1, so it does not overshoot. [glass.dart:11](flutter/lib/glass.dart)

### Inferences
- **Guide against the project docs:** the springy press `cubic-bezier(0.34,1.56,0.64,1)`, the spring tab highlight and the icon pop from 0.7 conflict with "no bounce or spring" (the first overshoots by construction). The 360 ms sheet and 380 ms page exceed design-taste's 300 ms; the bible's "standard 220-320 ms", which names sheets, also excludes a 360 ms sheet. Guide stagger (45 ms, cap 4) differs from the bible's (40 ms, cap 6).
- **Guide haptics against current code and docs:** toggle, segment and stepper haptics exist today; the guide allows only save, delete and swipe threshold; design-system-v2 says none for stepper, chip and tab.
- **Safe common ground needing no rule change:** ease-out, transform/opacity only, 120-150 ms press without overshoot, 150-200 ms fades, visible feedback, undo, following the system reduce-motion setting.

### Gaps
- No document says whether the guide's patterns may override design-taste outside Settings; only the owner can decide.
- The owner's preference on the glass look beyond Settings is not recorded in the files read.
