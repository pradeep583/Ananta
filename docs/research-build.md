# Akhada build research

Phase 0B. **All sources checked 2026-12-14.** No app code exists, so nothing here has been tested in Akhada.

Tags: **[M]** I measured it, **[O]** official docs, **[T]** third party, **[J]** my judgement, **unverified** = not confirmed.

## Summary

- **Animation:** build form guides as **SVG** (`react-native-svg`) driven by Reanimated or CSS. Keep Rive as the fallback if hand-built SVG looks poor. Prototype before committing.
- **Watch out:** the usual Lottie-on-web path (dotLottie) is about **514 KB gzip** [M], not "tiny". React Native Skia's web engine is about **2.9 MB gzip** [M].
- **Expo web** can meet the targets only with static rendering, code splitting and a measured baseline. The baseline is unknown.
- **Palette:** burn orange fails as small text on chalk (3.26:1) [M]. Fix is in [design-taste.md](design-taste.md).
- **Font:** Barlow and Barlow Condensed have working tabular numbers [M], but showed **no ₹ glyph** and no Devanagari [M].

## 1. Animation options

### Sizes I measured
Latest npm files from jsDelivr, gzip level of the browser's `CompressionStream` [M]. Brotli on a real host will be somewhat smaller. Sizes are the library only, not your art.

| Package (version) | Files | Raw KB | Gzip KB |
|---|---|---|---|
| lottie-web 5.13.0 light (SVG) | 1 JS | 164 | **46** |
| lottie-web 5.13.0 full | 1 JS | 299 | 75 |
| @lottiefiles/dotlottie-web 0.83.2 | JS + WASM | 1354 | **514** |
| @rive-app/canvas-lite 2.59.0 | JS + WASM | 1473 | **507** |
| @rive-app/canvas 2.59.0 | WASM only | 2353 | 991 |
| canvaskit-wasm 0.42.0 (Skia on web) | JS + WASM | 7264 | **2931** |
| react-native-svg, Reanimated | | unverified | unverified |

The CanvasKit version React Native Skia pins may differ. Skia's web docs returned 404, so its setup is unverified.

Package files: `https://cdn.jsdelivr.net/npm/<package>/`.

### Comparison

| | Rive | Lottie | SVG + CSS/Reanimated | Skia |
|---|---|---|---|---|
| State control | Best: state machines, data binding [O1] | Play, segments, progress, color filters [O3] | Anything, but you code it | Anything, you code it |
| Android | Yes; SDK 24+, Nitro runtime [O1] | Yes [O3] | Yes, in Expo Go [O4] | Yes, unverified here |
| Web | Separate web packages [O1] | Separate dotLottie package [O3] | Yes [O4] | Needs CanvasKit WASM |
| Code paths | Two (native and web) | Two | Mostly one | One |
| Licence | Runtimes MIT [O2] | lottie-react-native Apache-2.0 [O3] | Open source (exact licences unverified) | unverified |
| Authoring cost | Editor free; export without splash screen needs $9/seat/month (max 3 seats) [O5] | After Effects or LottieFiles; export rules unverified [O6] | Hand-drawn SVG; no tool fee | Code |
| Runtime cost | WASM to download and compile; one benchmark saw frame drops with 30+ instances on a desktop GPU [T1] | JS or WASM renderer | Lowest download; DOM paint cost on web | Heavy first load |

Reanimated on web runs entirely in JavaScript, so it may be less efficient [O7]. Its docs advise at most about 100 animated components on low-end Android, and animating transform and opacity rather than layout [O8].

### Recommendation: SVG first [J]
- A form guide is a side view moving between 2 to 4 poses. That needs joint rotation and an opacity change, not a state machine.
- No WASM, one mostly shared component for Android and web, works offline as a few small files, no tool fee.
- **Muscle highlight:** a separate muscle path in the accent color, pulsing **opacity** only. No blur, no glow filter.
- Reduced motion: render the start and end poses as stills.

**Risks**
- Good anatomy in hand-built SVG is slow work. This is the biggest one.
- Rotating groups *inside* one SVG may repaint instead of compositing. **Unverified.** Alternative: each limb as its own layer, or CSS animation on web.
- **Spike before Phase 1 features:** squat and bench press, one day each, on a cheap Android phone at 360px. Pass: 55+ fps, under 30 KB per exercise, the movement is readable. Fail: try Rive canvas-lite, lazy-loaded.

## 2. Performance on low-end Android

