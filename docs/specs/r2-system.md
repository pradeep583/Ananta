# R2 spec: System (agent "System")

Goal: tokens for both styles (Chalk and Mitti, D2: flat, no glass/blur/glow), the 51-icon set, and the shared
components, so R3 screens only assemble them. **No screen is changed. No new library.** Sources:
docs/design-system-v2.md (colours, type, components, motion), docs/icon-spec.md (icons), docs/decisions.md,
mockups in docs/mockups/ (look only; they are HTML, copy the intent, not the code).

## Files owned (only these)
`lib/tokens.dart` (extend; keep every existing name and value working), new `lib/design/*.dart`,
`test/design_test.dart`, `test/design_contrast_test.dart`, `tool/design_sheet.dart`, `docs/mockups/r2-*.png`
(output of the tool). **Not yours:** screens, `lib/widgets.dart`, `lib/glass.dart`, `lib/motion.dart`, `lib/main.dart`,
`lib/domain/*`, `lib/data/*`, `pubspec.yaml`. Read them if useful; do not edit. If you need a change there, write one line in docs/issues.md.
`lib/domain/difficulty.dart` exists and is frozen: `enum Difficulty {easy, good, hard, failed}` with `.label`.

## 1. Tokens (lib/tokens.dart; CLAUDE.md: tokens live in one file)
- Add `enum AppStyle { chalk, mitti }`.
- `Tokens` keeps `light` and `dark` (= Chalk, unchanged values) and `Tokens.of(context)` (unchanged behaviour: Chalk,
  brightness from MediaQuery). Add `Tokens.resolve(AppStyle, Brightness)` returning all four palettes from
  design-system-v2.md section 3 (exact hex), and `accent`, `onAccent`, `accentText` as per-palette fields (today `accent` and
  `onAccent` are constant getters: make them fields without changing Chalk values; add `accentText`).
- Add shape tokens per style: `radiusRow` (Chalk 0, Mitti 20 for panels), `radiusButton` (10 / pill 28), `radiusSheet` (16 / 24),
  `radiusPanel`, `panelKind` (ruled / tonal), `tabMark` (line / pill). Spacing, Sizes, Type stay; add `Type.numeric`
  and `Type.display` only if missing (design-system-v2 section 4); Mitti uses Barlow 600 where Chalk uses Barlow Condensed 600
  for title and numeric.
- Add `StyleScope` (InheritedWidget) in `lib/design/style_scope.dart`: `StyleScope.of(context)` returns the
  `AppStyle` (default chalk when none) and `Ak.tokens(context)` returns `Tokens.resolve(style, brightness)`. All
  new components read tokens only through `Ak.tokens(context)`, so a Settings switch can change style with no component changes.
  Do NOT wire the switch into main.dart or Settings (R3 does that).
- Muscle fill ramp: `Tokens.fill(int step)` (0 to 4) = accent at 0, 20, 40, 65, 100 percent over `pressed` (design-system-v2 section 3).

## 2. Icons (lib/design/icons.dart)
- `enum AkIcon` with all 51 names from docs/icon-spec.md (tabs 4, muscles 7, equipment 5, difficulty 4, exercise level 3,
  fuel 4, rank 6, actions 14, states 4) and `class Ico extends StatelessWidget(AkIcon icon, {double size = 24, Color? color})`.
- Drawn by one `CustomPainter` from path data on a 24 x 24 grid: stroke = size / 12 (2 dp at 24), round caps; round joins
  in Mitti, mitred joins in Chalk (`StyleScope`). No fills except the single 3 dp dot where the spec says. Live area 20 x 20:
  every path point inside 2..22. No emoji, no text glyphs, no icon font, no package.
- `lib/figure/svg_path.dart` parses only `M L C A Z` (uppercase); check it before use. Circles are drawn with the canvas, not parsed.
- Difficulty icons: 1 bar, 2 bars, 3 bars, two bars and a cross (colour never the only signal). Muscle icons: one torso or limb
  outline in `muted` with only the named region in the main colour. Chalk is straight/mitred; Mitti uses the same geometry with round joins
  (a separately curved Mitti set is out of scope; say so in docs/issues.md).
- Every icon needs a semantic label (`Semantics`) or can be marked decorative with `excludeSemantics`.

## 3. Components (lib/design/, one file each, barrel `lib/design/design.dart`)
All 48 dp targets or larger when tappable, text scaling to 200% without overflow, press feedback 100 ms (scale 0.97 and opacity),
reduced motion respected (reuse `lib/motion.dart` helpers by importing, do not edit). Names are frozen:
`AkButton` (primary 56 high / outline 48), `SetTile` (number, `40 kg x 8`, difficulty icon, tick; `onTick`), `DifficultyRow`
(4 buttons, `Difficulty? selected`, `onSelect`; icon over word, selected = filled), `MuscleCard` (icon, name, level, bar),
`DeltaChip` (icon + text, e.g. `+7.5 kg`; zero is `same`, negative is `lighter week` in neutral ink, never red),
`AkBar` (progress bar with a count label), `RankBadge` (rank id 0 to 4 + level number; placeholder drawing from the rank icons), `FuelCard`
(slot title, one line, Skip), `FactStrip` (icon, one line, Hide), `QuestCard` (one line, tick, Not this), `Skeleton` (grey blocks, opacity pulse
only), `AkTabBar` (4 tabs, icon + word, Chalk line mark / Mitti pill mark). Panels: ruled in Chalk (hairline dividers), tonal in Mitti
(`pressed`/`surface` fill with a 1 px `divider` border), via a shared `AkPanel`. No gradient, no blur, no shadow, no glow anywhere.
Text uses `Type.*` from tokens.dart. A label is 8 words or fewer; components never add text of their own except fixed words listed here.

## 4. Tests and tools
- `test/design_contrast_test.dart`: for all 4 palettes, assert ratios >= 4.5 for text pairs (ink/muted on bg, surface, pressed;
  accentText on bg and surface; onAccent on accent; danger on bg and surface) and >= 3.0 for accentLine and control on bg and surface.
  Reproduce the maths in docs/specs/contrast.py (read it). If a pair fails, report it; do not change hex values on your own.
- `test/design_test.dart`: every `AkIcon` builds in all 4 combos; painted bounds lie inside the live area; stroke is size/12; each component builds in
  4 combos at text scale 1.0 and 2.0 with no overflow; `DifficultyRow` calls `onSelect` with the right value; `AkTabBar` reports the tapped index;
  `Tokens.of` still returns the old Chalk values (regression).
- `tool/design_sheet.dart` (same pattern as tool/screen_shots.dart): writes `docs/mockups/r2-icons-{chalk,mitti}-{light,dark}.png` (all icons at 20 and 24 dp
  with names) and `r2-components-{chalk,mitti}-{light,dark}.png`.

## Acceptance checks (run; paste raw tails, 20 lines max each)
1. `flutter analyze lib/design lib/tokens.dart test/design_test.dart test/design_contrast_test.dart tool/design_sheet.dart`: no issues.
2. `flutter test test/design_test.dart test/design_contrast_test.dart`: passes.
3. `flutter test test/screen_test.dart`: still passes (proves existing screens are unchanged by the token edit).
4. `flutter test tool/design_sheet.dart` writes the 8 PNGs; open two and say what you see (alignment, clipping).
Other agents run in the same tree: judge only your own files' analyzer output.

## Report (150 words max): status, files changed, check results, unverified, blockers. Out-of-scope problems: one line each in docs/issues.md. No git.
