# Akhada design system v2 (R1 draft, two directions)

Date 2026-12-15. No app code. Replaces the earlier file (kept in `docs/archive/design-system-v2.md`).
Decisions D1 to D12 are fixed in [decisions.md](decisions.md). Screens: [screens-v2.md](screens-v2.md).
Icons: [icon-spec.md](icon-spec.md). Tags: **[ran]** a command I ran, **[read f]** a file I read,
**[proposal]** a design choice for the owner to approve.

## 1. The two directions

Both are flat, calm and original. Neither uses a gradient, glass, blur, glow, purple, emoji or a grid of
identical cards (D2). The owner picks one at STOP 1; the other is dropped.

| | **A. Chalk** | **B. Mitti** (soil) |
|---|---|---|
| Idea | A training ground marked out in chalk on paper | A packed-earth akhada at dusk |
| Default theme | Light first | Dark first |
| Accent (one) | Burnt orange `#E8541E` | Saffron `#E9A21B` light, `#F2B134` dark |
| Structure | Ruled lists and hairline dividers; no boxes except the workout block | Tonal flat panels (a slightly lighter fill, no border, no shadow) |
| Shape | Rows 0, buttons 10, sheets 16 | Panels 20, buttons pill (full), sheets 24 |
| Type | Barlow Condensed for titles and numbers, Barlow for text | Barlow only: 600 for titles and numbers, 400 for text |
| Icons | 2 px stroke, round caps, straight segments and 45 degree corners | 2 px stroke, round caps and joins, curved forms |
| Active mark | Orange 3 px line over the tab | Saffron dot under the tab icon |
| Motion | Slide plus fade | Slide plus fade, panels rise 12 px as they arrive |
| Body map | Outline body, regions filled with orange tint steps | Solid soft body, regions filled with saffron steps |

[proposal] Both keep the existing fonts (Barlow and Barlow Condensed, bundled, OFL) so no new asset or
library is needed. [read flutter/pubspec.yaml:19-30]

## 2. Rules shared by both

- **One idea per screen.** One filled primary button at most (56 dp high, bottom third).
- **Words:** labels 8 words or fewer; tips one line; no label wraps at 200% text without staying readable.
- **Visual before text:** every list row leads with an icon or a fill, then a word.
- **Game visible but quiet:** a rank chip (level number) in the Today header and seven muscle fills on
  Muscles and a strip on Today. No animation at rest. Calm mode and the game switch remove all of it.
- **No colour alone:** a fill always has a number or word beside it; difficulty has a shape and a word.
- **Targets:** 48 dp minimum, 56 dp primary, 8 dp gaps. Text scales to 200%.
- **No text characters as icons** (`›`, `×`, `+`, `↑`). Every symbol is from [icon-spec.md](icon-spec.md).
- **Decorative motion** is only: page slide, panel arrival, tick draw, bar fill, one level-up step (D3).
- **Demo data** appears only in mockups, labelled "demo data".

## 3. Colour tokens

Contrast was computed by `docs/specs/contrast.py` **[ran]**. Required: 4.5:1 for text, 3:1 for control
outlines and accent lines. Every pair below passed; lowest value shown.

### Direction A, Chalk

| Token | Light | Dark | Lowest ratio (light / dark) |
|---|---|---|---|
| bg | #F4F1EA | #151412 | |
| surface | #FBF9F4 | #1E1C19 | |
| pressed | #EAE5DA | #2A2723 | |
| ink | #161513 | #F4F1EA | 16.18 / 15.07 |
| muted | #5C574F | #B3ADA2 | 5.70 / 6.66 (on pressed) |
| accent (fill) | #E8541E | #E8541E | |
| onAccent | #161513 | #161513 | 4.97 / 4.97 |
| accentText | #A83A0F | #FF7A45 | 5.68 / 6.57 |
| accentLine | #C94314 | #E8541E | 4.33 / 5.01 (3:1 needed) |
| control | #7E776C | #7D766B | 3.93 / 3.78 (3:1 needed) |
| danger | #9E1B32 | #FF8FA0 | 7.01 / 7.84 |

### Direction B, Mitti

| Token | Light | Dark | Lowest ratio (light / dark) |
|---|---|---|---|
| bg | #F1E9DC | #17120E | |
| surface | #FAF5EB | #211A15 | |
| pressed | #E6DCCB | #2D241D | |
| ink | #1E1712 | #F3EBDD | 14.69 / 14.50 |
| muted | #5E5245 | #BDB1A0 | 5.59 / 7.21 (on pressed) |
| accent (fill) | #E9A21B | #F2B134 | |
| onAccent | #1E1712 | #17120E | 8.13 / 9.84 |
| accentText | #7A4E00 | #F2B134 | 5.97 / 9.09 |
| accentLine | #A66A00 | #F2B134 | 3.72 / 9.84 (3:1 needed) |
| control | #837564 | #8C7F6E | 3.71 / 4.39 (3:1 needed) |
| danger | #9A2330 | #FF8E8E | 6.56 / 7.78 |

**Muscle fill ramp** (both): 5 steps, none to full, made from the accent at 0, 20, 40, 65 and 100 percent
over `pressed`. Not checked for colour-blind safety; the number beside each fill carries the meaning
[unverified]. The 20 percent step is only a fill, never the only signal.

**U1 update (2026-12-16, supersedes the tones above).** Three tones per palette: ground `bg`, card `surface`, raised `pressed`. Chalk light #EDE9DF / #FBF9F4 / #E4DFD2; Chalk dark #100F0D / #1E1C19 / #2A2723; Mitti light #ECE3D3 / #FAF5EB / #E0D5C1; Mitti dark #120E0B / #241C16 / #33291F (bg to surface at least 1.12:1). Orange, teal, blue and green light accentText were darkened (#9F360D, #096259, #1C5A9E, #366311) so accentText reaches 4.5:1 on `pressed`. Added `Type.hero` (52/54) and `Type.big` (40/44).

