// Original figure art. Each moving body part is its own HTML layer, so the browser can
// animate it with transform and opacity on the compositor, without repainting the drawing.
import type { CSSProperties, ReactNode } from 'react'
import type { ExerciseId } from './store.ts'
import { limb } from './body.ts'
import { SQUAT, STAGE, bench, opacityKeyframes, squat, transformKeyframes, transformOf, type Placed } from './pose.ts'

const cq = (units: number) => `${(units / STAGE.w) * 100}cqw`

/** A drawing placed around a joint at (0,0). */
function Art({ box, children }: { box: [number, number, number, number]; children: ReactNode }) {
  const [x, y, w, h] = box
  return (
    <svg viewBox={box.join(' ')} style={{ left: cq(x), top: cq(y), width: cq(w), height: cq(h) }}>
      {children}
    </svg>
  )
}

const Base = ({ children }: { children: ReactNode }) => (
  <svg className="fig-base" viewBox={`0 0 ${STAGE.w} ${STAGE.h}`}>{children}</svg>
)

// Shapes are drawn along +x from a joint; for upright parts +y is the front of the body.
// Skin is a mid tone and clothing is ink, so overlapping parts stay readable without outlines.
const skin = (d: string) => <path d={d} className="skin" />
const cloth = (d: string) => <path d={d} className="cloth" />
const seam = (d: string) => <path d={d} className="seam" />

const plate = (cx: number, cy: number) => (
  <g>
    <circle cx={cx} cy={cy} r={17} className="plate" />
    <circle cx={cx} cy={cy} r={3} className="hub" />
  </g>
)

// Side view of the leg: calf behind, thigh muscle in front. Matching radii at knee and hip.
const SHANK = 'M0 -4 C10 -4.5 18 -6 28 -9.5 C38 -11.5 46 -8 52 -7 A7 7 0 0 1 52 7 C40 7 26 5.5 14 4.5 C8 4 4 4 0 4 A4 4 0 0 1 0 -4Z'
const THIGH = 'M0 -7 C10 -6.5 20 -9 34 -10.5 C44 -11.5 50 -11 54 -11 A11 11 0 0 1 54 11 C44 12.5 34 13 22 11 C12 9 6 7.5 0 7 A7 7 0 0 1 0 -7Z'
const SHORTS_LEG = 'M13 -8.6 C24 -10 40 -12.4 54 -12 A12 12 0 0 1 54 12 C44 13.5 28 14 14 10.4Z'
const TORSO = 'M0 -11 C5 -15 11 -12 18 -8.5 C28 -9 42 -14 52 -13 C62 -12 68 -6 67 0 C66 6 61 8 55 10 C47 14 39 13 30 9 C22 7.5 12 9 0 11 A11 11 0 0 1 0 -11Z'
// Head in profile, facing +y, with the crown towards +x.
const HEAD = 'M72 1 C71 6 71 11 74 12.5 L77 13 L78.5 16.5 L81.5 14 C86 15 91 11 91 5 C91.5 -2 86 -6 80 -5.5 C75 -5 73 -2 72 1Z'
const HAIR = 'M85 14 C91 12.5 93.5 6 91 0 C88 -6 80 -8.5 75.5 -4 C73.5 -1.5 75 0 78 -0.5 C83 0.5 85.5 6 85 14Z'

type PartProps = { name: string; at: Placed; still: boolean; children: ReactNode }

function Part({ name, at, still, children }: PartProps) {
  const style: CSSProperties = still
    ? { transform: transformOf(at) }
    : { transform: transformOf(at), animationName: name }
  return <div className={still ? 'part' : 'part move'} style={style}>{children}</div>
}

function Muscle({ still, depth, children }: { still: boolean; depth: number; children: ReactNode }) {
  return (
    <div className={still ? 'muscle-layer' : 'muscle-layer glow'} style={still ? { opacity: depth > 0.5 ? 1 : 0.75 } : undefined}>
      {children}
    </div>
  )
}

function Squat({ depth, still }: { depth: number; still: boolean }) {
  const p = squat(depth)
  const { along: up, back } = SQUAT.bar
  const torso: [number, number, number, number] = [-16, -36, 112, 60]
  return (
    <>
      <Base>
        <line x1={60} y1={214} x2={260} y2={214} className="floor" />
        {cloth('M146 199 C142 204 140 212 145 213 L182 213 C186 209 180 207 172 205 C166 203 161 201 156 197Z')}
      </Base>
      <Part name="sq-shank" at={p.shank} still={still}>
        <Art box={[-8, -16, 70, 26]}>{skin(SHANK)}</Art>
      </Part>
      <Part name="sq-thigh" at={p.thigh} still={still}>
        <Art box={[-10, -18, 80, 36]}>
          {skin(THIGH)}
          {cloth(SHORTS_LEG)}
        </Art>
        <Muscle still={still} depth={depth}>
          <Art box={[-10, -18, 80, 36]}><path className="hot" d="M16 5 C26 13 42 13.5 53 8 C40 3 27 2 16 5Z" /></Art>
        </Muscle>
      </Part>
      <Part name="sq-torso" at={p.torso} still={still}>
        <Art box={torso}>
          {skin(limb(59, 0, 6.5, 76, 4, 5.5))}
          {skin(HEAD)}
          {cloth(HAIR)}
          {cloth(TORSO)}
          {seam('M13 -10 L14 8.5')}
        </Art>
        <Muscle still={still} depth={depth}>
          <Art box={torso}><path className="hot" d="M-8 -5 C-9 -13 5 -15 13 -10 C10 -3 0 0 -8 -5Z" /></Art>
        </Muscle>
        <Art box={torso}>
          {skin(limb(54, 1, 7, 41, -12, 4.8))}
          {cloth(limb(54, 1, 7.6, 46, -7.5, 6.4))}
          <path d={limb(41, -12, 4.8, up - 1, -back - 1, 3.4)} className="skin lifted" />
          <circle cx={up - 1} cy={-back - 1} r={4.6} className="skin" />
          {plate(up, -back)}
        </Art>
      </Part>
    </>
  )
}

