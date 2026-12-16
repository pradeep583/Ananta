# U1 spec: tonal tokens, hero and pill components, springs (agent "System2")
Source of truth: docs/ux-upgrade.md sections 4 and 4b, docs/decisions.md (D2 clarified, D3 amended, D15), mockups docs/mockups/up-*.png (look and proportions; HTML, copy the intent), docs/design-system-v2.md. No new library. No git. No blur, glow, shadow or gradient anywhere (tone only).

## Files owned
`lib/tokens.dart`, `lib/design/*.dart` EXCEPT `icons.dart`, `body_map.dart`, `body_art.dart` (the Art agent owns those), new `lib/design/spring.dart`, `docs/design-system-v2.md` (update section 3, 5, 6, 7 to match), `test/design_test.dart`, `test/design_contrast_test.dart`, `tool/design_sheet.dart`, `docs/mockups/r2-*.png` / `u1-*.png`. Not yours: screens, domain, data, icons.dart, body_map.dart.

## 1. Tokens (lib/tokens.dart)
Three tone steps per palette, used by every component: ground = `bg`, card = `surface`, raised = `pressed` (keep the field names; they are used everywhere).
- **Chalk** light: bg #EDE9DF, surface #FBF9F4, pressed #E4DFD2; dark: bg #100F0D, surface #1E1C19, pressed #2A2723. Keep ink, accent roles as they are, but muted text must reach >= 4.5:1 on bg, surface and pressed (darken muted if a pair fails; report the new value).
- **Mitti**: keep its tones but make sure card vs ground is visibly different in both themes (at least 1.12:1 luminance ratio between bg and surface; raise it if lower).
- Shape tokens: Chalk `radiusPanel` 24, `radiusHero` 28, `radiusButton` 28 (pill), `radiusSheet` 28; Mitti panel 28, hero 32, button 28 (pill), sheet 32. `PanelKind` becomes tonal for both styles (keep the enum, `ruled` stays defined but unused). Tab mark: Chalk keeps the line, Mitti the pill (the mockups show a pill for both; choose the pill for both and delete the line mark if nothing else uses it).
- `Type`: add `Type.hero` (Barlow Condensed 600, 52/54, Chalk; Barlow 600 48/52, Mitti), `Type.big` (40/44), keep the rest. Numbers always tabular.
- Update the Chalk regression test to the new values and say so in your report.

## 2. Components (frozen names; reuse existing files, change looks)
- `AkPanel` becomes a tonal card (`surface` fill, radius `radiusPanel`, padding 16, no border, no shadow); `pressedTone: true` uses `pressed`. Add `AkHero` (accent fill, radius `radiusHero`, padding 20, text colour `onAccent`; an optional `child`; no icon chips). Add `AkStat({big, caption, accent})` (big number at `Type.big`, caption 13 px muted).
- `AkButton`: primary = pill 56 dp accent fill with `Type.heading` label; `onHero: true` variant = ink fill with bg-coloured label (for use inside AkHero); secondary = tonal pill 48 dp (`pressed` fill, ink label), NOT an outlined box; text-only variant stays (`TextAction`, 48 dp tap area).
- `AkPill` (choice chip, 48 dp, selected = ink fill with bg text, unselected = `pressed` fill) and `AkPill.small` (32 dp, display only, not tappable).
- `DifficultyRow`: four equal tiles 76 dp tall, icon above word, unselected `pressed` fill, selected accent fill with `onAccent` content; selection never relies on colour alone (keep icon bars and word).
- `AkBar`: 10 dp, fully rounded, track `pressed`; fill `accentLine`; a bar with value 0 draws no fill (no sliver). `SetTile`: row with big tabular numbers (26 px), difficulty icon, and a 36 dp round tick that is accent-filled when done.
- `AkTabBar`: pill mark behind the active icon, bar on `bg`, no divider line.
- `AkRestBar` (new, docked bottom card with top corners `radiusSheet`): ring countdown (drawn, accent), "Rest" caption, big time, and -15 / +15 / Skip as tonal pills; Skip as the filled ink pill. Constructor: `AkRestBar({required Duration left, required Duration total, VoidCallback? onMinus, onPlus, onSkip})`.
- `Skeleton`: blocks use `pressed` with radius to match cards.
- `MuscleCard`, `RankBadge`, `DeltaChip`, `FuelCard`, `FactStrip`, `QuestCard`: restyle to tonal (pills for chips). `RankBadge` chip is 48 dp high in headers.
- Every tappable is >= 48 dp. Text at 200% must not overflow (existing tests loop all components).

## 3. Springs (lib/design/spring.dart), D3 amended
`AkSpring.critical` = a `SpringDescription` with mass 1, stiffness 420 and damping = 2 * sqrt(stiffness * mass) (critically damped, no overshoot, settles in about 250 ms; assert in a test that simulating it from 0 to 1 never exceeds 1.0001 and is within 0.01 of 1 by 300 ms). `springTo(AnimationController c, double target)` runs `c.animateWith(SpringSimulation(...))`. Use it in `AkPress` (press down 100 ms linear scale 0.97; release by spring back to 1), the sheet slide in `AkTabBar` pill movement (spring to the new tab) and `DifficultyRow` selection. Reduced motion: no spring, state changes at once (reuse how `Motion`/`AkPress` decide this).
Test: no spring-driven widget overshoots (sample the scale during release; never above 1.0 + 1e-3); reduced motion jumps.

## Acceptance (run; raw tails max 20 lines)
`flutter analyze lib/design lib/tokens.dart test tool` no issues in your files; `flutter test test/design_test.dart test/design_contrast_test.dart` pass (all 20 accent x style x brightness contrast combos still pass with the new tones; new tone pairs: ink/muted/accentText on bg, surface, pressed >= 4.5; accentLine and control >= 3 on bg and surface); `flutter test test/screen_test.dart test/shell_test.dart test/today_test.dart test/session_flow_test.dart test/muscles_test.dart test/growth_screen_test.dart test/you_test.dart` (the token change reaches every screen: fix only test expectations that are about old look values such as hairline panels or outlined buttons, using small Edit calls, and list every change; real behaviour tests must keep passing); `flutter test tool/design_sheet.dart` and look at the sheets. Grep lib/design lib/tokens.dart for BackdropFilter, ImageFilter, BoxShadow, Gradient: none. Report in 150 words. If a screen overflows after your change, fix it in your own component, not in the screen.
