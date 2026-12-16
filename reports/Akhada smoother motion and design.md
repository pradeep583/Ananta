# Fix broken motion first, then polish

Akhada does not need more animation first. It needs a few things repaired. Reading the code, I expect slow page exits, overlapping text on some tab switches, and press feedback that quick taps may not show. The workout screen also lost its weight field when the keyboard opened, which is now fixed. Your web app's motion guide can be built in Flutter with no new library, except that its springy overshoot breaks your current design rules. Bring the bible's calm layout to a few reading screens later, and keep glass rare. Two things need your choice: the clash between the two design documents, and Android backup, which is probably on while the app says nothing is sent anywhere.

**How to read the marks.** I did not run, build or test anything. **[code]** means I or a researcher read it in the source. **[guess]** means it is what that code should do on a phone, and nobody has seen it. Treat every **[guess]** as a thing to check.

## Some motion looks broken, so repair it first

**Fixed in `akhada-v9`, after this report was drafted.** The most serious risk was not about looks. When the keyboard opened, the workout screen and the exercise page moved the weight and reps fields out of view. A test confirmed it: the fields were gone. Both screens now keep them in place, and a new test covers this. Still check typing on your phone, because no real phone has been tried ([progress.md](../docs/progress.md)).

| Problem | What you would see | Mark |
|---|---|---|
| Workout summary, "More" options and measure screen use a route with no visual transition but a 300 ms duration ([session_screen.dart](../flutter/lib/screens/session_screen.dart)) | Page appears at once. On leaving, it stays about 300 ms, then vanishes | [guess] |
| Tab changes use 280 ms only to or from Settings, and zero elsewhere ([shell.dart](../flutter/lib/screens/shell.dart)) | After visiting Settings, two lists can overlap for a moment | [guess] |
| The pressed look starts and ends with the tap itself ([widgets.dart](../flutter/lib/widgets.dart)) | A quick tap inside a list may show nothing | [guess] |
| Deleting a set on the workout screen, or removing a saved day, has no undo | A wrong tap loses data | [code] |
| Rest bar, set rows, undo bar and setup steps appear and vanish instantly | Small jumps | [code] for the swap, [guess] for how bad |

One thing is already right. No timed animation animates layout. They use opacity, movement or custom drawing **[code]**. The only blur over scrolling content is the collapsed Settings title ([glass.dart](../flutter/lib/glass.dart)). That blur sits inside an `Opacity`, so it may pop in late while you scroll **[guess]**.

## Your web guide carries over with no new library

