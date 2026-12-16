# R4 notes (Content)

## Needs a coach's review before release
- lib/content/muscle_guides.dart: all 21 lines (howToTrain, mistake, feelIt for seven groups).
- lib/domain/exercises.dart: every `cues` entry (now 8 words or fewer) and every `movement` line (14 or fewer; the leading "Side view." was dropped, the exercise screen strips it only if present).

## Library
- `exercisesFor` and `groupsOf` are in lib/domain/library.dart. Helping muscles do not qualify.
- All 63 exercises have at least one group (tested), so none is left out.
