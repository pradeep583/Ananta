# Vertical slice: Exercise detail (measured 2026-12-14)

Code: `app/`. Run `npm run build`, then `npm run preview` (http://127.0.0.1:4610).
Tools: `node tools/shots.mjs | check.mjs | keyboard.mjs | measure.mjs | lighthouse.mjs`.

## Budget
| Metric | Measured | Target / fail |
|---|---|---|
| Initial JS, gzip | 74.7 KB | 250 / 300 KB |
| Fonts | 67.3 KB | 65 / 80 KB (over target) |
| First load, total | 149.4 KB | 450 / 600 KB |
| Art and keyframes per exercise, gzip | 1.8 to 1.9 KB | 15 / 30 KB |
| LCP, Lighthouse devtools throttling (Slow 4G, 4x CPU) | 2.08 s | 2.2 / 2.5 s |
| TBT, same | 51 ms (simulated 9x CPU: 214 ms) | 150 / 200 ms |
| CLS | 0 | 0.05 / 0.1 |
| Lighthouse performance / accessibility | 97 / 100 (devtools), 100 / 100 (simulated) | |
| Add set, tap to next frame, 4x CPU | 38 ms median, 46 ms worst | 100 / 200 ms |
| Animation, 4x CPU | 75 fps, 0 dropped, 0 paints, 0 layouts | 60 fps; fail under 55 |

Lighthouse values are medians of 3 runs. Frame figures are headless Chrome on a fast PC with a 75 Hz
frame clock; CPU throttling slows the main thread only, not the compositor or GPU.

## Checked
- 360 x 740 and 412 x 915, light; 360 dark; reduced motion (two stills, no running animations).
- No sideways scroll, no control under 44 px, no console errors.
- Add, delete, undo, reload, separate lists per exercise, corrupt and full storage.
- Keyboard tab order; no focused control hidden behind the logger.

## Not done or failing
- No real phone, no sunlight check.
- No screen reader pass.
- Offline: not designed. There is no service worker, so a reload without network fails.
- 200% text: no sideways scroll, but with only the page font size raised the logger takes 311 of 740 px.
  It unpins when the browser's own font setting is large; that path was not tested.
- Cues and muscle lists are not reviewed by a coach.
- Font licence (OFL) full text is not yet shipped with the files.

## Choices beyond the docs
- New divider colour (#D9D3C7 light, #35312B dark), not in the token table.
- The visible page title was removed because the exercise switch already shows the name.
- Figure redrawn (2026-12-14): skin is a mix of ink and background, clothing is ink. Lighthouse and frame figures re-run after the redraw. This web slice is now a reference only; the app is being built in Flutter.
- Orange also fills the worked muscles.