### Targets
- LCP 2.5 s or less, INP 200 ms or less, CLS 0.1 or less, at the 75th percentile of loads, split by mobile and desktop [W1].
- INP cannot be measured by Lighthouse; Total Blocking Time is the lab stand-in [W1].

### Device reality
- One well-known 2026 estimate uses a Samsung Galaxy A24 4G class phone on 9 Mbps with 100 ms round trip, and budgets about 0.3 MB of JavaScript for a 3 s load of a JS-light page [T2]. It says emerging-market products should design for the 90th or 95th percentile [T2].
- It gives India 75th percentile as 6.2 Mbps down, 85 ms (model-summarised, unverified) [T2].
- Your test condition (Slow 4G, 4x CPU) is harsher: Lighthouse's mobile preset is 150 ms round trip, about 1.6 Mbps, 4x CPU [W2].

### Animation rules
- Animate `transform` and `opacity`. Properties that trigger layout or paint are costly [W3].
- Use `will-change` sparingly and remove it afterwards [W3].
- One moving form guide on screen at a time; pause it off-screen [J].

### Keeping interactions quick
Break up long tasks, paint the visual response first and defer the rest, keep the DOM small [W4].

### Bundle splitting
- Expo Router async routes are stable and on by default for web from SDK 58 [E1]. Custom loading fallbacks do not work with them [E1].
- Metro tree shaking: import support is on by default from SDK 54; CommonJS is not tree-shaken; barrel imports need care [E2].
- Static rendering (`web.output: "static"`) pre-builds HTML; request-time rendering is not available in that mode [E3].

### Fonts
- WOFF2; `font-display` controls invisible-text time; `size-adjust` can reduce layout shift [W5].
- Measured: each Barlow or Barlow Condensed weight is about **22 KB** (latin WOFF2); latin-ext adds about 14 KB [M].
- Expo's static output preloads `expo-font` fonts but uses `font-display: auto` [E3]. Check whether that hurts LCP.
- **Plan:** self-host three files (Barlow 400 and 600, Condensed 600), about 65 KB; `font-display: swap` with a size-matched fallback [J].

### Offline and PWA
- Expo ships no service worker by default; its guide uses Workbox and warns that service workers can behave unexpectedly and that aggressive caching makes updates hard. It recommends a native app for the best offline experience [E4].
- Precache only what is needed to draw the UI; cache the rest in stages; `addAll` fails entirely if one file fails [W6].
- A new worker waits before taking over. Detect it and tell the user; `skipWaiting` can mix old pages with new code [W7].
- **Plan** [J]: precache shell and fonts; cache exercise art on first view and for saved routines; show "Update ready" only when no workout is running.

## 3. Expo web + PWA pitfalls

| Area | What goes wrong | Source |
|---|---|---|
| Database | `expo-sqlite` on web needs WASM and COOP/COEP headers on the host; no exclusive transactions; no FTS in the default build | [E5] |
| Database | Those headers can block third-party images or embeds (**unverified** here) | [J] |
| Notifications | `expo-notifications` lists Android and iOS only. Web reminders would need separate web push | [E6] |
| Haptics | On web uses the Vibration API; needs browser support and hardware; may be ignored in background tabs | [E7] |
| Haptics | Vibration API is not supported in some major browsers (which ones: unverified) | [W8] |
| Screen lock | Keep-awake on web is "limited"; the screen may sleep mid-set | [E8] |
| Audio | Microphone needs HTTPS; downloaded audio is an in-memory blob the browser may drop | [E9] |
| Alerts | A developer report says React Native's `Alert` does nothing on web | [T3] |
| Animation | Reanimated runs on the JS thread on web | [O7] |
| Timers | Background tabs throttle timers. Compute rest time from timestamps (**unverified** here) | [J] |

**react-native-web status:** latest release 0.21.4; the repo is not marked archived; release date not shown [N1][N2].

**What Expo/React Native does less well on web** [J]: semantic HTML and SEO-style content, fine CSS control (grid, container queries, `:focus-visible`), native-feeling scrolling and gestures, small bundles. For screens like these, verify keyboard and screen-reader behaviour by hand.

## 4. Things you didn't ask about

