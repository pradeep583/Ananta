# UX upgrade proposal: from flat wireframe to a clean, rich, calm app

Date 2026-12-16. **Proposal only: no app code changed.** Mockups (demo data): `docs/mockups/up-*.png`, made by `docs/mockups/make_upgrade.py`.
Research: `docs/research/E-visual-depth.md`, `F-flutter-feel.md`. Critic: `docs/research/critic-upgrade.md`.
Tags: **[ran]** I ran it, **[read f]** I read the file, **[src]** a page a researcher opened and read, **[unverified]** a search summary or my judgement.

## 1. Where we are

On disk is v18 (R5 done). **[ran]** `flutter analyze`: No issues found; `flutter test`: 522 tests passed. The phone numbers you pasted are the early spike
(Samsung SM-M366B, 60 Hz): 59.8 to 60 fps, 0.0% frames over budget, cold start 243 to 514 ms. They are **not** a v18 measurement, but they say the phone and the
engine are not the problem. **Your guess is right: the problem is the look, not the speed.**

## 2. Why it looks like a flat mess (evidence)

| # | Cause | Evidence |
|---|---|---|
| 1 | In Chalk, a "panel" has no fill and no edge, only a 1 px line under it. Nothing groups, nothing lifts. | **[read lib/design/panel.dart:34-40]**; screenshots r3 and r5 |
| 2 | Every secondary control is the same thin outlined box (chips, ranges, Swap, Skip, Finish, difficulty). No control looks more important than another. | r3-chalk-light-2-session.png |
| 3 | No hero. Each screen is a list of equal rows, so the eye has nowhere to start. Growth is seven rows that say "no data yet". | r5-chalk-light-growth.png |
| 4 | Type is not used as design: numbers are the same size as labels. | r3 Summary: "+110 XP" is the only big number, rest is 13 px grey |
| 5 | Placeholder art: muscle icons read as shirts and doors, the body map is a stiff mannequin, Settings uses a funnel icon. | r4 and r5 screenshots, R2 and R4 reports |
| 6 | Dead space and thin screens: Summary and Calendar leave over half the screen empty. | r3 Summary, r5 Calendar |
| 7 | Motion is small: 150 to 260 ms fades and fills. Nothing moves with weight. | **[read]** R5 motion list |
| 8 | A data bug makes it look broken: Today's strength bars show Lv 3 with an empty bar. **[read app_data.dart:103-110]**: when the saved high-water level is above the level computed from sets, the bar is forced to 0. Likely a demo-data artefact, but it also happens in real use after deleting sets. | screenshot r3 Today |

D2 ("flat chalk look") was meant to forbid glass, blur and glow. It was applied as "no surfaces at all", which went further than the decision. **Tone-based surfaces are flat.**

## 3. What the research says

All claims are from the researchers' files; official M3 and Apple HIG pages returned only titles, so those claims are **[unverified]**.

