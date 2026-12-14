// Sets are kept on this device only, in localStorage.
export type ExerciseId = 'squat' | 'bench'
export type SetEntry = { id: string; ex: ExerciseId; kg: number; reps: number; at: number }

export const KEY = 'akhada.sets.v1'
export const BACKUP_KEY = 'akhada.sets.backup'
export const LIMITS = { kg: { min: 0, max: 500, step: 2.5 }, reps: { min: 1, max: 100, step: 1 } } as const

type Store = Pick<Storage, 'getItem' | 'setItem'>

function isEntry(value: unknown): value is SetEntry {
  const e = value as SetEntry
  return !!e && typeof e.id === 'string' && (e.ex === 'squat' || e.ex === 'bench') &&
    Number.isFinite(e.kg) && Number.isInteger(e.reps) && Number.isFinite(e.at)
}

/** Reads saved sets. Anything unreadable is copied aside before it can be overwritten. */
export function loadSets(storage: Store): { sets: SetEntry[]; unreadable: boolean } {
  const raw = storage.getItem(KEY)
  if (raw === null) return { sets: [], unreadable: false }
  try {
    const data = JSON.parse(raw) as { sets?: unknown }
    if (!Array.isArray(data.sets)) throw new Error('no sets array')
    const sets = data.sets.filter(isEntry)
    if (sets.length !== data.sets.length) storage.setItem(BACKUP_KEY, raw)
    return { sets, unreadable: sets.length !== data.sets.length }
  } catch {
    storage.setItem(BACKUP_KEY, raw)
    return { sets: [], unreadable: true }
  }
}

export function saveSets(storage: Store, sets: SetEntry[]): boolean {
  try {
    storage.setItem(KEY, JSON.stringify({ sets }))
    return true
  } catch {
    return false
  }
}

/** Returns a usable number, or null when the typed text is not a valid weight or rep count. */
export function parseValue(text: string, kind: 'kg' | 'reps'): number | null {
  const clean = text.trim().replace(',', '.')
  if (!/^\d+(\.\d+)?$|^\.\d+$/.test(clean)) return null
  const n = Number(clean)
  const { min, max } = LIMITS[kind]
  if (n < min || n > max) return null
  if (kind === 'reps') return Number.isInteger(n) ? n : null
  return Math.round(n * 100) / 100
}

export function stepValue(text: string, kind: 'kg' | 'reps', direction: 1 | -1, fallback: number): number {
  const { min, max, step } = LIMITS[kind]
  const current = parseValue(text, kind) ?? fallback
  return Math.min(max, Math.max(min, Math.round((current + direction * step) * 100) / 100))
}

export const sameDay = (a: number, b: number) => new Date(a).toDateString() === new Date(b).toDateString()

export const todaysSets = (sets: SetEntry[], ex: ExerciseId, now: number) =>
  sets.filter(s => s.ex === ex && sameDay(s.at, now)).sort((a, b) => a.at - b.at)

export const lastSet = (sets: SetEntry[], ex: ExerciseId): SetEntry | undefined =>
  sets.filter(s => s.ex === ex).sort((a, b) => a.at - b.at).at(-1)

/** The final set of the most recent earlier day, for "Last time". */
export const lastTime = (sets: SetEntry[], ex: ExerciseId, now: number): SetEntry | undefined =>
  lastSet(sets.filter(s => !sameDay(s.at, now) && s.at < now), ex)
