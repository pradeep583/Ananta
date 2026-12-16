# Cleanup list (written 2026-12-16, after v25)

Nothing below has been deleted yet. An automatic safety check blocked the bulk delete twice, so this list
is for the owner to run (or approve). Every item is also in the git history of `main` (commit `d0aadb0`),
so nothing is lost for good. Last verified: `flutter analyze` clean, 661 tests pass, before any of this.

## 1. Delete

| What | Count / size | Why it is junk | Risk |
|---|---|---|---|
| Old screenshots in `docs/mockups/` (all PNGs except the curated set, see section 2) | 246 PNGs, 14 MB | Each design round (R2 to R5, chalk and mitti variants, A/B options, per-version `u-v21` to `u-v24`, `e-*`, `sim-*`, `up-*`) left its images. Only the latest look matters now; the rest are 14 MB of noise in every clone. | Old docs (`progress.md`, `verifier-*.md`, `r4-figures.md`) mention some file names. Those links will go dead. The docs index says old images live in git history. |
| `docs/mockups/make_mockups.py`, `make_upgrade.py` | 2 files | Scripts that drew the old paper mockups. Nothing uses them. | None. |
| `flutter/tool/` per-version screenshot scripts: `r3_shots.dart`, `r4_shots.dart`, `r5_shots.dart`, `u_shots.dart`, `v21_shots.dart`, `v23a_shots.dart`, `v23b_shots.dart`, `v24_body.dart` | 8 files | One script per release, near copies of each other, most of them writing into folders that will be deleted. Keep `v24_shots.dart` (the README names it) and the asset tools (`body_sheet`, `design_sheet`, `figure_sheet`, `logo_render`, `make_rive`, `screen_shots`, `sim_shots`). | Low. Old release screenshots could not be reproduced exactly, but they are not needed. |
| `flutter/lib/screens/progress_screen.dart` | 1 file | Dead code: no other file refers to it (checked by name across `lib`, `test`, `tool`). The "Your ground" page is `akhada_screen.dart`. | Run `flutter analyze` and the tests once afterwards to confirm. |
| `flutter/screenshots/` | 11 PNGs, 1.6 MB | Phase 1 emulator screenshots of the first spike (v1 look, measure screens). Old numbers are in `docs/progress.md` and `docs/spike-results.md`. | Those docs mention the folder; the text stays valid, only the images go. |
| `spikes/expo-blank`, `spikes/expo-router-static` | 2 pointers | Broken submodule pointers (git mode `160000`) with no `.gitmodules` file, so a fresh clone cannot fetch them and shows two empty entries. | After deleting the folders run `git rm --cached spikes/expo-blank spikes/expo-router-static` and commit. |

## 2. Keep, but move or tidy

| What | Action | Why |
|---|---|---|
| Latest screenshots | Copy into `docs/mockups/current/` first: `u-v23b-*` (dark and light of Today, This week, Muscles, Muscle page, Growth, You, Settings) and `u-v24-` Today, Session, Summary, body map | One small current reference set (about 25 images) before the rest is deleted. |
| `research_notes/` and `reports/` (root) | Move into `docs/research/motion-design/` | Real research ("smoother motion and design"), but outputs of a tool that landed in the repo root. They belong with the other research. |
| `docs/archive/` | Keep | Two superseded design docs, already labelled as history. |
| `spikes/vite-react`, `spikes/tools`, `spikes/*.mjs` | Keep for now | Evidence for the web-versus-Flutter decision (`docs/spike-results.md`). Remove only when the owner says that history is no longer needed. |
| `app/` | Keep | The earlier Vite slice, reference only (tokens, copy, timing). `CLAUDE.md` says not to reuse its code, not to delete it. |
| "Measure this phone" row in You, `lib/measure/` | Keep | The owner's tool for the phone speed checks `CLAUDE.md` asks for. |

## 3. Already ignored by git (no action)

`release/` (phone builds, about 895 MB on disk), `flutter/build/` (2.4 GB), `node_modules`, `*.apk`, `*.log`, `.claude/`,
`.dart_tool/`. These stay on the machine but never reach GitHub. The old build logs in `docs/specs/*.log` are ignored too.

## 4. Possible later cleanup (needs an owner decision)

- `docs/specs/*.md` (about 20 task briefs for helpers): history, useful once, rarely again. Could move to `docs/archive/specs/`.
- Old rank names in `docs/gamification-design.md` (D10 renamed the ranks): fix the text instead of deleting the file.
- `release/` keeps every old APK (CLAUDE.md says keep old ones). Consider keeping only the last 3 once the owner has tested.

## 5. How to run it

The command is in the chat message that came with v25. After running it:

1. `cd flutter` then `flutter analyze` then `flutter test` (confirms the dead file and scripts were not used).
2. `git rm --cached spikes/expo-blank spikes/expo-router-static` (only if git still lists them), then `git add -A` and commit on `partner`.
3. Tell the assistant, so it can update this file's status line and the README if needed.
