// Original, simplified front and back views. Main muscles are solid, helping muscles striped,
// so the difference never depends on colour alone.
import type { ReactNode } from 'react'
import { MUSCLE_NAMES, type Muscle } from './exercises.ts'

const both = (node: ReactNode) => (
  <>
    {node}
    <g transform="translate(100 0) scale(-1 1)">{node}</g>
  </>
)

const SHAPES: Record<Muscle, { view: 'front' | 'back'; node: ReactNode }> = {
  chest: { view: 'front', node: both(<path d="M49 42 C40 39 33 43 33 50 C35 58 43 61 49 57 Z" />) },
  frontDelts: { view: 'front', node: both(<path d="M33 37 C27 38 24 44 24 51 C28 51 33 46 36 40 Z" />) },
  quads: { view: 'front', node: both(<path d="M37 108 C33 124 35 144 39 154 C44 152 46 134 45 112 Z" />) },
  adductors: { view: 'front', node: both(<path d="M46.500 112 L49.500 112 C49 124 48 134 46 140 Z" />) },
  triceps: { view: 'back', node: both(<path d="M26 48 C21 56 19 68 20 76 C25 72 29 62 30 50 Z" />) },
  lowerBack: { view: 'back', node: both(<path d="M49 72 C44 74 42 84 43 94 L49 96 Z" />) },
  glutes: { view: 'back', node: both(<path d="M49 99 C41 97 35 102 36 111 C38 118 45 119 49 115 Z" />) },
  hamstrings: { view: 'back', node: both(<path d="M37 121 C35 134 37 148 40 156 C45 152 47 136 47 121 Z" />) },
}

function Body() {
  return (
    <g className="body">
      <circle cx={50} cy={17} r={11} />
      <path d="M45 26 H55 V34 L70 38 C73 50 66 66 62 84 L65 108 H35 L38 84 C34 66 27 50 30 38 L45 34 Z" />
      {both(
        <>
          <path className="arm" d="M30 43 L23 76 L17 112" />
          <path className="leg" d="M42 108 L42 156 L41 198" />
        </>,
      )}
    </g>
  )
}

function View({ view, primary, secondary }: { view: 'front' | 'back'; primary: Muscle[]; secondary: Muscle[] }) {
  const all = (Object.keys(SHAPES) as Muscle[]).filter(m => SHAPES[m].view === view)
  const pattern = `stripes-${view}`
  return (
    <figure>
      <div className="map">
        <svg viewBox="0 0 100 206" aria-hidden="true">
          <defs>
            <pattern id={pattern} width="4" height="4" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">
              <line x1="1" y1="0" x2="1" y2="4" className="stripe" />
            </pattern>
          </defs>
          <Body />
          {view === 'back' && <path className="spine" d="M50 34 V96" />}
          {all.filter(m => secondary.includes(m)).map(m => (
            <g key={m} className="helping" fill={`url(#${pattern})`}>{SHAPES[m].node}</g>
          ))}
        </svg>
        <svg viewBox="0 0 100 206" aria-hidden="true" className="map-hot glow">
          {all.filter(m => primary.includes(m)).map(m => <g key={m} className="hot">{SHAPES[m].node}</g>)}
        </svg>
      </div>
      <figcaption>{view === 'front' ? 'Front' : 'Back'}</figcaption>
    </figure>
  )
}

export function MuscleMap({ primary, secondary }: { primary: Muscle[]; secondary: Muscle[] }) {
  const names = (list: Muscle[]) => list.map(m => MUSCLE_NAMES[m]).join(', ')
  return (
    <section aria-labelledby="muscles-title">
      <h2 id="muscles-title">Muscles worked</h2>
      <div className="maps">
        <View view="front" primary={primary} secondary={secondary} />
        <View view="back" primary={primary} secondary={secondary} />
      </div>
      <dl className="legend">
        <div>
          <dt><span className="swatch solid" />Main</dt>
          <dd>{names(primary)}</dd>
        </div>
        <div>
          <dt><span className="swatch striped" />Helping</dt>
          <dd>{names(secondary)}</dd>
        </div>
      </dl>
    </section>
  )
}
