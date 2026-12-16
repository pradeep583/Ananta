# Smooth transitions in Flutter on mid-range Android (framework only, `widgets.dart`)

Researched 2026-12-15. All code below is the researcher's own sketch: it has NOT been compiled or run. Statements marked "(background knowledge)" were not checked against a source in this pass.

## Which techniques animate only transforms and opacity, and which hidden costs matter?

### Takeaway
Drive motion with the explicit transition widgets (`SlideTransition`, `ScaleTransition`, `FadeTransition`) or a painter listening to a controller, so no build or layout happens per frame. The real costs on phones are offscreen buffers (`saveLayer`, partial opacity, some clips) and above all backdrop blur.

### Cited Findings
- `saveLayer()` allocates an offscreen buffer and may force a render-target switch, which is particularly disruptive on mobile GPUs. `ShaderMask`, `ColorFilter`, some `Chip`s and `Text` with an overflow shader can trigger it. DevTools can show `saveLayer` events. — [Flutter performance best practices](https://docs.flutter.dev/perf/best-practices)
- Clipping does not call `saveLayer()` unless `Clip.antiAliasWithSaveLayer` is requested, but is "still costly". Prefer a `borderRadius` on the decoration over a clip, and avoid clipping during animation. — [Flutter performance best practices](https://docs.flutter.dev/perf/best-practices)
- Pass the static subtree as `AnimatedBuilder`'s `child` so it is not rebuilt on every tick. — [Flutter performance best practices](https://docs.flutter.dev/perf/best-practices)
- `Opacity` between 0.0 and 1.0 is relatively expensive (child painted into an intermediate buffer). At 0.0 the child is not painted, at 1.0 it is painted directly. To animate, use `FadeTransition` or `AnimatedOpacity`. For a single colour or image, put the alpha in the colour or image. — [Opacity API](https://api.flutter.dev/flutter/widgets/Opacity-class.html)
- `FadeTransition` does not paint the child at zero opacity, but the child still receives hits; pair it with `IgnorePointer`. — [FadeTransition API](https://api.flutter.dev/flutter/widgets/FadeTransition-class.html)
- `RepaintBoundary` gives a subtree its own display list so repaints are contained; the engine may cache a complex static subtree's raster. Check with `debugRepaintRainbowEnabled`. The page gives no guidance on when it hurts. — [RepaintBoundary API](https://api.flutter.dev/flutter/widgets/RepaintBoundary-class.html)
- `animateWith(simulation)` clamps values to the controller's bounds; use `AnimationController.unbounded` for spring overshoot. Status stays `forward` for the whole simulation. — [animateWith API](https://api.flutter.dev/flutter/animation/AnimationController/animateWith.html)
- `SpringDescription.withDampingRatio(mass, stiffness, ratio = 1.0)` and `SpringDescription.withDurationAndBounce(duration = 500 ms, bounce = 0.0)` exist. — [SpringDescription API](https://api.flutter.dev/flutter/physics/SpringDescription-class.html)
- `Dismissible` is in the widgets library (no Material needed): `confirmDismiss`, `onUpdate`, `dismissThresholds`, `background`, `movementDuration` (200 ms default), `resizeDuration` (300 ms default; null calls `onDismissed` right after the slide). — [Dismissible API](https://api.flutter.dev/flutter/widgets/Dismissible-class.html)
- `HapticFeedback` (services library) is intentionally terse and not for precise control. Methods include `lightImpact`, `mediumImpact`, `heavyImpact`, `selectionClick`, `vibrate`, `successNotification`, `warningNotification`, `errorNotification`. — [HapticFeedback API](https://api.flutter.dev/flutter/services/HapticFeedback-class.html)
- On Android `lightImpact` maps to `HapticFeedbackConstants.VIRTUAL_KEY`. — [lightImpact API](https://api.flutter.dev/flutter/services/HapticFeedback/lightImpact.html)
- `deferFirstFrame()` / `allowFirstFrame()` hold the first frame (keeping the splash up) while async setup finishes. — [deferFirstFrame API](https://api.flutter.dev/flutter/rendering/RendererBinding/deferFirstFrame.html)
- `MediaQueryData.disableAnimations` reflects Android's "Remove animations" setting. iOS reduced motion is a separate `reduceMotion` flag that does not set it. — [disableAnimations API](https://api.flutter.dev/flutter/widgets/MediaQueryData/disableAnimations.html)
- When `disableAnimations` is true, a controller with `AnimationBehavior.normal` shortens its duration; `preserve` (default for repeating animations) keeps it. — [AnimationBehavior API](https://api.flutter.dev/flutter/animation/AnimationBehavior.html)

### Inferences

Code-level guidance per technique. Composite-friendly = only paint offset, scale or alpha changes per frame.

**1. Directional tab transition with staggered entrance**
- Keep `index` and `previous`; `dir = index > previous ? 1.0 : -1.0`. One 250-320 ms controller, `forward(from: 0)` on change.
```dart
final enter = c.drive(CurveTween(curve: Curves.easeOutCubic));
FadeTransition(
  opacity: enter,
  child: SlideTransition(
    position: enter.drive(Tween(begin: Offset(.08 * dir, 0), end: Offset.zero)),
    child: RepaintBoundary(child: page),
  ),
);
// stagger item i (cap i at about 5)
final a = c.drive(CurveTween(curve: Interval(.06 * i, .6 + .06 * i, curve: Curves.easeOutCubic)));
```
- `Animation.drive` with `CurveTween` avoids creating `CurvedAnimation` objects in `build`, which would need disposal (background knowledge).
- To keep tab state, use a `Stack` of `Offstage` + `TickerMode` children, showing only the outgoing and incoming pages during the transition. `IndexedStack` paints one child only, so it cannot show both (background knowledge).
- Fading a whole page composites it as a group; fading each small item is cheaper than nesting both. Do one level, not two.

**2. Sliding bottom-tab highlight and segmented control (same widget logic)**
```dart
late final c = AnimationController.unbounded(vsync: this, value: index.toDouble());
final spring = SpringDescription.withDampingRatio(mass: 1, stiffness: 500, ratio: .85);
void go(int i) => c.animateWith(SpringSimulation(spring, c.value, i.toDouble(), c.velocity));
// paint: equal-width slots, pill one slot wide
AnimatedBuilder(
  animation: c,
  child: const Pill(),
  builder: (_, pill) => FractionalTranslation(translation: Offset(c.value, 0), child: pill),
);
```
- Imports: `package:flutter/physics.dart`. Passing `c.velocity` keeps motion continuous when the user taps again mid-flight. Animate position, not width (width changes relayout).

**3. Draggable bottom sheet with velocity dismiss and fading backdrop**
```dart
// c.value: 0 = closed, 1 = open; h = sheet height
onVerticalDragUpdate: (d) => c.value -= d.primaryDelta! / h,
onVerticalDragEnd: (d) {
  final v = d.primaryVelocity! / h;        // positive = downwards
  final close = v > 1.5 || (v > -1.5 && c.value < .5);
  c.animateWith(SpringSimulation(spring, c.value, close ? 0 : 1, -v))
   .whenComplete(() { if (close) onClosed(); });
}
// layers
FadeTransition(opacity: c, child: GestureDetector(onTap: close, child: const ColoredBox(color: scrim)));
SlideTransition(position: c.drive(Tween(begin: const Offset(0, 1), end: Offset.zero)), child: sheet);
```
- Scrim is a plain translucent `ColoredBox`, no blur. Use a critically damped spring (ratio 1.0) here: a bounded controller clamps overshoot anyway, and a spring may need a tolerance tweak to settle at 0.
- Thresholds (1.5 heights/s, half height) are suggestions to tune on the phone.
- `DraggableScrollableSheet` is also in the widgets library and handles scroll-to-drag handoff, but it changes the sheet's layout extent while dragging, so it is not transform-only (background knowledge). Use it only if the sheet content scrolls.

**4. Press feedback**
```dart
Listener(
  onPointerDown: (_) => c.forward(),
  onPointerUp: (_) => c.reverse(),
  onPointerCancel: (_) => c.reverse(),
  child: GestureDetector(onTap: onTap,
    child: ScaleTransition(scale: c.drive(Tween(begin: 1.0, end: .97)), child: child)),
);
```
- About 80-100 ms down, 150 ms up. `Listener` reacts instantly, while `onTapDown` can be delayed inside a scrollable (background knowledge); the trade-off is that `Listener` also flashes when a scroll starts. For a very quick tap, let `forward()` finish before reversing so the press is visible.

**5. Swipe-to-delete with haptics**
```dart
Dismissible(
  key: ValueKey(row.id),
  direction: DismissDirection.endToStart,
  onUpdate: (d) { if (d.reached && !d.previousReached) HapticFeedback.mediumImpact(); },
  onDismissed: (_) => remove(row.id),   // remove from the list immediately; offer Undo
  background: const DeleteBackground(),
  child: row,
);
```
- `DismissUpdateDetails.reached/previousReached` are background knowledge (the fetched page did not document the fields). The collapse after the slide animates layout, not just a transform; it is short and normally acceptable.
- Give a non-swipe way to delete for accessibility.

**6. Showing data immediately**
- Load the first screen's data before `runApp` (or between `deferFirstFrame` and `allowFirstFrame`) only if it is fast; otherwise render the last cached values or a same-size placeholder.
- Hold data above the tab switcher so switching tabs never shows a loading state; give stream/future builders `initialData`; do not create futures or streams inside `build` (background knowledge).
- Do not start the entrance stagger on an empty page and then pop data in.

**7. Reduced motion: system setting OR in-app setting**
```dart
bool reduceMotion(BuildContext c, bool appSetting) =>
    appSetting || MediaQuery.disableAnimationsOf(c);
// or once at the root (WidgetsApp builder):
final mq = MediaQuery.of(context);
MediaQuery(data: mq.copyWith(disableAnimations: mq.disableAnimations || appSetting), child: child!);
```
- When true: set `c.value = target` (skip springs), drop slides, scales and stagger, keep at most a short cross-fade, keep haptics.
- A `MediaQuery` override affects only widgets that read `MediaQuery`. `AnimationController`'s built-in shortening reads the engine's accessibility flag, not `MediaQuery` (background knowledge), so the in-app setting must be applied explicitly in your own motion code (a shared helper for durations and springs).

### Gaps
- Exact Android mappings for the haptic methods other than `lightImpact`, and minimum API levels, were not fetched. Test each on the phone; effect strength varies by vendor.
- Whether `animateWith` spring simulations are affected by `disableAnimations` is not stated in the docs read.
- No source gives numeric costs for `ClipRRect`, `FadeTransition` or `RepaintBoundary` on mid-range hardware. Measure.
- `SpringSimulation`, `DraggableScrollableSheet` and `IndexedStack` API pages were not fetched.

## What do the official docs and issue tracker say about BackdropFilter and rendering performance on Android (2026)?

### Takeaway
The API docs call backdrop blur expensive, and several Impeller Android issues are still open in late 2026, some severe on older Adreno GPUs. For a mid-range target, do not blur during animation: use an opaque or translucent tint, or blur only if profiling on the real phone passes.

### Cited Findings
- The effect is expensive, especially with non-local filters like blur. Without an ancestor clip the filter covers the whole screen. Filters sharing a `BackdropKey` with identical settings (`BackdropFilter.grouped` under `BackdropGroup`) can be combined into one pass; overlapping filters should not share a key. To blur one widget rather than what is behind it, `ImageFiltered` is simpler and performs much better. — [BackdropFilter API](https://api.flutter.dev/flutter/widgets/BackdropFilter-class.html)
- Open (P2), opened 2025-09-05, older: "Android impeller backdrop filter is slower then skia", reproduced on a Samsung S10+ with Flutter 3.35/3.36; no numbers and no workaround. — [#174984](https://github.com/flutter/flutter/issues/174984)
- Open (P2), opened 2026-05-23, activity into 2026-11: severe Impeller regression on Adreno 506/610 (smaller gap on 619). User-reported release p50 frame on Adreno 610: blur 46.8 ms with Impeller vs 12.9 ms with Skia; plain list 12.0 vs 6.7 ms. A commenter attributes part of it to the OpenGL ES backend re-issuing GL state each draw, another to 4x MSAA on some drivers. Workaround used: disable Impeller, which the reporter says is being deprecated. No fix linked. — [#187009](https://github.com/flutter/flutter/issues/187009)
- Open (P2), opened 2026-11-16: grouped backdrop filters ignore inherited opacity, so a `FadeTransition` over them does not fade (seen on 3.47.9; reporter says relevant source unchanged in 3.50.0 and master). Workarounds: fold alpha into the filter (loses grouping), or move the fading surface out of the group. A maintainer notes a draft PR for automatic grouping would widen the effect. — [#196726](https://github.com/flutter/flutter/issues/196726)
- Related reports seen only as search results (not opened, status unknown): blur degradation [#126353](https://github.com/flutter/flutter/issues/126353) (older), composed-filter regression from 3.41.3 [#194832](https://github.com/flutter/flutter/issues/194832), colour filter over blur costing more [#196728](https://github.com/flutter/flutter/issues/196728).
- Impeller is the default on Android API 29+ (since 3.27) and falls back to the legacy OpenGL renderer on older versions or without Vulkan. It compiles shaders offline and builds pipeline state objects upfront. It can be disabled with `flutter run --no-enable-impeller` or manifest meta-data `io.flutter.embedding.android.EnableImpeller=false`. — [Impeller docs](https://docs.flutter.dev/perf/impeller)
- Frame budget: about 16 ms at 60 Hz (aim for 8 ms build and 8 ms raster); under 8 ms total for 120 Hz. — [best practices](https://docs.flutter.dev/perf/best-practices)
- Measure with `flutter run --profile` on a physical device; use the DevTools Performance view and the performance overlay (top graph raster, bottom UI; press `P` in the terminal). Red UI bar means Dart work is too slow; red raster bar means the scene is too expensive. — [UI performance](https://docs.flutter.dev/perf/ui-performance)

### Inferences
- Classic shader warm-up (`ShaderWarmUp`, SkSL bundles) was a Skia-era remedy and should be unnecessary on Impeller, since shaders are compiled at build time. First-use jank can still come from Dart work, image decoding or layout.
- To record numbers without DevTools (background knowledge for the API): 
```dart
SchedulerBinding.instance.addTimingsCallback((ts) {
  for (final t in ts) { debugPrint('${t.buildDuration.inMicroseconds} ${t.rasterDuration.inMicroseconds}'); }
});
```
  Collect p50/p90/p99 per interaction (tab switch, sheet drag, swipe) and compare against 16.7 ms or 8.3 ms. `adb shell dumpsys gfxinfo` is not a reliable measure for Flutter's own surface.
- If blur stays: clip it tightly, keep the area and count small, never animate sigma, swap to a flat tint while moving, and provide a solid fallback for slow devices.
- Check whether the test phone is using Vulkan or GLES before interpreting blur numbers.

### Gaps
- The official Impeller and best-practices pages give no BackdropFilter-specific Android guidance or numbers.
- No official statement on shader warm-up under Impeller was found in the pages read.
- Issue measurements are user-reported and not confirmed by the Flutter team.

## Does Flutter support Android predictive back and high refresh rates out of the box, and what must be configured?

### Takeaway
Predictive back animations are built in for Material's page transitions (default since 3.38), but a widgets-only app using `PageRouteBuilder` must wire the gesture to its routes itself. High refresh rate is left to Android and the vendor: it often works, but some phones cap Flutter apps at 60 Hz, so verify on the device.

### Cited Findings
- `PredictiveBackPageTransitionsBuilder` became `MaterialApp`'s default Android transition in 3.37.0-0.0.pre, stable 3.38.0; without a gesture it uses `FadeForwardsPageTransitionsBuilder`, and duration went from 300 to 450 ms. — [breaking change note](https://docs.flutter.dev/release/breaking-changes/default-android-page-transition)
- Setup: add `android:enableOnBackInvokedCallback="true"` to `<application>` (needed on Android 13+); use `PopScope` with `onPopInvokedWithResult` for custom back handling; `WillPopScope` is deprecated. — [predictive back guide](https://docs.flutter.dev/platform-integration/android/predictive-back)
- For apps targeting API 36 on Android 16+, predictive back system animations are enabled by default, `onBackPressed` is not called, and `KEYCODE_BACK` is not dispatched; the manifest attribute set to `false` opts out temporarily. — [Android 16 behavior changes](https://developer.android.com/about/versions/16/behavior-changes-16)
- `PredictiveBackRoute` is a widgets-library interface implemented by `TransitionRoute`, with `handleStartBackGesture`, `handleUpdateBackGestureProgress`, `handleCommitBackGesture`, `handleCancelBackGesture`, `isCurrent`, `popGestureEnabled`. — [PredictiveBackRoute](https://api.flutter.dev/flutter/widgets/PredictiveBackRoute-class.html)
- `handleStartBackGesture({progress})` asserts the route is current, sets the transition controller to `progress`, and notifies the navigator of a user gesture. — [TransitionRoute API](https://api.flutter.dev/flutter/widgets/TransitionRoute/handleStartBackGesture.html)
- `WidgetsBindingObserver.handleStartBackGesture(PredictiveBackEvent)` returns bool; the first observer returning true receives the rest of the gesture; if none does, a normal pop happens on commit. Android only. — [WidgetsBindingObserver API](https://api.flutter.dev/flutter/widgets/WidgetsBindingObserver/handleStartBackGesture.html)
- The Material implementation is such an observer: it ignores button events and non-eligible routes, forwards `1 - backEvent.progress` to the route, then commit or cancel. Its full-screen variant scales to about 0.95 and shifts by about width/20 - 8. — [framework source](https://raw.githubusercontent.com/flutter/flutter/stable/packages/flutter/lib/src/material/predictive_back_page_transitions_builder.dart)
- Android frame-rate API (`Surface.setFrameRate`, API 30+) is a request with no guarantee (battery saver or other surfaces can override). `preferredRefreshRate` and `preferredDisplayModeId` are window-level alternatives; call once, not repeatedly. — [Android frame rate guide](https://developer.android.com/media/optimize/performance/frame-rate)
- Flutter issue on 60 fps lock: the only team comment found (2025-02) is that Flutter cannot render at 120 fps if the platform does not deliver those frames. In 2026 users report that some OEMs (notably Xiaomi) treat apps as games and cap them; adding `android:appCategory` (e.g. `productivity`) helped some but did not clear an existing game-list entry. `flutter_displaymode` and `refresh_rate` were reported not to work there. — [#160952](https://github.com/flutter/flutter/issues/160952)
- A 2026-09 report of the same cap was closed as a duplicate; its `appCategory` explanation is the reporter's, unconfirmed by maintainers. — [#192600](https://github.com/flutter/flutter/issues/192600)
- The opposite behaviour is also reported: Flutter's SurfaceView declares no frame rate, so an adaptive display stays at peak (seen only as a search result, single report, 3.47.9). — [divine-mobile #11765](https://github.com/divinevideo/divine-mobile/issues/11765)

### Inferences

**Custom route with predictive back, widgets only** (imports `widgets.dart` and `services.dart` for `PredictiveBackEvent`):
```dart
class AppRoute<T> extends PageRouteBuilder<T> {
  AppRoute(Widget page) : super(
    pageBuilder: (_, __, ___) => page,
    transitionDuration: const Duration(milliseconds: 300));

  @override
  Widget buildTransitions(context, animation, secondary, child) {
    // linear while the finger drives it, curved otherwise
    final a = popGestureInProgress ? animation
        : animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return _BackGesture(route: this, child: FadeTransition(opacity: a,
      child: SlideTransition(
        position: a.drive(Tween(begin: const Offset(.08, 0), end: Offset.zero)),
        child: child)));
  }
}

// State of _BackGesture, mixes in WidgetsBindingObserver;
// addObserver in initState, removeObserver in dispose; build returns widget.child
@override
bool handleStartBackGesture(PredictiveBackEvent e) {
  final r = widget.route;
  if (e.isButtonEvent || !r.isCurrent || !r.popGestureEnabled) return false;
  r.handleStartBackGesture(progress: 1 - e.progress);
  return true;
}
@override
void handleUpdateBackGestureProgress(PredictiveBackEvent e) =>
    widget.route.handleUpdateBackGestureProgress(progress: 1 - e.progress);
@override
void handleCommitBackGesture() => widget.route.handleCommitBackGesture();
@override
void handleCancelBackGesture() => widget.route.handleCancelBackGesture();
```
- `popGestureInProgress` and `isButtonEvent` are background knowledge; verify signatures against the installed SDK. Test on an Android 14+ phone, including cancel.
- The bottom sheet should be a route (or use `PopScope`) so system back closes it; a route-based sheet can use the same observer to follow the gesture.
- Under reduced motion, return `child` with at most a fade.
- A `PageRouteBuilder` without the observer should still pop on back; it just does not follow the finger (follows from the observer API description).

**Refresh rate**
- First check, in profile mode, the actual frame interval on the owner's phone (`FlutterView.display.refreshRate` plus `FrameTiming` vsync spacing; background knowledge). Only if it is capped: add `android:appCategory="productivity"`, then consider setting `preferredDisplayModeId`/`preferredRefreshRate` in `MainActivity` (a few lines of Kotlin, no package). Higher refresh halves the frame budget and uses more battery.

### Gaps
- No official Flutter documentation page on Android high refresh rate was found.
- The update/commit/cancel implementations on `TransitionRoute` were not read; the commit animation's duration and curve for a custom route should be checked on device.
- The docs page for the widgets-only predictive back case does not exist as far as found; the code above is derived from the framework's Material implementation.
- Flutter is moving Material transitions into separate packages ([page transition reorganization](https://docs.flutter.dev/release/breaking-changes/decouple-page-transition-builders), seen only as a search result), so source paths may differ in newer releases.
