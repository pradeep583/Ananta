# Akhada design system v2

Phase 3A draft for review (2026-12-14). No code. Extends [design-taste.md](design-taste.md) and
`flutter/lib/tokens.dart`; screens are in [screens-v2.md](screens-v2.md). All sizes are starting
values until seen on the owner's phone.

## 1. Direction

**A chalked training log, not a game screen.** Flat chalk or near-black ground, ink type, big tabular
numbers, thin rules, one burnt orange. The one memorable thing is the **load numeral**: the weight and
reps you are about to lift, set very large in Barlow Condensed. Everything else stays quiet.

Keeping what works: palette, Barlow, spacing scale and radius from v1. No new font, library, icon set
or image asset.

## 2. Type

| Token | Face | Size / line | Use | Change |
|---|---|---|---|---|
| `display` | Barlow Condensed 600 | 48 / 52 | kg and reps of the current set, rest clock | new |
| `title` | Barlow Condensed 600 | 28 / 32 | screen name | same |
| `numeric` | Barlow Condensed 600 | 24 / 28 | set rows, totals | same |
| `heading` | Barlow 600 | 18 / 24 | exercise name, section | same |
| `body` | Barlow 400 | 16 / 24 | text | same |
| `label` | Barlow 600 | 14 / 20 | buttons, chips, tabs | same |
| `caption` | Barlow 400 | 13 / 18 | hints, sources | same |

- Tabular figures everywhere. Rupee falls back to Roboto.
- Text scales with the system setting, including 200%. `display` stops growing at 1.3× (it is already
  large); nothing else is capped. The intro wordmark is a drawing and does not scale.
- Sentence case. No all-caps headings.

## 3. Spacing, shape, targets

- Spacing: 4, 8, 12, 16, 24, 32, 48. Screen edge 16. Section gap 24.
- Radius: 0 rows, 6 buttons, chips and fields, 12 sheet tops.
- Dividers 1 px. No cards, no shadows.
- Touch targets 48 minimum, 56 for the primary button, which is pinned above the tabs.
- One primary (filled) button per screen.

## 4. Colour

One accent hue: **burnt orange `#E8541E`**. It marks the primary action, the current item and
progress. Nothing else. No green for done, no red for untrained or missed.

| Token | Light | Dark | Use |
|---|---|---|---|
| `bg` | #F4F1EA | #151412 | ground |
| `surface` | #FBF9F4 | #1E1C19 | sheets |
| `pressed` | #EAE5DA | #2A2723 | press state, current row |
| `ink` | #161513 | #F4F1EA | text, done tick |
| `muted` | #5C574F | #B3ADA2 | secondary text |
| `divider` | #D9D3C7 | #35312B | rules, progress track |
| `control` | #7E776C | #7D766B | field and chip outlines |
| `accent` | #E8541E | #E8541E | primary fill (ink text on it) |
| `accentLine` | #C94314 | #E8541E | progress fill, chart line, tab marker |
| `accentText` | #A83A0F | #FF7A45 | orange text, in the doc since v1, **not yet in code** |

### Heat ramp (new, muscle map only)

| Step | Weekly sets | Light | Dark |
|---|---|---|---|
| 0 | none | #F4F1EA | #151412 |
| 1 | 1–4 | #F0BAA3 | #5F2A16 |
| 2 | 5–9 | #EC8B65 | #9E3E1A |
| 3 | 10+ | #E8541E | #E8541E |

### Contrast, computed 2026-12-14 (not yet checked on a screen or in sunlight)

| Pair | Light | Dark | Needed |
|---|---|---|---|
| ink text, worst of bg/surface/pressed | 14.53 | 13.18 | 4.5 |
| muted text, worst | 5.70 | 6.66 | 4.5 |
| accent text, worst | 5.10 | 5.75 | 4.5 |
| progress fill on its track | 3.28 | 3.52 | 3 |
| accent line on bg | 4.33 | 5.01 | 3 |
| control outline on bg | 3.93 | 4.10 | 3 |
| ink outline on the four heat fills, worst | 4.97 | 3.26 | 3 |
| neighbouring heat steps | 1.45–1.52 | 1.60–1.81 | **below 3** |

The last row is the reason for a rule: **the heat map never carries meaning by colour alone.** Each
muscle group also shows its set count as text, and the body outline is drawn in ink.

## 5. Components

| Component | Spec |
|---|---|
| Primary button | 56 high, accent fill, ink label, full width |
| Outline button | 48 high, 1 px control outline |
| Chip (picker, filter) | 48 high, outline; selected = ink fill, bg text, tick mark |
| Stepper | − value +, each side 56 wide; tap the value to type it |
| Set row | number, kg, reps, 48 tick. Done = filled ink tick and the word "done" for screen readers |
| Progress bar | 8 high, divider track, accentLine fill, always with "7 of 15 sets" beside it |
| Daily line | one caption-size line with a 48 close target, divider above and below |
| Snackbar | ink fill, bg text, "Undo", 5 s, never the only way to undo |
| Sheet | surface, 12 radius top, drag handle, close button |

Icons: the existing hand-drawn set (one stroke weight, labels on tabs). New ones needed: swap, note,
plates, close.

## 6. Motion

Every motion explains a change. 300 ms or less, ease-out in, ease-in out, no spring or bounce.

| Moment | Time | Motion | Reduced motion |
|---|---|---|---|
| Press | 100 ms | opacity | same |
| Set done | 150 ms | tick opacity, scale 0.9→1 | tick appears |
| Progress bar | 250 ms | width | jumps |
| Rest bar in / out | 200 ms | opacity, 8 px slide | appears |
| Sheet | 250 / 200 ms | slide | appears |
| Level up | 300 ms | opacity, 8 px rise | appears |
| Figure loop | per exercise | pose keyframes | start and end poses side by side, Play button |

The full intro (1.9 s, once a day) is the one exception, at the owner's request.

## 7. Haptics

Through Android system types; no library. One switch in Settings, on by default.

| Event | Feel |
|---|---|
| Set done | light tick |
| Rest over | two short pulses |
| Personal best, level up | one medium click |
| Stepper, chip, tab | none |

**Limit:** pulses only happen while Akhada is open. The plan is a "keep the screen on during a
session" setting (no library). A rest alert with the screen off needs notifications and more native
code; that is a separate decision for the owner, off by default either way.

## 8. Voice

A calm coach. Short, specific, never guilty. Say what to do next.

| Say | Not |
|---|---|
| Legs: last trained 6 days ago. | You skipped legs! |
| Next time: 42.5 kg × 8. | Crush a new record! |
| Couldn't save that set. Try again. | Oops! Something went wrong. |
| Done for today. | Don't stop now! |

## 9. Accessibility

- Screen reader: every control named; the figure has a movement description; the rest clock announces
  at start, 10 s left and end, not every second.
- At 200% text: rows wrap, steppers stack, the primary button stays pinned, lists scroll.
- Colour is never the only signal.
- Left-handed: the tick column can move to the left (Settings, already in the v1 wireframe).