## 4. Type [proposal]

| Token | A | B | Use |
|---|---|---|---|
| display | Condensed 600 48/52 | Barlow 600 44/48 | rest timer, level number |
| title | Condensed 600 28/32 | Barlow 600 26/32 | screen title |
| heading | Barlow 600 18/24 | Barlow 600 18/24 | exercise, muscle name |
| body | Barlow 400 16/24 | Barlow 400 17/26 | default |
| numeric | Condensed 600 24/28 | Barlow 600 24/28, tabular | weight, reps, XP |
| label | Barlow 600 14/20 | Barlow 600 14/20 | buttons, tabs |
| caption | Barlow 400 13/18 | Barlow 400 13/18 | hints (the minimum size) |

Tabular figures always. The rupee sign falls back to another font. [read CLAUDE.md]

## 5. Spacing, shape, targets

Spacing 4, 8, 12, 16, 24, 32, 48. Screen edge 16. Dividers 1 px (A). B uses space and tonal panels instead
of dividers. Shapes per section 1. No shadows in either.

**U1 update.** Radii: Chalk panel 24, hero 28, button 28, sheet 28; Mitti 28, 32, 28, 32. Panels are tonal in both styles; the tab mark is a pill in both.

## 6. Components

Each is built once in `lib/design` in R2 and used everywhere.

| Component | A, Chalk | B, Mitti |
|---|---|---|
| **Set tile** | One ruled row: set number, `40 kg x 8` in numeric type, difficulty icon, 48 dp tick | Same content on a tonal pill 56 dp high |
| **Difficulty row** (Easy, Good, Hard, Failed) | 4 equal buttons, each icon above word, selected = ink fill | 4 pills, selected = saffron fill |
| **Muscle card** | Row: muscle icon, name, level number, fill bar | Tonal panel with the same four things |
| **Growth delta chip** | Outlined chip: arrow icon and `+7.5 kg`. Zero or negative shows `same` or `lighter week`, neutral ink, never red | Filled chip, same rule |
| **Progress bar** | 8 high, track `divider`, fill `accentLine`, count beside it (`7 of 15 sets`) | 10 high rounded, same rule |
| **Rank badge** | Small drawn mark per rank plus `Level 7`; outline only, one orange detail | Filled mark in saffron on a `pressed` disc |
| **Fuel card** | One ruled block, meal list inside, `Skip` text button | Tonal panel |
| **Fact strip** | One line, icon at left, `Hide` | Same, tonal |
| **Quest card** | One line, tick when done, `Not this` | Same |
| **Level-fill body** | Outline body (7 regions), fill ramp | Soft solid body, fill ramp |
| **Primary button** | 56 high, accent fill, ink label, radius 10 | 56 high, pill |
| **Skeleton** | Grey blocks in the final layout, opacity pulse only | Same, rounded |

**U1 update.** AkPanel (tonal), AkHero, AkStat, AkPill and AkPill.small, AkRestBar are new or restyled; AkButton primary, onHero and secondary tonal pill; AkBar 10 dp, zero value draws no fill; DifficultyRow tiles 76 dp.

## 7. Motion (D3) [proposal within D3]

| Moment | Time | Motion |
|---|---|---|
| Press | 100 ms | scale 0.97 and opacity |
| State change, tick draw, chip | 200 ms | opacity, tick stroke draws |
| Bar fill, panel arrival | 260 ms | transform scaleX, or rise 12 px and fade (B) |
| Page in / out | 380 / 240 ms | slide from the right, page below drifts left (D3) |
| Sheet in / out | 280 / 200 ms | slide up |
| Level-up | 800 ms, once | the new level number fades up from 12 px; the rank mark (if new) fades in; no elastic, no rays, no loop |

Only transform and opacity animate. Reduced motion or the app's Animations switch set to Off: pages and
panels cross-fade in 120 ms, bars show full, no slide. The Animations switch also has "Always" for phones
that report animations off [read flutter/lib/motion.dart]. Haptics follow the Vibration switch: light tick
for a set, two pulses for rest over, one medium click for a level.

## 8. Voice

Calm coach, plain words. Numbers first. Examples: `Legs today.` `Start`, `3 of 12 sets`, `Heavier than last time`,
`Good session.` Never: streak, lost, missed, behind, cheat, earn back, "no pain no gain", body-shaming,
medical claims. Facts and tips say where they came from. Rank names carry the line "working names" (D10).

## 9. Accessibility

Text 4.5:1, large text and lines 3:1 [ran, section 3]. Screen-reader name, role and state on every control.
Visible 2 px focus ring. 200% text on every screen (wireframes list what reflows). Charts have a text
summary and a table. Rest end: vibration and a visual change. Not yet tested with TalkBack [unverified].

## 10. Open design questions for the owner

1. A or B (section 1)?
2. Muscle fill ramp: five steps, or three (none, some, strong) for easier reading?
3. Rank marks: placeholder drawings from akhada objects (see `docs/gamification-design.md` section 4). Keep?

## U1 springs (D3 amended)
`AkSpring.critical`: mass 1, stiffness 500, damping 2*sqrt(k*m) (critical, no overshoot, within 0.01 of target at 300 ms). `springTo(controller, target)` in lib/design/spring.dart. Used for press release (after a 100 ms linear scale to 0.97), the tab pill and DifficultyRow selection. Reduced motion: no spring, changes at once.
