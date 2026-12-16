# S1 learning rules (planner, on device, rules not ML)
Code: `flutter/lib/domain/planner/learning.dart` (`learn(PlannerInput)`). Tests: `flutter/test/planner_learning_test.dart`.
All thresholds live in `constants.dart` and are `[unverified default]`: the app's own choices, not research.
Nothing leaves the device (D20). A "session" is a day with at least one working set (warm-ups ignored).

**Gate.** Fewer than 5 sessions (`learnMinSessions`): `learn()` returns an empty `Suggestions`, no notes.

| Rule | Trigger N | Effect | Test |
|------|-----------|--------|------|
| a. Preferred weekday | The same weekday has a session in 3 of the last 4 weeks (this week and 3 before). Most weeks wins, ties go to the earlier weekday. | `preferredWeekday`. `planWeek` swaps its nearest chosen day for that weekday when it is open and keeps days 2 apart, and puts the first group there. A suggestion only. | "same weekday in 3 of the last 4 weeks", "only 2 of the last 4", "the planner uses that weekday" |
| b. Session length | Median of the last 5 session lengths (saved workout length, else first to last set plus 2 min) is at least 25% under the cap. | `suggestedCapMinutes` = median x 1.1 rounded up to 5 (not under 15, not over the cap). `planWeek` plans to it. | "median 30 min...", "median 50 min: no suggestion", "saved workout lengths", "exactly 25%" |
| c. Skipped exercise | An exercise was in the plan on 3 trained days in a row (days before today, days you trained) and was not logged on any of them. | `dropped`, with a `replacements` entry (next best exercise for its muscle). `closeTheGap` leaves it out. | rule c group (4 tests, incl. a log in between and untrained days) |
| d. Repeated difficulty | The last 3 sessions of one exercise: every rated set Easy => `heavier`; at least half the rated sets Hard or Failed in each => `hold`. | A note only. `nextTarget` already adds weight; this does not change it. | rule d group (4 tests) |
| e. Lagging muscle | A group is under 60% of its target in each of the 2 weeks before this one, and each of those weeks had at least 2 sessions (a quiet week is rest, not a lag). | `boosted`: the group goes first in this week's order. | rule e group (4 tests) |

Wording is calm: no "missed", "behind", "lazy", "fail", "penalty" (tested on every note).
