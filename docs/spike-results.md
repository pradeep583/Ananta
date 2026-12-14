# Phase 1, Step 1: web stack spike

Measured 2026-12-14 on this Windows PC. Every number below was measured here. Code is in `spikes/` and is throwaway.

## What was built

The same tiny screen (title, set count, "Add set" button) four ways:

| Build | What it is |
|---|---|
| Vite CSR | Vite 8 + React 19, rendered in the browser |
| Vite pre-rendered | Same, with the screen written into the HTML at build time (`vite-react/prerender.mjs`, no extra library) |
| Expo blank | Expo SDK 58, React Native Web, no router, single-page export |
| Expo Router static | Expo SDK 58 with Expo Router and static HTML export |

No web fonts, storage, service worker or art in any of them.

## Initial JavaScript

| Build | Raw KB | Gzip KB | Brotli KB |
|---|---|---|---|
| Vite CSR | 214.7 | **66.4** | 57.1 |
| Vite pre-rendered | 214.7 | **66.4** | 57.1 |
| Expo blank | 370.6 | **110.6** | 92.9 |
| Expo Router static | 1126 | **300.3** | 236.3 |

Expo's experimental tree shaking brought the router build only to 294.8 KB gzip.

## Lighthouse 13.8, mobile

Median of 5 runs. Served from localhost with gzip.

**Slow 4G + 4x CPU, simulated (the Lighthouse default)**

| Build | Score | LCP ms | TBT ms | Time to interactive ms | CLS |
|---|---|---|---|---|---|
| Vite CSR | 100 | 765 | 0 | 765 | 0 |
| Vite pre-rendered | 100 | 766 | 0 | 779 | 0 |
| Expo blank | 97 | 604 | 190 | 1783 | 0.01 |
| Expo Router static | 84 | 625 | **627** | 3352 | 0 |

**Slow 4G + 4x CPU, applied throttling (`devtools` method)**

| Build | Score | LCP ms | TBT ms | Time to interactive ms |
|---|---|---|---|---|
| Vite CSR | 98 | 1974 | 20 | 2602 |
| Vite pre-rendered | 100 | 1377 | 6 | 2458 |
| Expo blank | 96 | 2316 | 0 | 2316 |
| Expo Router static | 84 | 810 | **665** | 3791 |

**Slower phone: 9x CPU, simulated, median of 3**

| Build | Score | LCP ms | TBT ms | Time to interactive ms |
|---|---|---|---|---|
| Vite CSR | 90 | 764 | 408 | 1292 |
| Vite pre-rendered | 99 | 767 | 107 | 960 |
| Expo blank | 83 | 611 | 712 | 2312 |
| Expo Router static | 75 | 668 | 1328 | 3892 |

## Against the budget

| Limit | Vite pre-rendered | Expo blank | Expo Router static |
|---|---|---|---|
| Initial JS 250 KB target, 300 fail | pass | pass | **fail** (300.3) |
| LCP 2.2 s target, 2.5 fail | pass | passes fail line, 2.3 s misses target (applied) | pass |
| TBT 150 ms target, 200 fail (4x) | pass | passes fail line, misses target (simulated) | **fail** |

## Recommendation: Vite + React, pre-rendered, for web

- 66 KB against 111 and 300, leaving room for fonts (about 65 KB), art and features.
- Least blocking on a slow phone.
- Form figures and muscle map can be plain SVG with CSS animation, so Step 2 needs **no new library**.

**What you give up:** no shared UI code with a native Android app. If Android native comes first, choose Expo instead, without assuming Expo Router: its cost here is already over budget on an empty screen. A Vite web app could later be wrapped for the Play Store, which would need its own check (**unverified**).

## Limits of these numbers

- The PC is fast (Lighthouse benchmark index about 1,200 to 1,650), so 4x CPU is closer to a mid-range phone than a cheap one. That is why the 9x run is included.
- Localhost has no real network distance. Simulated LCP for tiny pages looks optimistic next to the applied run.
- Lighthouse does not measure INP.
- Nothing ran on a real phone.
- A real app adds a router, storage, fonts and offline support; each build will grow.

## Reproduce

From `spikes/`: build each app, serve with `node serve.mjs <dist-folder> <port>` on 4601 to 4604, then `node sizes.mjs` and `node lh.mjs`. Raw reports are in `spikes/results/`.
