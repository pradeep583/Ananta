# Akhada design taste: self-audit

Run this **before showing any screen**. One "reject" means fix it first. Read with [ui-principles.md](ui-principles.md) and [gamification-design.md](gamification-design.md).

## Identity
Clean, calm, a training ground with chalk on your hands. Flat, typographic, numbers first. Familiar where it matters: standard navigation, forms, gestures and back behaviour.

## Tokens (starting point)

| Token | Light | Dark |
|---|---|---|
| bg | #F4F1EA (chalk) | #151412 |
| surface | #FBF9F4 | #1E1C19 |
| pressed | #EAE5DA | #2A2723 |
| ink (text) | #161513 | #F4F1EA |
| muted text | #5C574F | #B3ADA2 |
| accent fill (burn orange) | #E8541E | #E8541E |
| text on accent fill | #161513 | #161513 |
| accent as text | #A83A0F | #FF7A45 |
| accent lines and icons | #C94314 | #E8541E |
| control border | #7E776C | #7D766B |
| danger (delete only) | #9E1B32 | #FF8FA0 |

**Why the starting palette changed** (computed contrast):
- Orange text on chalk is **3.26:1**, below the 4.5:1 needed for normal text. Use `accent as text`.
- White on orange is **3.67:1**. Also fails. Buttons use **ink on orange (4.97:1)**.

Lowest contrast across bg, surface and pressed: ink 14.5 / 13.2, muted 5.7 / 6.7, accent text 5.1 / 5.8, accent lines 3.9 / 4.1, control border 3.5 / 3.3, danger 6.3 / 6.9 (light / dark). Not yet tested on a screen or in sunlight.

**Type:** Barlow Condensed 600 for titles and big numbers, Barlow 400 and 600 for everything else. Numbers always `tabular-nums` (measured: works in both). ₹ comes from a fallback font.

**Spacing:** 4, 8, 12, 16, 24, 32, 48 only. **Radius:** 0 for rows, 6 for buttons and inputs, 12 for sheet tops. **Dividers:** 1 px.

## Reject on sight

- [ ] Purple or indigo gradient, or any decorative gradient
- [ ] Glassmorphism, backdrop blur, blurred blobs
- [ ] Neon or glow, coloured shadows
- [ ] Emoji used as icons
- [ ] Mixed icon sets, weights or sizes
- [ ] Grid of identical cards; cards where a list with dividers would do
- [ ] Default Inter, shadcn or Tailwind look
- [ ] Same rounded box around everything
- [ ] Lorem ipsum, "John Doe", fake testimonials, filler or hype copy
- [ ] Stock-style or 3D blob illustration
- [ ] Motion with no purpose; bounce or spring
- [ ] Confetti, particle bursts, flashing
- [ ] Fake urgency, countdowns to lose something
- [ ] Badge wall, red notification dots, more than one reward on screen

## Required

- [ ] **One accent hue.** Orange marks the primary action, the current item and progress. Nothing else.
- [ ] Done state is a filled ink tick plus the word or shape, not a second colour
- [ ] Flat surfaces, thin dividers
- [ ] Big tabular numbers for weight, reps, time, XP
- [ ] Real copy, with realistic Indian and gym examples
- [ ] Spacing only from the scale
- [ ] One icon set, one stroke weight, labels on tabs
- [ ] Targets 44px or more; primary 56px
- [ ] Every motion explains a change, 300 ms or less
- [ ] `prefers-reduced-motion` honoured
- [ ] Empty, loading, offline and error states designed
- [ ] Calm mode and "game off" checked
- [ ] No guilt, streak or food-judgement wording

## Squint test
1. Blur your eyes: is there exactly one obvious next action?
2. Swap in another app's logo: would anyone notice? If not, it is generic.
3. Remove every orange thing: does hierarchy still work from type and space?
4. Read the copy aloud: would a decent gym coach say it?

## Done means run

A screen is **not done** until:

- [ ] Run in a browser at **360px** and **412px** wide, light and dark
- [ ] Screenshots taken and checked against this list
- [ ] Measured against the [budget](research-build.md#5-proposed-performance-budget) with Slow 4G and 4x CPU
- [ ] Keyboard and screen-reader pass; 200% text size
- [ ] Results written down, including anything that failed
