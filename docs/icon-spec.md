# Akhada icon spec (R1)

One original set, drawn as vectors and painted with `CustomPainter` or SVG paths (no icon library, no
emoji, no text characters). Replaces the text glyphs used today (`›`, `×`, `↑`, `↓`, `+`, `−`) and the two
separate path sets in `shell.dart` and `settings_screen.dart` [read audit section 4.5].

## Construction rules

- **Grid:** 24 x 24 dp, 2 dp safe margin, live area 20 x 20.
- **One stroke weight:** 2 dp at 24 dp (scales with the icon size: stroke = size / 12).
- **Caps and joins:** round caps; joins round (Mitti) or mitre-cut at 45 degrees (Chalk).
- **No fills** except one small solid dot (3 dp) where a state needs it (current tab, selected difficulty),
  and the seven muscle icons (D16, below).
- **One colour per icon:** `ink`, `muted` or `accentLine`. Active tab uses ink plus the accent mark.
- **Sizes:** 24 dp in rows and tabs, 20 dp inside chips, 32 dp in empty states.
- **Muscle icons (D16, U1):** a small cropped body taken from the one body art (`lib/design/body_art.dart`):
  the silhouette as a light wash of `muted` (30%), the named group's regions as a solid fill in the icon
  colour. Biceps on the front body, triceps on the back body, back on the back body, the rest on the front.
  Each icon uses its own square crop (`bodyCrops`) so the region is large at 20 dp. The crop fills the 20 dp
  live area; the 2 dp stroke rule does not apply to these seven (no outlines). A 52nd icon, `settings`
  (two sliders with ring knobs), was added in U1 and is not wired yet.
- **Check:** each icon must be recognisable at 20 dp and in grey scale.

## Full list (52)

| Group | Icons | Meaning |
|---|---|---|
| **Tabs (4)** | today, muscles, growth, you | barbell; torso with region lines; rising line with a dot; head and shoulders |
| **Muscle groups (7)** | chest, back, shoulders, biceps, triceps, legs, core | solid region on a cropped body (front or back) |
| **Equipment (5)** | machine, dumbbell, barbell, cable, bodyweight | one object each; bodyweight is a standing figure |
| **Set difficulty (4)** | easy, good, hard, failed | 1 bar, 2 bars, 3 bars, two bars and a cross. Shapes differ so colour is never needed |
| **Exercise level (3)** | level easy, medium, hard | 1, 2, 3 chevrons |
| **Fuel (4)** | pre-workout, post-workout, meal, skip | bowl with a sun; bowl with a check mark line; bowl; bowl with a slash |
| **Rank (6)** | naya, shagird, pattha, pehlwan, ustad, level ring | turned soil; stone ring; two clubs; pole; tree; circle that holds the level number |
| **Actions (14)** | back, forward, close, add, remove, check, swap, skip, note, timer, more, filter, search, info | the usual shapes, drawn in this set |
| **States (4)** | rest day, offline, error, empty | moon; cloud with a slash; triangle with a bar; open box |

Total: 4 + 7 + 5 + 4 + 3 + 4 + 6 + 14 + 4 = **51** drawings, plus `settings` = **52**.

## Delivery

- R1: the Designer draws a sample of 16 in SVG for the mockups, in both styles (Chalk: straight, mitred;
  Mitti: curved, round).
- R2: the System agent turns the chosen style into `lib/design/icons.dart` (paths as constants, one painter).
- Acceptance (verifier): every name in the table exists; a test fails if any icon uses a stroke other than 2 dp
  at 24 dp or lies outside the 20 dp live area; a screenshot sheet at 20 and 24 dp in light and dark.

## Unverified

How well the muscle icons read at 20 dp; whether the rank marks suit people who know akhada culture (D10).