- Separate content by **tone steps, not outlines or shadows** (Flutter's colour roles: lowest to highest surface). One hero surface per screen at the highest tone, with one large number. **[src E 1.1 to 2.1, partly unverified]**
- One accent on a neutral or dark ground (Strava and Nike Run Club pattern). Keep it for the action and the key number. **[E 6.1, 6.2]**
- Flat charts can carry warmth with no illustration. **[E 5.1]**
- Rest days should look like progress; copy never resets a streak. **[E 7.1]**
- Different corner radii per container type make cards read as different things without borders. **[E 8.1, unverified: test it]**
- Motion: critically damped springs (`SpringSimulation` with damping near critical) give a physical feel with no overshoot; `Hero` for shared elements; `HapticFeedback.selectionClick` and `lightImpact`; profile on your phone. **[src F rows 5 to 7, 15, 27 to 28]**
- Cheap depth without blur: tone, size and spacing. `BackdropFilter` costs GPU; keep it out (D2 anyway). **[F rows 16 to 18]**
- Flutter has no documented Dart API for 90/120 Hz; your phone is 60 Hz so this does not matter now. **[F, not found]**

Not found: how Apple Fitness, WHOOP, Hevy, Fitbod or Finch structure their home screens in a source we could open. I did not copy any app; this proposal is built from the principles above.

## 4. Proposal: "Chalk+" (tonal, with a hero per screen)

Look at `docs/mockups/up-today-orange-light.png`, `up-session-orange-dark.png`, `up-muscles-orange-light.png`, `up-summary-orange-dark.png`, `up-growth-orange-light.png`, `up-today-teal-dark.png`.

**Rules**
1. **Three tones:** ground, card, raised (light: `#EDE9DF`, `#FBF9F4`, `#E4DFD2`; dark: `#100F0D`, `#1E1C19`, `#2A2723`). Cards have no border and no shadow. Radius 24 for cards, 28 for hero and pill buttons.
2. **One hero per screen:** Today = the accent-filled workout card with one pill button. Session = the exercise card. Muscles = the big body card. Summary = the XP card. Growth = the chart card with one big number.
3. **Big numbers:** weight, XP, kg gain in Barlow Condensed at 40 to 56 px. Labels stay 13 to 14 px.
4. **Controls have rank:** primary = filled pill; choices = tonal pills (selected = ink or accent fill); no outlined boxes.
5. **Accent stays one colour,** from your Settings choice (Teal shown in `up-today-teal-dark.png`). Danger only for delete.
6. **Pinned actions in the thumb zone:** Summary buttons and the Session rest bar sit at the bottom.
7. **Fewer words:** Today drops from five text blocks to a hero, two small cards and one muscle card.

**Per screen**
- **Today:** greeting and rank chip (Gold, Lv 7); accent hero "Legs / 5 exercises / Start workout"; two cards side by side: last session (a bar split by Good, Hard, Easy, with counts) and strength (+7.5 kg); one muscle card with a small body and three bars. Fuel and the fact (R6) slot in below as tonal cards.
- **Session:** exercise hero with its figure and "Aim: 40 kg x 10"; a card of set rows with a big accent tick; the four difficulty tiles after a tick (selected = accent fill, each with a bar icon and a word); a docked rest bar with a ring and -15 / +15 / Skip.
- **Muscles:** large body card (the single biggest visual in the app), a four-step legend, then rows each with a small body icon showing that group highlighted.
- **Summary:** drawn tick, "Good session.", XP count-up card, two stat cards, buttons pinned at the bottom.
- **Growth:** range pills, one hero chart with the big change and axes, then muscle rows with delta pills.
- **You and Settings:** same cards; swatches for accent already exist.

**Icons.** Replace the seven muscle icons with the small-body-with-highlight style shown in the Muscles and Growth mockups (a solid region is the clearest signal at 20 dp). This needs a change to docs/icon-spec.md ("no fills") for these seven only. Also replace the funnel on Settings and the zig-zag rank icon.
**Body map.** Redraw with smoother shapes and calves/back view; the mockup is still rough (see critic).

**Motion (needs D3 amended).** Keep page 380/240 ms. Add **critically damped springs** (no bounce) for sheets, the segmented thumb, press release, the Start hero press and set-tick confirm; a `Hero` from the exercise card to its page; staggered card arrival (already built); one haptic per confirm. Level-up stays one step. Reduced motion removes all of it.

**Performance.** All of this uses tone, radius, transform and opacity only: no blur, no shadow, no gradient. Cost should be no higher than today **[unverified until measured on your phone]**.

## 4b. A fresh critic's verdict on my mockups (docs/research/critic-upgrade.md)

2 blockers, 18 majors, 19 minors across 8 images. **Its verdict: the new look only partly fixes the flat-wireframe complaint. It gains hierarchy, but it still reads as a generic rounded-card template.** I agree. Points I accept:
- **Body figure is broken** (blocker): floating head, detached forearms, thin legs, overlapping chest and shoulder shapes. The body is the one drawing that can make the app look special, so it needs real drawing time, not a quick fix.
- **Session mockup has no set-entry or Save control** (blocker): the real design needs the weight and reps steppers and one clear action; the mockup only shows the after-tick state.
- Three same-looking cards under the hero is still a template pattern: use plain rows for the small facts.
- Icon chips on the orange hero are low contrast and meaningless: drop them.
- Dark-mode muscle fills are too dim (about 2:1): lighten the ramp.
- Summary shows two rewards (XP and +2.5 kg) against the one-reward rule, and 40% of it is empty.
- Small facts under 48 dp (Front/Back toggle, rank chip) must grow.
I disagree on one point: the critic says Teal "reads as generic". Colour choice is your D13 decision; I leave it.
**Consequence:** the upgrade is a real improvement in hierarchy, but "visually cool" will not come from cards alone. It needs (1) a properly drawn body and exercise figures in one style, (2) better icons, (3) the springs and Hero motion. Those are the expensive parts.

## 5. Decisions I need

1. **D2:** clarify it as "no glass, blur, glow or gradient; tonal cards are allowed". (Today's text says "flat chalk look is mandatory", which I read too strictly.) Yes or no?
2. **D3:** allow critically damped springs (no overshoot) for interaction motion? Yes or no?
3. **Chalk and Mitti:** Chalk+ is close to Mitti. Option A: make Chalk+ the one default and keep Mitti as the rounder alternative (two styles stay). Option B: drop the Style switch and keep one look (less to test). I recommend A for now.
4. **Muscle icons:** allow the filled-region icon style for the seven muscle icons?
5. **Body drawing:** approve a dedicated task to draw one clean body (front and back) and restyle the exercise figures to match? This is where "cool" comes from; I estimate it as the largest part of U3.

## 6. Build plan if you say yes (about the size of R4)

U1 tokens, panel, hero and pill components, tonal surfaces (System). U2 Today, Session, Summary (UI 1). U3 Muscles with the new body map and icons, Growth hero, You (UI 2). U4 springs and Hero, then verifier, screenshots on emulator, APK v19. Fix the empty-bar bug in U2. Then R6 (Fuel and facts) and R7 (game) use the new look.

## 7. Unverified

Everything in section 4 is a mockup drawn in HTML, not Flutter: real rendering, spacing at 200% text, TalkBack and speed on your phone are untested. Official M3 and Apple pages were not readable. The body drawing is crude. No person has seen it yet.
