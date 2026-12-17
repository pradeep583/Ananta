import { useEffect, useState } from 'react'
import { EXERCISES } from './exercises.ts'
import { CYCLE_SECONDS } from './pose.ts'
import { FormFigure, FormStyles } from './FormFigure.tsx'
import { MuscleMap } from './MuscleMap.tsx'
import { Logger, type Notice } from './Logger.tsx'
import { useSets } from './useSets.ts'
import { lastSet, lastTime, todaysSets, type ExerciseId, type SetEntry } from './store.ts'
import { Bin, Pause, Play } from './icons.tsx'

const CHOICE_KEY = 'ananta.exercise'
const dayName = (at: number) => new Intl.DateTimeFormat('en-IN', { weekday: 'short', day: 'numeric', month: 'short' }).format(at)

export default function App() {
  const [ex, setEx] = useState<ExerciseId>('squat')
  const [paused, setPaused] = useState(false)
  const [slow, setSlow] = useState(false)
  const [forceMotion, setForceMotion] = useState(false)
  const [notice, setNotice] = useState<Notice>(null)
  const [now, setNow] = useState(0)
  const { sets, loaded, problem, add, remove } = useSets()
  const exercise = EXERCISES[ex]

  useEffect(() => {
    try { if (localStorage.getItem(CHOICE_KEY) === 'bench') setEx('bench') } catch { /* storage blocked */ }
    // "Today" moves on if the app is left open past midnight.
    const tick = () => setNow(Date.now())
    tick()
    document.addEventListener('visibilitychange', tick)
    return () => document.removeEventListener('visibilitychange', tick)
  }, [])

  function choose(next: ExerciseId) {
    setEx(next)
    setNotice(null)
    try { localStorage.setItem(CHOICE_KEY, next) } catch { /* storage blocked */ }
  }

  const clock = Math.max(now, sets.at(-1)?.at ?? 0)
  const today = loaded ? todaysSets(sets, ex, clock) : []
  const previous = loaded ? lastTime(sets, ex, clock) : undefined
  const latest = lastSet(sets, ex)

  function addSet({ kg, reps }: { kg: number; reps: number }) {
    const at = Date.now()
    const entry: SetEntry = { id: `${at.toString(36)}-${Math.random().toString(36).slice(2, 7)}`, ex, kg, reps, at }
    add(entry)
    setNow(at)
    setNotice({ text: `Set ${today.length + 1} saved`, undo: () => { remove(entry.id); setNotice(null) } })
  }

  function deleteSet(entry: SetEntry, position: number) {
    remove(entry.id)
    setNotice({ text: `Set ${position} deleted`, undo: () => { add(entry); setNotice(null) } })
  }

  const play = { animationDuration: `${CYCLE_SECONDS * (slow ? 2 : 1)}s`, animationPlayState: paused ? 'paused' : 'running' }

  return (
    <main className={forceMotion ? 'screen force-motion' : 'screen'}>
      <div className="content">
        <header>
          <div className="switch" role="group" aria-label="Exercise">
            {(Object.keys(EXERCISES) as ExerciseId[]).map(id => (
              <button key={id} type="button" aria-pressed={id === ex} onClick={() => choose(id)}>
                {EXERCISES[id].name}
              </button>
            ))}
          </div>
          {/* The switch already shows the name, so the heading is for screen readers. */}
          <h1 className="sr-only">{exercise.name}</h1>
          <p className="muted small equipment">{exercise.equipment}</p>
        </header>

        {problem === 'unsaved' && (
          <p className="warning" role="alert">This phone isn't saving data. Sets stay on screen but are lost if you close the app.</p>
        )}
        {problem === 'unreadable' && (
          <p className="warning" role="alert">Some saved sets couldn't be read. A copy was kept on this phone.</p>
        )}

        <div key={ex} className="animated" style={{ '--duration': play.animationDuration, '--play': play.animationPlayState } as React.CSSProperties}>
          <FormStyles ex={ex} />

          <div className="motion">
            <FormFigure ex={ex} label={exercise.movement} />
          </div>
          <div className="stills">
            <figure>
              <FormFigure ex={ex} still depth={0} label={`Start position. ${exercise.movement}`} />
              <figcaption>Start</figcaption>
            </figure>
            <figure>
              <FormFigure ex={ex} still depth={1} label="Bottom position." />
              <figcaption>Bottom</figcaption>
            </figure>
          </div>

          <div className="controls">
            <button type="button" className="control when-moving" onClick={() => setPaused(p => !p)}>
              {paused ? <Play /> : <Pause />}
              {paused ? 'Play' : 'Pause'}
            </button>
            <button type="button" className="control when-moving" aria-pressed={slow} onClick={() => setSlow(s => !s)}>
              Half speed
            </button>
            <button type="button" className="control when-reduced" onClick={() => setForceMotion(f => !f)}>
              {forceMotion ? <Pause /> : <Play />}
              {forceMotion ? 'Show still positions' : 'Play animation'}
            </button>
          </div>

          <section aria-labelledby="cues-title">
            <h2 id="cues-title">How to do it</h2>
            <ol className="cues">
              {exercise.cues.map(cue => <li key={cue}>{cue}</li>)}
            </ol>
            <p className="muted small">These cues have not been checked by a coach yet.</p>
          </section>

          <MuscleMap primary={exercise.primary} secondary={exercise.secondary} />
        </div>

        <section aria-labelledby="sets-title">
          <h2 id="sets-title">Today's sets</h2>
          {previous && (
            <p className="muted">Last time, {dayName(previous.at)}: {previous.kg} kg × {previous.reps}</p>
          )}
          {loaded && today.length === 0 && (
            <p className="empty">No sets yet today. Set the weight and reps below, then add your first.</p>
          )}
          {today.length > 0 && (
            <ol className="sets">
              {today.map((s, i) => (
                <li key={s.id}>
                  <span className="set-no">Set {i + 1}</span>
                  <span className="set-value">{s.kg} <small>kg</small> × {s.reps}</span>
                  <button type="button" className="square plain" aria-label={`Delete set ${i + 1}, ${s.kg} kilograms, ${s.reps} reps`} onClick={() => deleteSet(s, i + 1)}>
                    <Bin />
                  </button>
                </li>
              ))}
            </ol>
          )}
        </section>
      </div>

      <Logger
        prefill={latest ?? exercise.start}
        prefillKey={`${ex}-${loaded}`}
        ready={loaded}
        notice={notice}
        onAdd={addSet}
      />
    </main>
  )
}
