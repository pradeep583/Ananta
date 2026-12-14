// Path helpers for the form figures.
const n = (v: number) => Math.round(v * 100) / 100

/** A limb that narrows from one round joint to the next, so bent joints stay one smooth shape. */
export function limb(x1: number, y1: number, r1: number, x2: number, y2: number, r2: number): string {
  const towards = Math.atan2(y2 - y1, x2 - x1)
  const spread = Math.acos((r1 - r2) / Math.hypot(x2 - x1, y2 - y1))
  const at = (x: number, y: number, r: number, a: number) => `${n(x + r * Math.cos(a))} ${n(y + r * Math.sin(a))}`
  const wide = spread > Math.PI / 2
  return `M${at(x1, y1, r1, towards + spread)}L${at(x2, y2, r2, towards + spread)}` +
    `A${r2} ${r2} 0 ${wide ? 1 : 0} 0 ${at(x2, y2, r2, towards - spread)}` +
    `L${at(x1, y1, r1, towards - spread)}A${r1} ${r1} 0 ${wide ? 0 : 1} 0 ${at(x1, y1, r1, towards + spread)}Z`
}
