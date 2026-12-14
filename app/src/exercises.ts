import type { ExerciseId } from './store.ts'

export type Muscle = 'chest' | 'frontDelts' | 'triceps' | 'quads' | 'adductors' | 'glutes' | 'hamstrings' | 'lowerBack'

export const MUSCLE_NAMES: Record<Muscle, string> = {
  chest: 'Chest',
  frontDelts: 'Front shoulders',
  triceps: 'Triceps',
  quads: 'Quadriceps',
  adductors: 'Inner thighs',
  glutes: 'Glutes',
  hamstrings: 'Hamstrings',
  lowerBack: 'Lower back',
}

export type Exercise = {
  id: ExerciseId
  name: string
  equipment: string
  movement: string
  cues: string[]
  primary: Muscle[]
  secondary: Muscle[]
  start: { kg: number; reps: number }
}

// Cue text has not yet been reviewed by a qualified coach. The screen says so.
export const EXERCISES: Record<ExerciseId, Exercise> = {
  squat: {
    id: 'squat',
    name: 'Squat',
    equipment: 'Barbell and rack',
    movement: 'Side view. With a bar across the upper back, the lifter sits down until the hips are just below the knees, then stands up.',
    cues: [
      'Feet about shoulder width, whole foot on the floor.',
      'Sit down between your hips, knees following your toes.',
      'Stand up with hips and chest rising together.',
    ],
    primary: ['quads', 'glutes'],
    secondary: ['adductors', 'hamstrings', 'lowerBack'],
    start: { kg: 20, reps: 8 },
  },
  bench: {
    id: 'bench',
    name: 'Bench press',
    equipment: 'Barbell, bench and rack',
    movement: 'Side view. Lying on a bench, the lifter lowers the bar to the middle of the chest, then presses it back up.',
    cues: [
      'Feet planted, shoulder blades pulled back and down.',
      'Lower the bar to mid-chest, forearms upright.',
      'Press up until your arms are straight. Use safety bars or a spotter.',
    ],
    primary: ['chest'],
    secondary: ['frontDelts', 'triceps'],
    start: { kg: 20, reps: 8 },
  },
}
