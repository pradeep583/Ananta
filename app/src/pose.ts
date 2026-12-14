// Side-view kinematics for the form figures. All coordinates are in a 320 x 230 stage.
export const STAGE = { w: 320, h: 230 }
export const CYCLE_SECONDS = 3.6

export type Placed = { x: number; y: number; r: number }

const rad = (deg: number) => (deg * Math.PI) / 180
const deg = (r: number) => (r * 180) / Math.PI
const along = (from: { x: number; y: number }, length: number, angle: number) => ({
  x: from.x + length * Math.cos(rad(angle)),
  y: from.y + length * Math.sin(rad(angle)),
})
const ease = (t: number) => (1 - Math.cos(Math.PI * t)) / 2

/** 0 = start position, 1 = bottom. Lower, pause, drive up, stand. First and last values match. */
export function depthAt(t: number): number {
  if (t < 0.42) return ease(t / 0.42)
  if (t < 0.52) return 1
  if (t < 0.85) return 1 - ease((t - 0.52) / 0.33)
  return 0
}

/** How hard the working muscles are shown: full on the way up, softer elsewhere. */
export function effortAt(t: number): number {
  if (t < 0.42) return 0.7 + 0.15 * ease(t / 0.42)
  if (t < 0.52) return 0.85 + 0.15 * ((t - 0.42) / 0.1)
  if (t < 0.85) return 1
  return 1 - 0.3 * ease((t - 0.85) / 0.15)
}

// bar: where the plate sits on the back, in torso coordinates. barX: it travels straight up and down.
export const SQUAT = { ankle: { x: 150, y: 204 }, shank: 52, thigh: 54, torso: 62, bar: { along: 58, back: 9 }, barX: 154 }

export function squat(d: number): { shank: Placed; thigh: Placed; torso: Placed } {
  const shankR = -90 + 32 * d
  const thighR = -90 - 95 * d
  const knee = along(SQUAT.ankle, SQUAT.shank, shankR)
  const hip = along(knee, SQUAT.thigh, thighR)
  // Lean the torso exactly far enough to keep the bar over the middle of the foot.
  const { along: up, back } = SQUAT.bar
  const lean = Math.atan2(back, up) + Math.asin((SQUAT.barX - hip.x) / Math.hypot(up, back))
  const torsoR = -90 + deg(lean)
  return {
    shank: { ...SQUAT.ankle, r: shankR },
    thigh: { ...knee, r: thighR },
    torso: { ...hip, r: torsoR },
  }
}

export const BENCH = { shoulder: { x: 112, y: 150 }, upper: 36, fore: 34 }

export function bench(d: number): { upper: Placed; fore: Placed; plate: Placed } {
  const s = BENCH.shoulder
  const hand = { x: s.x - 2 + 28 * d, y: s.y - 69 + 51 * d }
  const dx = hand.x - s.x
  const dy = hand.y - s.y
  const dist = Math.min(Math.hypot(dx, dy), BENCH.upper + BENCH.fore - 0.01)
  const spread = Math.acos((BENCH.upper ** 2 + dist ** 2 - BENCH.fore ** 2) / (2 * BENCH.upper * dist))
  const upperR = deg(Math.atan2(dy, dx) + spread)
  const elbow = along(s, BENCH.upper, upperR)
  const foreR = deg(Math.atan2(hand.y - elbow.y, hand.x - elbow.x))
  return {
    upper: { ...s, r: upperR },
    fore: { ...elbow, r: foreR },
    plate: { ...hand, r: 0 },
  }
}

const n = (v: number) => Math.round(v * 100) / 100
const cq = (units: number) => `${n((units / STAGE.w) * 100)}cqw`
export const transformOf = (p: Placed) => `translate(${cq(p.x)},${cq(p.y)}) rotate(${n(p.r)}deg)`

const SAMPLES = 30
const times = Array.from({ length: SAMPLES + 1 }, (_, i) => i / SAMPLES)

export function transformKeyframes(name: string, place: (depth: number) => Placed): string {
  const frames = times.map(t => `${n(t * 100)}%{transform:${transformOf(place(depthAt(t)))}}`)
  return `@keyframes ${name}{${frames.join('')}}`
}

export function opacityKeyframes(name: string): string {
  const frames = times.map(t => `${n(t * 100)}%{opacity:${n(effortAt(t))}}`)
  return `@keyframes ${name}{${frames.join('')}}`
}
