# Flutter research (Phase 1)

All sources checked **2026-12-14**. Tags: **[O]** official docs or registry, **[T]** third party or a
search summary (not opened by me), **[M]** measured here (see `progress.md`), **[J]** my judgement.
"Unverified" means I could not confirm it.

## Recommendation in one table

| Question | Recommendation | Confidence |
|---|---|---|
| Framework | Flutter (already decided); current stable 3.50.3 | high |
| Form figures | `CustomPainter`, no library. Revisit after the phone numbers | medium |
| Storage | Drift on SQLite | medium |
| State | Built-in `ChangeNotifier`/`ValueNotifier` first; add Riverpod only if it hurts | medium |
| Sync (Phase 5) | `supabase_flutter`, with our own outbox; evaluate PowerSync | low |
| Haptics | Built-in `HapticFeedback` | high |
| Fonts | Bundle three Barlow TTFs; `fontFamilyFallback` for ₹ | high |
| Web | Not now. Decide in Phase 5 by measuring against a small Vite companion | medium |

## 1. Flutter or Kotlin + Compose

| | Flutter | Kotlin + Jetpack Compose |
|---|---|---|
| Rendering | Own engine (Impeller); default on Android API 29+, OpenGL fallback below [O1] | Android's own toolkit [J] |
| Startup and jank aids | Ahead-of-time compiled Dart [O2] | Baseline Profiles: about 30% faster code execution from first launch [O3] |
| App size | Includes the engine. A default release APK is not the download size [O4] | Smaller expected; **unverified**, no measurement |
| Web later | Same code, with limits (section 9) | Separate app [J] |
| Android features (notifications, widgets, Health Connect) | Through plugins [J] | Direct [J] |

**Verdict [J]:** Compose would be leaner and closer to Android. Flutter is reasonable because the
figures are custom drawing (which Flutter does well) and web is a later goal. If web were dropped,
Compose would be worth reconsidering. I did not build a Compose version, so there is no like-for-like
comparison.

## 2. Animation: CustomPainter, Rive, Lottie

| | CustomPainter | Rive | Lottie |
|---|---|---|---|
| Library | none | `rive` 0.14.11, MIT, published 2026-08-03 [O5] | `lottie` 3.8.2, MIT, 2026-11-02 [O6] |
| Native code | none | `rive_native`; own renderer or Flutter's [O7] | pure Dart [J], **unverified** |
| Authoring | Dart code | Editor, or the Rive CLI, where a coding agent writes markup [O8] | After Effects or LottieFiles |
| Cost | none | Free exports play a Rive splash screen [O9]. Saving a `.riv` needs a signed-in account [M] | tool costs **unverified** |
| Colours from design tokens | direct | needs data binding or recolouring [J] | value delegates [J] |
| Same pose logic as tests | yes, pure Dart | no, the motion lives in the file [J] | no |
| Designer can edit without code | no | yes | yes |

**Verdict [J]:** for a side view moving between two poses, CustomPainter is the simplest: no
library, no account, colours and poses come straight from code. Rive earns its place if an
illustrator later draws richer figures. Measured comparison: `progress.md`. Lottie was not
measured.

## 3. Local storage: Drift or Isar

| | Drift (SQLite) | Isar |
|---|---|---|
| Latest | `drift` 2.36.0, 2026-12-09, MIT [O10] | `isar` 3.1.0+1, **2023-04-25**, Apache-2.0 [O11] |
| Fork | none needed | `isar_community` 3.4.1, 2026-10-13 [O12]; a community fork for fixes to v3 [T1] |
| Migrations | built in, with transactions and reactive queries [O13] | **unverified** |
| Web | supported [O13] | the original's v4 is described as not production ready [T1] |
| Native library | `sqlite3` 3.x bundles it; `sqlite3_flutter_libs` is end of life and no longer needed [O14] | own native core [J] |

**Verdict [J]:** Drift. The data is relational (exercises, sessions, sets), it needs migrations, and
the original Isar has had no release in over three years. SQL also maps well to Supabase's Postgres.

## 4. State management

Flutter's own docs teach `ChangeNotifier` with `ListenableBuilder` [O15]. Options:
`flutter_riverpod` 3.5.0, `flutter_bloc` 9.1.3, `provider` 6.1.6, all MIT [O16].

**Verdict [J]:** four tabs and local data do not need a library yet. Drift already gives streams.
Keep state in small notifiers; ask before adding Riverpod if wiring becomes repetitive.

## 5. Supabase (Phase 5)