function Bench({ depth, still }: { depth: number; still: boolean }) {
  const p = bench(depth)
  return (
    <>
      <Base>
        <line x1={56} y1={214} x2={264} y2={214} className="floor" />
        <path d="M86 171 V213 M170 171 V213" className="bench-leg" />
        <rect x={72} y={163} width={112} height={8} rx={2} className="bench" />
        {skin(limb(178, 151, 10, 216, 135, 7))}
        {skin(limb(216, 135, 7, 224, 204, 4.5))}
        {cloth(limb(176, 151, 11.5, 201, 141, 9.5))}
        {cloth('M219 200 C217 207 218 213 222 213 L248 213 C251 208 242 207 236 204 C232 201 229 198 227 198Z')}
        {skin(limb(111, 150, 6.5, 95, 149, 5.5))}
        <g transform="translate(0 3)">
          {skin('M97 150 C98 143 97 139 93.5 137.5 L91.5 133.5 L88.5 136.5 C83 135 77 139 77 147 C77 155 84 158 90 157 C95 156 97 154 97 150Z')}
          {cloth('M84 136.5 C78 138 74.5 144 76.5 151 C78.5 157 86 160 92 156 C88 155 86 152 86 148 C86 143 86 139.5 84 136.5Z')}
        </g>
        {cloth('M104 151 C104 141 113 136 125 135 C135 135 142 141 151 144 C159 146 167 141 176 141 C185 141 189 148 188 153 C187 159 182 162 175 162 L116 162 C108 162 104 157 104 151Z')}
        {seam('M167 143 L166 160')}
      </Base>
      <Muscle still={still} depth={depth}>
        <Base><path className="hot" d="M113 142 C121 134 137 135 146 143 C136 148 122 149 113 142Z" /></Base>
      </Muscle>
      <Part name="bp-upper" at={p.upper} still={still}>
        <Art box={[-12, -12, 58, 24]}>
          {skin(limb(0, 0, 7.5, 36, 0, 5))}
          {cloth(limb(0, 0, 8.2, 14, 0, 7))}
        </Art>
        <Muscle still={still} depth={depth}>
          <Art box={[-12, -12, 58, 24]}><path className="hot" d="M13 3 C20 8 29 7 35 3 C28 2 20 2 13 3Z" /></Art>
        </Muscle>
      </Part>
      <Part name="bp-fore" at={p.fore} still={still}>
        <Art box={[-8, -10, 52, 20]}>
          {skin(limb(0, 0, 5, 34, 0, 3.4))}
          {seam('M7 -5.4 L30 -4.3 M7 5.4 L30 4.3')}
          <circle cx={34} cy={0} r={4.6} className="skin" />
        </Art>
      </Part>
      <Part name="bp-plate" at={p.plate} still={still}>
        <Art box={[-20, -20, 40, 40]}>{plate(0, 0)}</Art>
      </Part>
    </>
  )
}

const KEYFRAMES: Record<ExerciseId, string> = {
  squat:
    transformKeyframes('sq-shank', d => squat(d).shank) +
    transformKeyframes('sq-thigh', d => squat(d).thigh) +
    transformKeyframes('sq-torso', d => squat(d).torso) +
    opacityKeyframes('effort'),
  bench:
    transformKeyframes('bp-upper', d => bench(d).upper) +
    transformKeyframes('bp-fore', d => bench(d).fore) +
    transformKeyframes('bp-plate', d => bench(d).plate) +
    opacityKeyframes('effort'),
}

export function FormStyles({ ex }: { ex: ExerciseId }) {
  return <style>{KEYFRAMES[ex]}</style>
}

/** depth 0 = start, 1 = bottom. With still=false the parts loop. */
export function FormFigure({ ex, depth = 0, still = false, label }: { ex: ExerciseId; depth?: number; still?: boolean; label: string }) {
  const Figure = ex === 'squat' ? Squat : Bench
  return (
    <div className={`stage ${ex}`} role="img" aria-label={label}>
      <div className="stage-inner" aria-hidden="true">
        <Figure depth={depth} still={still} />
      </div>
    </div>
  )
}
