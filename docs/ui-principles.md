# Akhada UI principles

Read this before any UI work. Status: draft, awaiting review.

**Akhada in one line:** log fast, see form clearly, stop without guilt.

## 1. Core principles

1. **Logging beats browsing.** The next likely action is already on screen.
2. **Prefill, then adjust.** Last values are the default.
3. **Undo, don't confirm.** Confirm only what cannot be undone.
4. **One primary action per screen.**
5. **Offline first.** Logging never waits for a network.
6. **Stable layout.** Controls don't move between releases without good reason.
7. **No interruptions mid-task:** no ads, upsells, ratings prompts or badges.

## 2. Tap budgets

Counted from the screen where the task starts, excluding typing. A change that breaks a budget needs a written reason.

| Action | Max taps |
|---|---|
| Start today's planned workout | 1 |
| Log a set same as last time | 1 |
| Log a set with new weight or reps | 4 |
| Skip or add rest time | 1 |
| Swap an exercise | 3 |
| Open a form guide from a workout | 1 |
| Repeat a previous meal | 2 |
| Log a recent or favourite food | 3 |
| Log a food from search | 5 |
| Log water | 1 |
| Log body weight | 3 |
| Turn calm mode on or off | 2 |
| Undo the last log | 1 |

## 3. One hand and the thumb zone

- Bottom tab bar: **Train, Eat, Progress, Settings**. Always icon plus label.
- Primary button sits in the bottom third, full width.
- Frequent controls (tick, +/−, add food) sit in the lower two thirds.
- Top of screen is for titles and rare actions only.
- Pickers and timers open as bottom sheets.
- Every swipe or drag has a button alternative ([WCAG 2.5.7](https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements.html), not re-opened).
- Offer a left-hand setting that mirrors the tick column.

## 4. Touch targets

| Element | Minimum |
|---|---|
| Any tappable thing | 44 × 44 px |
| Default on Android | 48 × 48 dp |
| Primary button, set tick | 56 px high |
| Gap between targets | 8 px |

