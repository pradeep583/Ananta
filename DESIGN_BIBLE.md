# Ananta design bible

UX, UI and CX rules for new screens. Written 2026-12-14 from the owner's brief.

**Where it applies now:** the Settings page. Other screens still follow
[docs/design-taste.md](docs/design-taste.md), which rejects blur, glass and spring motion. Where the
two disagree, this file wins on Settings and on screens the owner asks to be built from it.

**Game and content rules in [CLAUDE.md](CLAUDE.md) always apply:** no guilt, no streak loss, no
calories or body weight, calm mode, game off switch.

## 1. Core principles

| From | Take |
|---|---|
| Apple, Liquid Glass | Content first. Translucent layers, a soft highlight on the edge, real depth. Concentric corners (inner = outer − padding). Large title that collapses on scroll. Interruptible spring motion. |
| Google, Material 3 Expressive | Spring physics, shapes that answer touch, bold readable type, clear state feedback, colour with a job. |
| OnePlus, OxygenOS | Speed is the feature. No clutter, instant response, subtle depth, nothing decorative that slows. |
| Vivo, OriginOS | Fluid soft-glass cards, large rounded shapes, things visibly travel to their next state, rich but calm. |

**Always:** consistency over novelty · one primary action per screen · progressive disclosure · every
tap answers at once · confirm destructive actions, offer undo where possible · designed empty, loading
and error states.

## 2. Glass system

Flutter has no CSS, so the tokens are Dart values in `flutter/lib/glass.dart`, on top of
`tokens.dart`.

| Token | Light | Dark |
|---|---|---|
| Glass fill | surface at 72% | surface at 72% |
| Edge highlight, 1 px | white at 90% | white at 10% |
| Shadow, two layers | ink 6% blur 16 y 6, ink 4% blur 2 y 1 | black 40% and 30% |
| Blur sigma | 24 | 24 |
| Saturation | 1.4 | 1.4 |
| Danger | #9E1B32 | #FF8FA0 |

- **Radii:** 8, 12, 20, 28. Concentric: a card of 20 with 8 padding holds 12.
- **Spacing:** 4, 8, 12, 16, 24 (32 and 48 for large gaps).
- **Type:** large title Barlow Condensed 36 → 22 collapsed; heading 18; body 16; label 14; caption 13.

Rules:
- **At most 3 blurred surfaces on screen, all small** (title bar, sheet, nav). Never a full-screen blur.
  Cards use translucent fill, highlight and shadow without blur: over a flat ground a blur shows
  nothing and still costs the GPU.
- **Fallback:** when the phone asks for high contrast, glass becomes solid with a visible outline, and
  nothing is blurred. There is no reliable "low-end phone" signal, so blur is kept small everywhere.
- Text on glass keeps WCAG AA (4.5:1; 3:1 for large text and control outlines).

## 3. Motion

| Kind | Time | Curve |
|---|---|---|
| Micro (press, tick) | 120–180 ms | spring-like `Cubic(0.22, 1, 0.36, 1)` |
| Standard (sheet, segment, toggle) | 220–320 ms | same, or a real spring |
| Page | 350–450 ms | same |

- Press: scale 0.97, quick return.
- Lists: staggered entrance, 40 ms apart, 6 items at most.
- Pages: slide and fade; can be interrupted.
- **Animate only transform and opacity.** Never blur, shadow, width, height or position.
- Aim for 60 fps (120 where the screen does it).
- **Reduced motion:** no sliding or scaling; changes are instant or a short fade.
- **Special moments** (a goal reached): one short celebration, under 2 s, once per event. None on
  Settings.

## 4. UX and CX

- Targets at least 48 dp (the brief says 44; Android guidance is 48). Primary actions within thumb
  reach.
- Haptics through Android's own feedback, light and optional.
- Destructive actions: a confirmation that names what goes, and never beside a primary button.
- Every setting shows its change at once and is saved at once. No save button for a switch.
- A control that cannot work is disabled with one line saying why. A control for a feature that does
  not exist is left out.
- Words: short, friendly, specific. An error says what happened and what to do.
- Privacy: say "stored on this phone" only where it is true.

## 5. Checklist for a new screen (every line pass or fail)

1. Content first; one clear purpose; at most one filled button.
2. Uses the tokens above; corners concentric; spacing from the scale.
3. No more than 3 blurred surfaces, none full-screen.
4. Solid fallback under high contrast.
5. Text contrast AA in light and dark.
6. Targets 48 dp or more.
7. Every tap gives visible feedback.
8. Only transform and opacity animate; nothing loops without reason.
9. Reduced motion checked.
10. 200% text: nothing clipped or overlapping.
11. Screen reader: every control has a name, a role and a state.
12. Keyboard: reachable, visible focus ring, sheets close with Back or Escape.
13. No layout shift after first paint.
14. No dead control; every setting persists.
15. Destructive actions confirmed; errors say how to recover.
