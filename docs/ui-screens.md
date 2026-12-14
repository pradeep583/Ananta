# Akhada screen wireframes

Text wireframes built from [ui-principles.md](ui-principles.md), [design-taste.md](design-taste.md) and [gamification-design.md](gamification-design.md) (session-end, comeback and level display are drawn there). Phone portrait, 360 px wide. Names, numbers and foods are placeholders.

## Navigation

```
[ Train ]   [ Eat ]   [ Progress ]   [ Settings ]
```
Opens on Train. Exercise detail is pushed on top of Train, with a back button and the system back gesture. A running workout or rest timer stays as a slim bar above the tabs on every screen.

---

## 1. Train

### 1a. Before a workout

```
┌──────────────────────────────┐
│ Train                        │
│ This week  ●●○   2 of 3      │
│                              │
│ Today: Push day              │
│  Bench press        3 × 8    │
│  Shoulder press     3 × 10   │
│  Triceps pushdown   3 × 12   │
│  About 40 min                │
│                              │
│ Other routines           >   │
│ Start an empty workout   >   │
│ ┌──────────────────────────┐ │
│ │      Start Push day      │ │
│ └──────────────────────────┘ │
│ Train   Eat   Progress   Set │
└──────────────────────────────┘
```

### 1b. During a workout

```
┌──────────────────────────────┐
│ Push day · 18 min         ⋯  │
│ Bench press          [Form]  │
│ Last time: 40 kg × 8         │
│  Set   kg     reps    done   │
│   1   [40]    [8]     [✓]    │  completed: done-soft row
│   2   [40]    [8]     [ ]    │  current: highlighted
│   3   [40]    [8]     [ ]    │
│  + Add set                   │
│                              │
│  [−2.5]  40 kg  [+2.5]       │  steppers for current set
│  [−1]    8 reps [+1]         │
│ ┌──────────────────────────┐ │
│ │       Done, set 2        │ │
│ └──────────────────────────┘ │
│ Rest 1:12   [+30s]   [Skip]  │
└──────────────────────────────┘
```

- **Taps:** same set = 1. Changed weight and reps = 3 (two steppers, done). Tap a value to type it.
- **Rest timer:** starts on done; vibrates at zero.
- **Exercise list:** ⋯ offers swap, reorder (with up/down buttons), skip, finish.
- **Undo:** snackbar after each set, "Set 2 saved. Undo".
- **All sets done:** "Done for today." Finish becomes the primary button.
- **Finish summary:** duration, sets, one plain highlight, optional "How did it feel?" (easy / fine / hard), then Close. No share prompt.

### States
| State | What shows |
|---|---|
| First run | "No routine yet." Buttons: Pick a starter routine / Start empty |
| Rest day | "Nothing planned today. Rest counts." Link: train anyway |
| Weekly goal met | "That's your week. Anything more is optional." |
| Loading | Skeleton of the plan card |
| Offline | "Offline. Saved on this phone." |
| Save error | "Couldn't sync. Your workout is saved. Retry" |
| App closed mid-workout | Reopens on the same set |

---

## 2. Exercise detail

```
┌──────────────────────────────┐
│ ← Bench press                │
│ ┌──────────────────────────┐ │
│ │   looping line animation │ │
│ │   chest marked + label   │ │
│ │          [❚❚]  [0.5×]    │ │
│ └──────────────────────────┘ │
│ Cues                         │
│  1. Feet flat, chest up      │
│  2. Bar to mid-chest         │
│  3. Press up and slightly back│
│ Muscles: chest, triceps      │
│ Equipment: barbell, bench    │
│ Common mistakes          ▾   │
│ Your history             ▾   │
│  Best set · last 5 sessions  │
│ ┌──────────────────────────┐ │
│ │      Add to workout      │ │  "Back to workout" if active
│ └──────────────────────────┘ │
└──────────────────────────────┘
```

- **One scroll, no inner tabs.**
- **Reduce motion:** start and end frames side by side, with "Play" button.
- **Screen reader:** the animation has a text description of the movement.
- **Offline:** animations for saved routines are stored on the phone.

| State | What shows |
|---|---|
| No animation yet | Cues only, "Animation coming" |
| Custom exercise | Your notes, "Add cues" |
| No history | "Your sets will appear here." |
| Load error | Cues stay, "Couldn't load animation. Retry" |

Cue text above is illustrative. All cues need review by a qualified coach.

---

## 3. Eat