`supabase_flutter` 2.18.5, MIT, published 2026-12-11, needs Flutter 3.35 or newer [O17]. It covers
database, auth, realtime, functions and storage [O18]. I found no built-in offline database or
conflict handling in the pages I read (**unverified**). PowerSync offers a local SQLite copy that
syncs with Supabase [O19]; it is another service and library, so it needs its own comparison in
Phase 5. Row-level security is a Postgres feature configured server-side.

## 6. Haptics

`HapticFeedback` ships with Flutter: light, medium and heavy impact, and vibrate [O20]. That covers
set saved and level up with no library. How these feel on a given phone is **unverified** until
tried. `gaimon` 1.5.1 and `vibration` 3.3.0 exist if richer patterns are needed [O21].

## 7. Fonts and ₹

- Flutter takes TTF or OTF files listed in `pubspec.yaml`. Three Barlow files, OFL, about 105 KB
  each [M].
- Barlow has no ₹ glyph [M, Phase 0B]. `TextStyle.fontFamilyFallback` uses other fonts only for
  missing glyphs, then the system fallback fonts [O22]. Whether the phone's system font shows ₹ is
  checked on the device.
- `google_fonts` (runtime download) is not used: the app must work offline.

## 8. Android performance budget

Outside limits:

- 60 fps needs a frame about every 16 ms; profile on a physical device [O23].
- Android vitals: slow frame over 16 ms, frozen frame over 700 ms [T2].
- Cold start: aim for 500 ms or less; Play warns at 5 s [T2].
- Google Play: new apps must target API 36 from 2026-08-31, and support 16 KB pages [T3]. Flutter
  3.50 defaults to target 36 and minSdk 24 [T4].

The budget proposed from our own numbers is in `progress.md`.

## 9. Is Flutter web worth it?

- Flutter's own FAQ says it is not suitable for text-rich static sites, and points to other tools
  where SEO matters [O24].
- It draws to a canvas with CanvasKit or Skwasm [O25]. The extra download for that engine is about
  1.1 to 1.5 MB [T5], against 75 KB of JavaScript for the whole Vite slice [M].
- Wasm builds fall back to JavaScript where WasmGC is missing; some setups need cross-origin
  headers [O26].

**Verdict [J]:** acceptable for a signed-in companion, poor for a public first visit on a slow
network. Keep XP and rank rules in pure Dart, and decide in Phase 5 by measurement.

## Sources

| ID | URL |
|---|---|
| O1 | https://docs.flutter.dev/perf/impeller |
| O2 | https://docs.flutter.dev/resources/faq |
| O3 | https://developer.android.com/develop/ui/compose/performance/baseline-profiles |
| O4 | https://docs.flutter.dev/perf/app-size |
| O5 | https://pub.dev/packages/rive |
| O6 | https://pub.dev/packages/lottie |
| O7 | https://rive.app/docs/runtimes/flutter/flutter |
| O8 | https://rive.app/docs/cli/overview |
| O9 | https://rive.app/pricing |
| O10 | https://pub.dev/packages/drift |
| O11 | https://pub.dev/packages/isar |
| O12 | https://pub.dev/packages/isar_community |
| O13 | https://pub.dev/packages/drift |
| O14 | https://pub.dev/packages/sqlite3_flutter_libs |
| O15 | https://docs.flutter.dev/get-started/fundamentals/state-management |
| O16 | https://pub.dev/packages/flutter_riverpod , /flutter_bloc , /provider |
| O17 | https://pub.dev/packages/supabase_flutter |
| O18 | https://supabase.com/docs/reference/dart/introduction |
| O19 | https://docs.powersync.com/client-sdks/reference/flutter |
| O20 | https://api.flutter.dev/flutter/services/HapticFeedback-class.html |
| O21 | https://pub.dev/packages/gaimon , /vibration |
| O22 | https://api.flutter.dev/flutter/painting/TextStyle-class.html |
| O23 | https://docs.flutter.dev/perf/ui-performance |
| O24 | https://docs.flutter.dev/platform-integration/web/faq |
| O25 | https://docs.flutter.dev/platform-integration/web/renderers |
| O26 | https://docs.flutter.dev/platform-integration/web/wasm |
| T1 | https://pub.dev/documentation/isar_community/latest/ and https://dev.co/databases/open-source/isar |
| T2 | https://developer.android.com/topic/performance/vitals/render and https://developer.android.com/studio/profile/measuring-performance |
| T3 | https://developer.android.com/google/play/requirements/target-sdk |
| T4 | https://flutter.dev/blog/whats-new-in-flutter-3-50 |
| T5 | https://docs.flutter.dev/platform-integration/web/renderers (figure from a search summary) |
