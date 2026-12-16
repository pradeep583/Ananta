# F. Making a widgets-only Flutter app feel smooth and tactile (Android)

Scope: no new library, no Material widgets, Flutter 3.50 line, Android, Impeller. Existing research (docs/research-flutter.md, docs/research-ui.md) was checked by headings only. Its Haptics (sec 6) and Android performance budget (sec 8) overlap this topic and were not re-derived.

## Claims

| # | Topic | Claim | Tag |
|---|---|---|---|
| 1 | (1) Spring | SpringSimulation models a particle on a spring. It takes a SpringDescription, start, end and initial velocity, plus optional snapToEnd and tolerance. It exposes x(time), dx(time), isDone(time). | [src: https://api.flutter.dev/flutter/physics/SpringSimulation-class.html, accessed 2026-12-16] |
| 2 | (1) Spring | The documented example drives an AnimationController with animateWith, using SpringDescription mass 1.0, stiffness 300.0, damping 15.0, and an AnimatedBuilder. | [src: https://api.flutter.dev/flutter/physics/SpringSimulation-class.html, accessed 2026-12-16] |
| 3 | (1) Spring | The SpringDescription constructor, valid ranges, and the meaning of its parameters are not documented on that page. | [src: https://api.flutter.dev/flutter/physics/SpringSimulation-class.html, accessed 2026-12-16] |
| 4 | (1) Spring | The page does not define a critical-damping ratio or give guidance on critical damping. | [src: https://api.flutter.dev/flutter/physics/SpringSimulation-class.html, accessed 2026-12-16] |
| 5 | (1) Spring | With the doc example values, damping ratio = 15 / (2 * sqrt(300 * 1)) = about 0.43, so that example is underdamped (it overshoots). Critical damping for those values is damping = 2 * sqrt(stiffness * mass) = about 34.6. Standard formula, computed here by hand. | [unverified] |
| 6 | (2) Hero | Heroes are paired by tag. Each route must not contain more than one Hero per tag, and the destination Hero must exist on the first frame of the new page's animation. | [src: https://api.flutter.dev/flutter/widgets/Hero-class.html, accessed 2026-12-16] |
| 7 | (2) Hero | Heroes and the Overlay stack must be axis-aligned. The docs say "Don't rotate your heroes!" | [src: https://api.flutter.dev/flutter/widgets/Hero-class.html, accessed 2026-12-16] |
| 8 | (2) Hero | flightShuttleBuilder, createRectTween and placeholderBuilder customise the flight. The default shuttle interpolates MediaQuery paddings, so a custom builder helps when an InheritedWidget causes a visible jump. | [src: https://api.flutter.dev/flutter/widgets/Hero-class.html, accessed 2026-12-16] |
| 9 | (2) Hero | With nested Navigators, only Heroes on the top-most routes animate, and those routes must be PageRoutes. | [src: https://api.flutter.dev/flutter/widgets/Hero-class.html, accessed 2026-12-16] |
| 10 | (2) Hero | The Hero docs do not state that shared-element transitions require Material. Their samples use MaterialPageRoute, but no Material requirement is written. | [src: https://api.flutter.dev/flutter/widgets/Hero-class.html, accessed 2026-12-16] |
| 11 | (3) Impeller | Impeller is enabled by default on Android API 29+. The docs say that as of the 3.27 release it is the default for iOS and Android API 29+. | [src: https://docs.flutter.dev/perf/impeller, accessed 2026-12-16] |
| 12 | (3) Impeller | Devices on older Android versions, or without Vulkan, fall back to the legacy OpenGL renderer. The docs do not list devices and point to a "Can I use Impeller?" page. | [src: https://docs.flutter.dev/perf/impeller, accessed 2026-12-16] |
| 13 | (3) Impeller | Impeller precompiles a smaller, simpler set of shaders at engine-build time and builds pipeline state objects upfront, so they are not compiled at runtime. This is the mechanism against runtime shader-compile stutter. The docs give no jank measurements. | [src: https://docs.flutter.dev/perf/impeller, accessed 2026-12-16] |
| 14 | (3) Impeller | To opt out: `flutter run --no-enable-impeller`, or set `io.flutter.embedding.android.EnableImpeller` to false in the AndroidManifest application tag. | [src: https://docs.flutter.dev/perf/impeller, accessed 2026-12-16] |
| 15 | (3) Impeller | The rendering-performance guide advises using Impeller (the default) to avoid first-run jank in animations, and says to profile in profile mode because debug builds are not representative. | [src: https://docs.flutter.dev/perf/rendering-performance, accessed 2026-12-16] |
| 16 | (4) Cost | BackdropFilter is "relatively expensive, especially if the filter is non-local", such as a blur. | [src: https://api.flutter.dev/flutter/widgets/BackdropFilter-class.html, accessed 2026-12-16] |
| 17 | (4) Cost | Without a clip, BackdropFilter covers the full screen. Wrap it in ClipRect (or similar) that matches the child area to limit the work. | [src: https://api.flutter.dev/flutter/widgets/BackdropFilter-class.html, accessed 2026-12-16] |
| 18 | (4) Cost | To blur only one widget's own content, the BackdropFilter docs point to ImageFiltered as easier to use and much cheaper for complex filters like blurs. | [src: https://api.flutter.dev/flutter/widgets/BackdropFilter-class.html, accessed 2026-12-16] |
| 19 | (4) Cost | BackdropFilters with the same BackdropKey (or in a BackdropGroup) and identical configuration can share work. Overlapping filters should not share a key. | [src: https://api.flutter.dev/flutter/widgets/BackdropFilter-class.html, accessed 2026-12-16] |
| 20 | (4) Cost | Opacity may use saveLayer (an offscreen buffer), so it can be costly in animated content. AnimatedOpacity or FadeTransition is the usual choice. Blurred BoxShadow is costly to paint on large or animating widgets. | [unverified] (general Flutter knowledge; the fetched pages did not cover it) |
| 21 | (5) Refresh | Frame budget: about 16.7 ms per frame at 60 Hz and 8.3 ms at 120 Hz (1000/60 and 1000/120). | [unverified] (arithmetic) |
| 22 | (5) Refresh | The Android setFrameRate API needs Android 11 (API 30)+. The platform does not guarantee the requested rate. Android says to use setFrameRate in general, use preferredDisplayModeId only for resolution or forced heavy mode switches, and to call setFrameRate once, not repeatedly (frame drops). | [src: https://developer.android.com/media/optimize/performance/frame-rate, accessed 2026-12-16] |
| 23 | (5) Refresh | Flutter issue #160952 ("Frame rate is locked to 60FPS on some android devices") is open per the fetched page. A maintainer said Flutter uses standard Android frame APIs and cannot render faster if the platform does not deliver frames. No Flutter-team fix is linked. | [src: https://github.com/flutter/flutter/issues/160952, accessed 2026-12-16] |
| 24 | (5) Refresh | Third-party package refresh_rate says the Flutter engine never calls Surface.setFrameRate, which causes the 60 Hz cap. This is a package author's claim and was not confirmed against Flutter source. | [unverified] |
| 25 | (6) Back | Android 13+ predictive back needs `android:enableOnBackInvokedCallback="true"` on the application tag. PopScope (canPop, onPopInvokedWithResult) replaces WillPopScope and supports predictive back. | [src: https://docs.flutter.dev/platform-integration/android/predictive-back, accessed 2026-12-16] |
| 26 | (6) Back | From Android 14 (API 34), predictive back animations are enabled by default for system gestures when the app supports them. Flutter's default page route transitions include built-in predictive back animations. Predictive back reached Flutter stable in 3.16. | [src: https://docs.flutter.dev/platform-integration/android/predictive-back, accessed 2026-12-16]; 3.16 date: [src: https://docs.flutter.dev/release/breaking-changes/android-predictive-back, accessed 2026-12-16] |
| 27 | (7) Haptics | HapticFeedback static methods: lightImpact, mediumImpact, heavyImpact, selectionClick, vibrate, successNotification, warningNotification, errorNotification. All return Future<void>. | [src: https://api.flutter.dev/flutter/services/HapticFeedback-class.html, accessed 2026-12-16] |
| 28 | (7) Haptics | The HapticFeedback API "calls default platform behavior" and is "not suitable for precise control" of the haptic module. The page does not map methods to Android constants and does not mention the VIBRATE permission. | [src: https://api.flutter.dev/flutter/services/HapticFeedback-class.html, accessed 2026-12-16] |
| 29 | (8) Motion | Search summaries give M3 standard easing as cubic-bezier(0.2, 0, 0, 1) and duration tokens from short1 at 50 ms to extra-long4 at 1000 ms. Sources disagree on emphasized-decelerate. The official token page was not retrieved, so these are unconfirmed. | [unverified] (search summaries, not the official page) |

## What we can do with no new library

- Use SpringSimulation with AnimationController.animateWith for interactive releases; for no overshoot, set damping near the critical value (row 5).
- Use Hero with a unique tag per route, and keep heroes unrotated (rows 6-7).
- Wrap BackdropFilter in ClipRect and keep its area small, or use ImageFiltered for single-widget blur (rows 16-18).
- Prefer FadeTransition or AnimatedOpacity over Opacity in animated content (row 20, unverified).
- Use PopScope with canPop and set the manifest flag for predictive back (row 25).
- Use HapticFeedback.selectionClick for toggles and lightImpact for confirms; test on the owner's phone, because the Android mapping is undocumented (rows 27-28).
- Profile in profile mode on the owner's phone before judging smoothness (row 15).
- Leave refresh rate alone from Dart: no Flutter-team API is documented and the open issue shows no fix (rows 22-23).

## Not found

- A Flutter-team API to request 90/120 Hz from Dart (the fetched sources show only third-party packages and Android's native APIs).
- Official M3 motion token values from m3.material.io (the motion and easing-and-duration pages fetched as titles only).
- Apple HIG motion values (the Motion page fetched as a title only).
- A built-in container-transform widget in core Flutter (not searched to a conclusion; the Flutter docs fetched did not show one).
- Android-specific mapping of HapticFeedback methods to Vibrator effects.
- Mid-range Android cost numbers for BoxShadow and BackdropFilter (only qualitative guidance found).
- Flutter's SpringDescription constructor documentation (not on the fetched page).
- Any Flutter 3.50 release-note item specific to animation or haptics (not searched).