Flutter's own widget layer can do all of it. Move things with `SlideTransition`, `ScaleTransition` and `FadeTransition`. These avoid rebuilding and re-laying out every frame. Avoid heavy clips and nested fades during motion, because they cost the phone's graphics chip ([Flutter performance guide](https://docs.flutter.dev/perf/best-practices)). The code advice below has not been compiled.

| Guide pattern | How to do it in Akhada | My advice |
|---|---|---|
| Transform and opacity only | Already true | Keep it as a rule |
| No live blur on phones | Make the Settings title almost solid | Your choice (decision 1) |
| Ease-out timings | One shared timing file. About 100 ms press, 200 ms change, 300 ms page | 300 ms fits your current rule. The guide's 380 ms does not |
| Directional page transitions | One route for every push: small slide from the side plus fade, faster on the way back. Tabs slide from the side you move toward | Do it |
| Capped stagger | Only Settings has it now, and it replays on every visit **[code]** | Do not copy it to other tabs. Play it once per app start |
| Bottom sheet with drag | Drag down to close at 100 px or 500 px per second. Plain dim behind, no blur | Do it. Keep 280 ms in, 220 ms out, as the delete sheet does now |
| Sliding tab pill and segments | Segments already slide. Make the tab line slide too | Do it, with no overshoot |
| Press feedback | Hold the pressed look for about 100 ms, even on quick taps | Do it. No springy bounce |
| Swipe rows | Flutter has [`Dismissible`](https://api.flutter.dev/flutter/widgets/Dismissible-class.html) built in | Later. Keep the Delete button and add undo. The row gap closing animates layout |
| Show known data at once | The loading line shows immediately | Show nothing for the first moment, as [your UI rules](../docs/ui-principles.md) say |
| Rare haptics | Today steppers, toggles and segments also buzz **[code]** | See decision 3 |
| Animations-off switch | Phone setting OR an app setting, read by one shared helper | Do it |

Two details matter for the off switch. An app setting does not automatically shorten Flutter's animation controllers, so your own code must check it. The phone's "Remove animations" setting also shrinks fades to almost nothing unless a fade asks to keep its time ([AnimationBehavior](https://api.flutter.dev/flutter/animation/AnimationBehavior.html)). Gentle fades should keep theirs.

**Android back gesture.** Your routes are custom, so the page will probably not follow your finger during a back swipe **[guess]**. Flutter offers the hooks to add this ([PredictiveBackRoute](https://api.flutter.dev/flutter/widgets/PredictiveBackRoute-class.html)), and Android may need a [manifest setting](https://docs.flutter.dev/platform-integration/android/predictive-back). Test it when the shared route is built.

**Blur and speed.** Some Android phones are much slower with blur under Flutter's current renderer. One open report, from users and not confirmed by Flutter, measured 46.8 ms per frame with blur on an older graphics chip ([issue 187009](https://github.com/flutter/flutter/issues/187009)). A 60 Hz frame has about 16 ms. Your phone's earlier good numbers were for the exercise figures, not for blur or page changes ([progress.md](../docs/progress.md)). The app also measured your screen at 60 Hz. If the screen can do more, check that separately.

## Spread the bible's order and calm, not its glass

The [design bible](../DESIGN_BIBLE.md) today applies only to Settings. Its useful parts for other screens are clear groups, matching corners, one primary button, 48 dp targets and visible feedback. Its glass is the weakest part to copy. Over a flat background, translucent cards look almost the same as solid ones **[guess]**, and the bible itself says cards get no blur. Apple also advises keeping glass out of the content layer and using it sparingly ([Apple HIG, Materials](https://developer.apple.com/design/human-interface-guidelines/materials.md)).

| Screen | Advice | Why |
|---|---|---|
| Progress | Good first candidate | Short title, read-only |
| Library, Routine, Akhada | Good next candidates | Short titles, simple lists. Library needs a Back button in the bar |
| Eat | Possible, with care | Buttons inside cards need room |
| Today | Light changes only | Busy screen. Boxes everywhere would look heavy |
| Workout, exercise page | Keep plain | Used mid-set, one hand. No blur, no entrance animation |
| Setup, focus picker, summary | Keep mostly plain | Long titles would be cut off |

Two parts must be built before any rollout **[code]**. First, the Settings group and row are private to that file. Other screens' rows draw their own dividers, so putting them in a card would double the lines. Second, the collapsing title allows one line and has no Back button ([glass.dart](../flutter/lib/glass.dart)). Settings in this style has only been seen on the emulator in light theme. Dark theme, 200% text and your phone are unchecked, so it is not yet a proven template.

## Follow six phases, each with its own test

Each phase follows your project rules. It ends with a new build (the next is `akhada-v10`), raw test output, an update to [progress.md](../docs/progress.md), a list of what is unverified, and a stop for your OK. Show screens in light, dark, large text and animations off. Phases 0 to 2 need no change to your design rules.

| Phase | What | How you test it | Done when |
|---|---|---|---|
| **0. Look and measure** | No new features. Type a weight during a workout, to confirm the fix. Open and close "More". Switch Settings, Today, Eat. Record frame times for tab change, page open and Settings scroll | On your phone, profile build | Each **[guess]** above is marked real or not |
| **1. Repair** | One shared page route. Same short tab change everywhere. Visible press. Undo for both deletes. Correct the privacy sentence (decision 2) | Repeat phase 0 steps. New automatic test with the keyboard open | No lag, no overlap, every tap answers |
| **2. Continuity** | Fade and small slide for rest bar, undo bar, set rows and setup steps. Keep the current exercise in view. Setup starts each step at the top. Animations-off switch and haptics switch | One full workout with animations on, then off | No jumps. Nothing delays the next tap |
| **3. Protect the record** | Edit past sets. Save yesterday's unfinished workout. Export and restore a file | Delete the app data on a test install, then restore | Every set comes back |
| **4. Sheets and controls** | One draggable sheet for "More" and the focus picker. Sliding tab line. Back gesture. Keep each tab's scroll position | Drag, flick, tap outside, press Back | All close correctly, frames stay within 16 ms |
| **5. Style rollout** | Shared group and row. Then Progress, then Library, Routine, Akhada, one screen per build | The bible's 15-line checklist and your anti-slop list | You approve each screen before the next |

Phase 3 comes before style because it protects what you cannot get back. A workout not finished before midnight is not recorded as a session today ([progress.md](../docs/progress.md)). Strong's users also complain that they [cannot add a forgotten workout](https://apps.apple.com/us/app/strong-workout-tracker-gym-log/id464254577?see-all=reviews), in reviews from 2019 to 2023. Export probably needs a file-picker library, so I would ask you first.

Some automatic tests will need changes. One test expects the blur in the Settings title, so it fails if the header becomes solid ([screen_test.dart](../flutter/test/screen_test.dart)) **[guess]**.

**Later, only if you want them.** A history view from the workout screen. Last note per exercise, such as seat height. Your own plates and bar. Warm-up set suggestions. A rest timer in the notification shade: Android allows [Live Updates](https://developer.android.com/develop/ui/views/notifications/live-update) for a workout the user started. A home screen widget comes last, because I found only weak evidence that people want it.

**Do not do these.** Do not put glass or blur on content cards or the workout screen. Do not add bounce to actions you repeat all day. Do not add pull to refresh, because the app is offline. Do not hide bars on scroll. Do not add an animation library. Do not switch off Flutter's renderer to make blur faster. Do not add streaks, missed-day messages, confetti or anything about calories or body weight.

## Six decisions only you can make

| Decision | The problem | My recommendation |
|---|---|---|
| **1. Bible or design-taste?** | [design-taste.md](../docs/design-taste.md) rejects blur, glass, bounce and "the same rounded box around everything", and limits motion to 300 ms. The [bible](../DESIGN_BIBLE.md) asks for glass, spring motion, grouped rounded cards, shadows and page motion up to 450 ms. Project instructions name design-taste and not the bible | One rule set for the app: take the bible's grouping and spacing on reading screens. No blur, no overshoot, 300 ms at most. Make the Settings title almost solid. Then write this into both files |
| **2. Android backup** | The app says "Nothing you log is sent anywhere" ([settings_screen.dart](../flutter/lib/screens/settings_screen.dart)). The manifest sets no backup rule, and Android [backs up app data to Google Drive by default](https://developer.android.com/identity/data/autobackup) **[code]**, not tested on a phone | Keep backup, because you have no export yet. Change the words now, for example: "Akhada sends nothing. Your phone's Google backup may keep a copy." If you want it off, do it after export exists. Phone-to-phone transfer needs its [own rule](https://developer.android.com/identity/data/autobackup) |
| **3. Where to buzz** | Your guide says save, delete and swipe only. The [design system](../docs/design-system-v2.md) keeps rest-over and personal best, and says no buzz for steppers or tabs. The code buzzes on steppers | Follow the design system, add delete, add the off switch |
| **4. A file-picker library** | Export and restore probably need one. Size and licence are not researched | Allow me to compare options before phase 3 |
| **5. Rest alert outside the app** | It needs a notification. Your rule is notifications off by default | Offer it as opt-in, later |
| **6. XP for late logging** | If you add a forgotten workout, should it earn XP? | Yes, with the same daily limits, so logging late is never a loss |

## Conclusion

The gap is smaller than it looks. The app already animates the cheap way, and both design documents already agree on moving only position, size by scale and opacity, one primary action, and respect for reduced motion. So the first three phases can start before you settle the style argument, apart from the privacy sentence.

The main unknown is the phone. None of the motion problems here has been seen on a screen. Phase 0 is short and may remove some items from this list, or add to it.
