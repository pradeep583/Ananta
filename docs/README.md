# Docs index

Read in this order to pick the project up again. **Current** files describe how things are now;
**History** files record how we got here and are kept as evidence, not as instructions.

## Start here (current)
| File | Why |
|---|---|
| [../README.md](../README.md) | What the app is, how to run, test and build |
| [../CLAUDE.md](../CLAUDE.md) | Working rules (git, phases, game rules, code rules). Wins over other docs |
| [mission.md](mission.md) | Mission, vision, principles, roadmap, how to work token-efficiently |
| [decisions.md](decisions.md) | Every decision D1 to D21 with the reason. Check here before changing behaviour |
| [progress.md](progress.md) | Dated log of every version, with test and build output and what was unverified |
| [NEXT.md](NEXT.md) | The single next task and known issues (short) |
| [../DESIGN_BIBLE.md](../DESIGN_BIBLE.md) | Visual rules for every screen |
| [design-taste.md](design-taste.md) | Anti-slop checklist to run before showing a screen |
| [ui-principles.md](ui-principles.md) | UI principles (calorie and body-weight parts do not apply: food is portions) |
| [gamification-design.md](gamification-design.md) | XP, levels, ranks, quests (rank names were later changed by D10) |
| [issues.md](issues.md) | One-line open issues |

## Product and evidence (current)
| File | Why |
|---|---|
| [research/evidence.md](research/evidence.md), [research/volume.md](research/volume.md) | What each training number is based on, and what has no source ("App default, adjustable") |
| [specs/s1-planner.md](specs/s1-planner.md), [specs/s1-learning-rules.md](specs/s1-learning-rules.md), [specs/s1-evidence.md](specs/s1-evidence.md) | The weekly planner and its learning rules |
| [research/week-simulation.md](research/week-simulation.md) | The 1 week, 3 month and 6 month customer simulation: findings, page-by-page behaviour, progress numbers, customisation proposals |
| [specs/v24-simulation.md](specs/v24-simulation.md), [specs/v24-sim-addendum.md](specs/v24-sim-addendum.md) | How the simulation was designed |
| [ux-upgrade.md](ux-upgrade.md) | The look-and-feel upgrade proposal that v21 to v23 carried out |
| [icon-spec.md](icon-spec.md) | The icon set |

## History (read only when you need the why)
- `r0-audit.md`, `plan-v2.md`, `design-system-v2.md`, `screens-v2.md`, `archive/`: the early redesign rounds R0 to R5.
- `research-*.md`, `research/A-*.md` to `F-*.md`, `research/motion-design/`: background research (apps, UI, Flutter, gamification, motion).
- `spike-results.md`, `slice-results.md`: Phase 1 web spikes and the first vertical slice.
- `research/verifier-*.md`, `research/critic-*.md`: independent check reports for each phase.
- `specs/*.md` (r2 to v23): per-phase task specs given to helpers.
- `mockups/current/`: the latest screenshots (dark and light). Older screenshots were pruned in v25 and live in the git history of `main`.

## Conventions
- Tag claims as **[ran]** (a command was run and its output seen), **[read]**, **[seen]** (a screenshot was looked at) or **[unverified]**.
- "Done" means verified. Anything not run on a real phone is listed as unverified.
- Build logs (`*.log`) are ignored by git. Phone builds (`release/*.apk`) are ignored by git.