WCAG 2.2 AA requires only [24 × 24](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html); [44 × 44](https://www.w3.org/WAI/WCAG22/Understanding/target-size-enhanced.html) is the AAA level. Akhada adopts 44 as its floor. Apple suggests [44 pt](https://developer.apple.com/design/human-interface-guidelines/buttons) and Material [48 dp](https://m2.material.io/design/usability/accessibility.html) (both seen via search summary).

## 5. Accessibility (WCAG 2.2 AA)

- Text contrast at least **4.5:1**; large text (18 pt, or 14 pt bold) at least **3:1** ([1.4.3](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)).
- Control borders, icons, states and chart marks at least **3:1** ([1.4.11](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html)).
- Never use color alone. Pair it with an icon, label or shape.
- Text scales to 200% without loss. Respect the system text size.
- Every control has a screen-reader name, role and state.
- Visible focus ring, 2 px.
- Rest timer end: visual and vibration; sound optional.
- Charts have a text summary and a table view.

## 6. Empty, loading and error states

| State | Rule | Example copy |
|---|---|---|
| Empty | Say what goes here and give one action. No sad mascots. | "No meals yet today. Add one when you like." |
| Loading under 300 ms | Show nothing extra. | |
| Loading longer | Skeleton in the final layout. No full-screen spinner. | |
| Offline | Keep working. Small note. | "Offline. Saved on this phone." |
| Error | What happened, what is safe, what to do. No blame, no codes alone. | "Couldn't sync. Your workout is saved. Retry" |
| Search with no result | Offer to create it. | "No match for 'ragi mudde'. Add it" |
| Partial data | Show what exists; don't fill gaps with zero. | "3 days logged this week" |

## 7. Motion

- Motion explains a change. No decoration, confetti or bouncing.
- Durations: 100 ms (press), 200 ms (state), 300 ms at most (sheet or screen). Ease-out in, ease-in out.
- Nothing flashes.
- Honour the system "reduce motion" setting: cross-fade or instant ([2.3.3](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html), AAA; adopted anyway).
- **Form animations:** 2 to 4 second loop, side or 45° view, working muscle marked by color and label, 2 or 3 text cues, pause and slow controls. Anything auto-moving past 5 seconds needs pause ([2.2.2](https://www.w3.org/WAI/WCAG22/Understanding/pause-stop-hide.html)). With reduce motion on, show start and end frames as stills.

## 8. Healthy use

### What the evidence says

Read the strength column. Most of this is correlation.

| Finding | Strength | Source |
|---|---|---|
| Of 105 people with a diagnosed eating disorder, about 75% had used MyFitnessPal; 73% of those users felt it contributed at least somewhat | Self-report, cannot show cause | [Levinson et al., 2017](https://pmc.ncbi.nlm.nih.gov/articles/PMC5700836/) |
| College students who used calorie trackers reported more eating concern and restraint (N = 493) | Cross-sectional (seen via search summary) | [Simpson & Mazzeo, 2017](https://pubmed.ncbi.nlm.nih.gov/28214452/) |
| Across 27 studies, tracking tech was associated with disordered eating in surveys, not replicated in experiments; direction unknown | Systematic review | [Moody et al., 2025](https://pmc.ncbi.nlm.nih.gov/articles/PMC12547374/) |
| One month of MyFitnessPal did not raise eating-disorder risk in 200 low-risk undergraduate women | Randomised trial; narrow group, short | [Hahn et al., 2021](https://pmc.ncbi.nlm.nih.gov/articles/PMC9109125/) |
| Measuring an activity raised how much people did but could lower enjoyment | Six experiments (abstract via search summary) | [Etkin, 2016](https://scholars.duke.edu/publication/1134328) |
| Highlighting a broken streak lowers later engagement compared with an intact one | Seven studies (abstract only) | [Silverman & Barasch, 2023](https://academic.oup.com/jcr/article-abstract/49/6/1095/6623414) |
| Goals with built-in slack can help people persist after a miss | Experiments (seen via search summary) | [Sharif & Shu](https://chibe.upenn.edu/publications/nudging-persistence-after-failure-through-emergency-reserves/) |
| Rigid dietary control goes with more binge eating and higher BMI; flexible control with less | Correlational (abstract via search summary) | [Westenhoefer et al., 1999](https://reposit.haw-hamburg.de/handle/20.500.12738/4242) |

**Honest reading:** tracking is not shown to cause eating disorders, and it is not shown to be safe for people who are vulnerable. The rules below are cautious design choices informed by this research. None has been tested in Akhada.

### Rules

**Weekly goals**
- Goals are per week, not per day. Default: 2 strength days ([WHO: 2 or more](https://pmc.ncbi.nlm.nih.gov/articles/PMC7719906/), seen via search summary). The user can change it.
- Any days count. Rest days are normal, not gaps.
- Show "2 of 3 this week", never a countdown of failures.
- A new week starts clean. No debt carries over.

**No streak shaming**
- No streaks, flames, chains or "don't break it".
- No guilt notifications. Reminders are opt-in, at most one a day, neutral.
- Returning after a break: "Welcome back. Pick up where you like."
- No public rankings or weight comparisons.

**Calm mode** (one switch, offered at setup)
- Hides calories, macros, body weight and deltas.
- Food becomes a simple note of what was eaten.
- Progress shows sessions, strength and how it felt.
- No data is deleted; turning it off restores numbers.

**"Good enough" stop signals**
- Weekly goal met: "That's your week. Anything more is optional."
- Planned sets done: "Done for today." The Finish button becomes primary.
- Meal logged roughly: "Close enough is fine." Offer small / medium / large portions.
- No nudge to add more after either.

**Food language and numbers**
- No "good", "bad", "cheat", "clean" or "earned".
- No red or green for eating. Use neutral color.
- Show ranges ("about 1,800 to 2,100"), not a hard limit.
- Never show negative "calories left".
- Exercise does not "buy back" food.
- No calorie target below a clinically reviewed floor. The value needs a qualified reviewer; none is set here.
- No before/after photos in prompts or marketing.

**Game layer**
- XP, levels and ranks follow [gamification-design.md](gamification-design.md): XP never decreases, no streaks, no penalties, nothing for food or body weight. Calm mode hides it.

**Support**
- Settings has a plain "Food tracking feeling hard?" page with calm mode, pause tracking, export, delete, and helpline links. Helplines must be verified for each country before release.
- Akhada gives no medical advice and does not diagnose.
- Age rule (suggest 18+): open question.

## 9. Design tokens

**Colors and fonts live in [design-taste.md](design-taste.md#tokens-starting-point).** It replaces the Phase 0 violet palette and system fonts.

### Spacing, radius, elevation
- Spacing: 4, 8, 12, 16, 24, 32, 48.
- Screen side padding 16. Section gap 24.
- Radius: rows 0, buttons and inputs 6, sheet tops 12.
- Flat: surface color and 1 px dividers, no card shadows.

### Type
Barlow Condensed for titles and big numbers, Barlow for the rest. Tabular numerals for weights, reps, timers and XP. Barlow has no ₹ or Devanagari glyphs, so those use fallback fonts.

| Token | Size / line | Font and weight | Use |
|---|---|---|---|
| display | 48 / 52 | Condensed 600 | Rest timer |
| title | 28 / 32 | Condensed 600 | Screen title |
| heading | 18 / 24 | Barlow 600 | Section, exercise name |
| body | 16 / 24 | Barlow 400 | Default, inputs |
| numeric | 24 / 28 | Condensed 600 | Set values |
| label | 14 / 20 | Barlow 600 | Buttons, tabs |
| caption | 13 / 18 | Barlow 400 | Hints (minimum size) |

### Motion tokens
`fast` 100 ms, `base` 200 ms, `slow` 300 ms.

## 10. Before merging any UI

- [ ] Within tap budget
- [ ] One-handed on a 360 px wide screen
- [ ] Targets 44 px or more
- [ ] Light and dark contrast pass
- [ ] Works at 200% text size and with a screen reader
- [ ] Reduce motion honoured
- [ ] Empty, loading, offline and error states built
- [ ] Calm mode and game off checked
- [ ] [design-taste.md](design-taste.md) checklist passed, run at 360 px and 412 px
- [ ] No streak, shame or food-judgement wording
