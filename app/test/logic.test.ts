import { test } from 'node:test'
import assert from 'node:assert/strict'
import { BACKUP_KEY, KEY, lastSet, lastTime, loadSets, parseValue, saveSets, stepValue, todaysSets, type SetEntry } from '../src/store.ts'
import { BENCH, SQUAT, bench, depthAt, effortAt, squat } from '../src/pose.ts'

const memory = (initial: Record<string, string> = {}) => {
  const data = { ...initial }
  return { data, getItem: (k: string) => data[k] ?? null, setItem: (k: string, v: string) => { data[k] = v } }
}
const day = (d: number, h = 10) => new Date(2026, 11, d, h).getTime()
const set = (id: string, at: number, extra: Partial<SetEntry> = {}): SetEntry => ({ id, ex: 'squat', kg: 40, reps: 8, at, ...extra })

test('saved sets survive a round trip', () => {
  const s = memory()
  assert.equal(saveSets(s, [set('a', day(14))]), true)
  assert.deepEqual(loadSets(s), { sets: [set('a', day(14))], unreadable: false })
})

test('unreadable data is backed up, not silently replaced', () => {
  const s = memory({ [KEY]: '{oops' })
  assert.deepEqual(loadSets(s), { sets: [], unreadable: true })
  assert.equal(s.data[BACKUP_KEY], '{oops')
  const partly = memory({ [KEY]: JSON.stringify({ sets: [set('a', day(14)), { id: 'bad' }] }) })
  assert.equal(loadSets(partly).sets.length, 1)
  assert.match(partly.data[BACKUP_KEY], /bad/)
})

test('a full or blocked store reports failure', () => {
  assert.equal(saveSets({ getItem: () => null, setItem: () => { throw new Error('quota') } }, []), false)
})

test('only real weights and whole reps are accepted', () => {
  assert.equal(parseValue('42,5', 'kg'), 42.5)
  assert.equal(parseValue('0', 'kg'), 0)
  for (const bad of ['', '-5', 'abc', '501', '1e3']) assert.equal(parseValue(bad, 'kg'), null, bad)
  for (const bad of ['0', '2.5', '101']) assert.equal(parseValue(bad, 'reps'), null, bad)
  assert.equal(stepValue('1', 'kg', -1, 20), 0)
  assert.equal(stepValue('oops', 'kg', 1, 20), 22.5)
})

test('today, last time and latest set', () => {
  const all = [set('old', day(10), { kg: 35 }), set('t2', day(14, 11)), set('t1', day(14, 9)), set('bench', day(14), { ex: 'bench' })]
  assert.deepEqual(todaysSets(all, 'squat', day(14, 12)).map(s => s.id), ['t1', 't2'])
  assert.equal(lastTime(all, 'squat', day(14, 12))?.id, 'old')
  assert.equal(lastSet(all, 'squat')?.id, 't2')
})

test('the loop starts and ends in the same pose', () => {
  assert.equal(depthAt(0), 0)
  assert.equal(depthAt(1), 0)
  assert.equal(depthAt(0.47), 1)
  assert.ok(Math.abs(effortAt(0) - effortAt(1)) < 1e-9)
})

test('squat: hips drop below the knee and the bar stays over the foot', () => {
  for (let i = 0; i <= 20; i++) {
    const p = squat(i / 20)
    const t = (p.torso.r * Math.PI) / 180
    const barX = p.torso.x + SQUAT.bar.along * Math.cos(t) + SQUAT.bar.back * Math.sin(t)
    assert.ok(Math.abs(barX - SQUAT.barX) < 0.01, `bar at ${barX}`)
  }
  assert.ok(squat(1).torso.y > squat(1).thigh.y, 'hip below knee')
})

test('bench: arm segments stay joined and the bar stops above the chest', () => {
  for (let i = 0; i <= 20; i++) {
    const p = bench(i / 20)
    const u = (p.upper.r * Math.PI) / 180
    assert.ok(Math.hypot(p.upper.x + BENCH.upper * Math.cos(u) - p.fore.x, p.upper.y + BENCH.upper * Math.sin(u) - p.fore.y) < 0.01)
    const f = (p.fore.r * Math.PI) / 180
    assert.ok(Math.hypot(p.fore.x + BENCH.fore * Math.cos(f) - p.plate.x, p.fore.y + BENCH.fore * Math.sin(f) - p.plate.y) < 0.1)
    assert.ok(p.plate.y <= BENCH.shoulder.y - 17)
  }
})