1. **Make Android native the main app and the PWA the second.** The same Expo code builds both, and native gets real haptics, keep-awake and notifications. Expo's own PWA guide points the same way for offline [E4]. This is your call.
2. **Spike storage first.** SQLite-on-web headers affect hosting. A thin storage interface lets web use IndexedDB if needed.
3. **Measure an empty Expo app before writing features.** If the baseline alone breaks the budget, change the plan then, not later.
4. **Draw ₹ with a fallback font** and plan a Devanagari companion (for example Noto Sans Devanagari) if Hindi is wanted.
5. **Never reload during a workout** to apply an update.
6. **Test on one real cheap phone.** 4x CPU throttle on a fast laptop is only a proxy.

## 5. Proposed performance budget

Proposals, not proven limits. "Compressed" means as sent over the network.

| Metric | Target | Fails above | Measured by |
|---|---|---|---|
| Initial JS (compressed) | 250 KB | 300 KB | CI size check on the export; bundle analyser |
| Critical fonts | 65 KB | 80 KB | Network panel |
| Total first load | 450 KB | 600 KB | Lighthouse |
| Each lazy route | 60 KB | 100 KB | CI |
| Art per exercise | 15 KB | 30 KB | CI |
| LCP, Slow 4G + 4x CPU | 2.2 s | 2.5 s | Lighthouse mobile, median of 5 runs |
| Total Blocking Time | 150 ms | 200 ms | Lighthouse |
| INP (field) | 150 ms | 200 ms | `web-vitals` library, 75th percentile |
| CLS | 0.05 | 0.1 | Lighthouse and field |
| Tap to visible response, 4x CPU | 100 ms | 200 ms | DevTools Performance |
| Animation frame rate | 60 fps | under 55 fps, or over 5% dropped | DevTools at 4x; real phone |
| Repeat visit, offline | usable in 1 s | 2 s | Manual, airplane mode |

**Honest note:** at 1.6 Mbps, 300 KB takes about 1.5 s to transfer alone. LCP under 2.5 s therefore depends on static HTML that paints before the JS runs. Expo web's baseline size is **unverified**, so this budget may need revising after the first measurement.

**When:** size checks on every build; Lighthouse and 360px/412px browser checks before any screen is called done; real-phone check at each milestone.

## Sources

All checked **2026-12-14**.

| ID | URL |
|---|---|
| O1 | https://rive.app/docs/runtimes/react-native/react-native |
| O2 | https://rive.app/docs/runtimes/getting-started |
| O3 | https://github.com/lottie-react-native/lottie-react-native |
| O4 | https://docs.expo.dev/versions/latest/sdk/svg/ |
| O5 | https://rive.app/pricing |
| O6 | https://lottiefiles.com/pricing |
| O7 | https://docs.swmansion.com/react-native-reanimated/docs/guides/web-support/ |
| O8 | https://docs.swmansion.com/react-native-reanimated/docs/guides/performance/ |
| W1 | https://web.dev/articles/vitals |
| W2 | https://github.com/GoogleChrome/lighthouse/blob/main/docs/throttling.md |
| W3 | https://web.dev/articles/animations-guide |
| W4 | https://web.dev/articles/optimize-inp |
| W5 | https://web.dev/articles/font-best-practices |
| W6 | https://web.dev/learn/pwa/caching |
| W7 | https://web.dev/learn/pwa/update |
| W8 | https://developer.mozilla.org/en-US/docs/Web/API/Vibration_API |
| E1 | https://docs.expo.dev/router/web/async-routes/ |
| E2 | https://docs.expo.dev/guides/tree-shaking/ |
| E3 | https://docs.expo.dev/router/web/static-rendering/ |
| E4 | https://docs.expo.dev/guides/progressive-web-apps/ |
| E5 | https://docs.expo.dev/versions/latest/sdk/sqlite/ |
| E6 | https://docs.expo.dev/versions/latest/sdk/notifications/ |
| E7 | https://docs.expo.dev/versions/latest/sdk/haptics/ |
| E8 | https://docs.expo.dev/versions/latest/sdk/keep-awake/ |
| E9 | https://docs.expo.dev/versions/latest/sdk/audio/ |
| N1 | https://registry.npmjs.org/react-native-web/latest |
| N2 | https://github.com/necolas/react-native-web |
| T1 | https://github.com/posaune0423/rive-animation-sample/pull/3 (seen via search summary) |
| T2 | https://infrequently.org/2025/11/performance-inequality-gap-2026/ |
| T3 | https://dev.to/rajbhadane/our-expo-apps-web-build-loaded-fine-then-we-tapped-things-7-silent-failures-in-react-native-web-5cil (seen via search summary) |
