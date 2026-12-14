import { useEffect, useState } from 'react'
import { LIMITS, parseValue, stepValue, type SetEntry } from './store.ts'
import { Minus, Plus } from './icons.tsx'

type StepperProps = {
  kind: 'kg' | 'reps'
  label: string
  value: string
  fallback: number
  invalid: boolean
  onChange: (value: string) => void
}

function Stepper({ kind, label, value, fallback, invalid, onChange }: StepperProps) {
  const step = LIMITS[kind].step
  const unit = kind === 'kg' ? 'kilograms' : 'rep'
  return (
    <div className="stepper">
      <label htmlFor={`in-${kind}`}>{label}</label>
      <div className="stepper-row">
        <button type="button" className="square" aria-label={`Take off ${step} ${unit}`} onClick={() => onChange(String(stepValue(value, kind, -1, fallback)))}>
          <Minus />
        </button>
        <input
          id={`in-${kind}`}
          inputMode={kind === 'kg' ? 'decimal' : 'numeric'}
          autoComplete="off"
          enterKeyHint="done"
          value={value}
          aria-invalid={invalid}
          aria-describedby={invalid ? 'entry-error' : undefined}
          onFocus={e => e.target.select()}
          onChange={e => onChange(e.target.value)}
        />
        <button type="button" className="square" aria-label={`Add ${step} ${unit}`} onClick={() => onChange(String(stepValue(value, kind, 1, fallback)))}>
          <Plus />
        </button>
      </div>
    </div>
  )
}

export type Notice = { text: string; undo: () => void } | null

type LoggerProps = {
  prefill: { kg: number; reps: number }
  /** Changes when the fields should be filled again: another exercise, or data finished loading. */
  prefillKey: string
  ready: boolean
  notice: Notice
  onAdd: (values: Pick<SetEntry, 'kg' | 'reps'>) => void
}

export function Logger({ prefill, prefillKey, ready, notice, onAdd }: LoggerProps) {
  const [kg, setKg] = useState(String(prefill.kg))
  const [reps, setReps] = useState(String(prefill.reps))
  const [tried, setTried] = useState(false)

  useEffect(() => {
    setKg(String(prefill.kg))
    setReps(String(prefill.reps))
    setTried(false)
    // Only refill on a new exercise or first load, never over what someone is typing.
  }, [prefillKey])

  const kgValue = parseValue(kg, 'kg')
  const repsValue = parseValue(reps, 'reps')
  const valid = kgValue !== null && repsValue !== null

  return (
    <form
      className="dock"
      onSubmit={e => {
        e.preventDefault()
        setTried(true)
        if (kgValue !== null && repsValue !== null) onAdd({ kg: kgValue, reps: repsValue })
      }}
    >
      <div className="notice" role="status">
        {notice && (
          <>
            <span>{notice.text}</span>
            <button type="button" className="text-button" onClick={notice.undo}>Undo</button>
          </>
        )}
      </div>
      <div className="steppers">
        <Stepper kind="kg" label="Weight, kg" value={kg} fallback={prefill.kg} invalid={tried && kgValue === null} onChange={setKg} />
        <Stepper kind="reps" label="Reps" value={reps} fallback={prefill.reps} invalid={tried && repsValue === null} onChange={setReps} />
      </div>
      {tried && !valid && (
        <p className="error" id="entry-error" role="alert">
          {kgValue === null ? 'Enter a weight from 0 to 500 kg.' : 'Enter whole reps from 1 to 100.'}
        </p>
      )}
      <button type="submit" className="primary" disabled={!ready}>
        {valid ? `Add set · ${kgValue} kg × ${repsValue}` : 'Add set'}
      </button>
    </form>
  )
}