```
┌──────────────────────────────┐
│ Eat          ‹ Today ›       │
│ About 1,200 so far           │
│ Usual range 1,800–2,100      │
│ Protein 52 g          More ▾ │
│                              │
│ Breakfast           about 350│
│  Idli ×3, sambar             │
│ Lunch               about 650│
│  Rice 1 katori, dal, curd    │
│ Snack                        │
│  + Add                       │
│ Dinner                       │
│  ↻ Same as yesterday         │
│                              │
│ Water  4 glasses       [+1]  │
│ ┌──────────────────────────┐ │
│ │        + Add food        │ │
│ └──────────────────────────┘ │
│ Train   Eat   Progress   Set │
└──────────────────────────────┘
```

### Add food (bottom sheet)

```
┌──────────────────────────────┐
│ Dinner                    ✕  │
│ [ Search food…             ] │
│ [Scan]  [Photo]  [Quick note]│
│ Recent                       │
│  Roti              [+]       │
│  Dal tadka         [+]       │
│  Curd              [+]       │
│ Saved meals                  │
│  Weekday dinner    [+]       │
└──────────────────────────────┘
```

Portion step, only when tapping a name instead of [+]:

```
│ Dal tadka                    │
│ [small]  [medium]  [large]   │
│ katori  [−]  1  [+]          │
│ Close enough is fine.        │
│ [          Add             ] │
```

- **Taps:** repeat meal = 1. Recent food = 2 (Add food, [+]).
- **[+]** uses the last portion, with Undo.
- **Scan is free.** Photo results are suggestions the user confirms.
- **Calm mode:** no totals, ranges or protein. Entries are names only. Water stays.
- **No red or green, no "remaining" figure.**

| State | What shows |
|---|---|
| Empty day | "No meals yet today. Add one when you like." |
| No search result | "No match. Add it yourself" |
| Offline | Recent and saved foods work; search says "Needs a connection" |
| Camera denied | "Camera is off. Search instead" |
| Photo not recognised | "Couldn't tell what this is. Search or add a note" |
| Past day with gaps | Shows entries only; no "missed" marks |

---

## 4. Progress

```
┌──────────────────────────────┐
│ Progress                     │
│ [4 weeks]  3 months   1 year │
│                              │
│ Workouts per week            │
│  ▂ ▆ ▆ ▄     goal line: 3    │
│ "3, 4, 4, 2 sessions."       │
│                              │
│ Strength                     │
│  Bench press   35 → 40 kg  > │
│  Squat         50 → 55 kg  > │
│                              │
│ Body weight (optional)       │
│  Trend line, no daily dots   │
│                      + Log   │
│ How workouts felt            │
│                              │
│ Train   Eat   Progress   Set │
└──────────────────────────────┘
```

- Every chart has a one-line text summary and a "View as table" option.
- Body weight is off until the user turns it on. Trend only, no daily up/down arrows.
- A week below goal is shown plainly, with no warning color.
- **Calm mode:** weight and food charts hidden.

| State | What shows |
|---|---|
| No data | "Your trends appear after a few workouts." |
| Under 2 weeks | Plain list, no trend line |
| Long break | Chart shows the gap; "Welcome back." |
| Load error | "Couldn't load charts. Your logs are safe. Retry" |

---

## 5. Settings

```
┌──────────────────────────────┐
│ Settings                     │
│ Calm mode              ( ○ ) │
│   Hide calories and weight   │
│                              │
│ Goals                        │
│  Workouts per week    [−]3[+]│
│  Food guidance           >   │
│ Training                     │
│  Units               kg / lb │
│  Rest timer           90 s > │
│  Hand            right / left│
│ Display                      │
│  Theme   system / light/dark │
│  Reduce motion        system │
│ Reminders                off │
│ Your data                    │
│  Export (CSV)            >   │
│  Delete everything       >   │
│ Food tracking feeling hard?> │
│ About · Privacy          >   │
│ Train   Eat   Progress   Set │
└──────────────────────────────┘
```

- Changes apply at once; no Save button.
- Calm mode is first, so it is 2 taps from anywhere.
- **Delete everything** is the one place with a confirm step, in `danger`, with export offered first.
- **Export error:** "Couldn't create the file. Try again."

---

## Setup (first run, not a tab)
Three skippable steps: units, workouts per week, "Show food numbers?" (No turns on calm mode). No account needed to start logging.

## To decide
- Platform (Android, iOS, web).
- Whether Settings stays a tab or moves behind a profile icon.
- Whether protein shows by default.
- Food database and animation source.
