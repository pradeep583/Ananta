// Transfer sizes against the budget, and frame/paint/layout counts while the figure loops.
import { readFileSync, readdirSync, statSync } from 'node:fs'
import { gzipSync } from 'node:zlib'
import { openChrome, sleep, startServer } from './cdp.mjs'

const gz = file => gzipSync(readFileSync(file), { level: 9 }).length
const files = dir => readdirSync(dir, { withFileTypes: true }).flatMap(e => e.isDirectory() ? files(`${dir}/${e.name}`) : [`${dir}/${e.name}`])
let total = 0
for (const f of files('dist')) {
  if (f.endsWith('.txt')) continue
  const size = f.endsWith('.woff2') ? statSync(f).size : gz(f)
  total += size
  console.log(f.padEnd(44), (size / 1000).toFixed(1), 'KB')
}
console.log('first load total'.padEnd(44), (total / 1000).toFixed(1), 'KB')

const server = await startServer('dist', 4613)
const chrome = await openChrome()
let events = []
chrome.on(m => { if (m.method === 'Tracing.dataCollected') events.push(...m.params.value) })
let traceDone
chrome.on(m => { if (m.method === 'Tracing.tracingComplete') traceDone?.() })
await chrome.send('Page.enable'); await chrome.send('Performance.enable')
await chrome.send('Emulation.setDeviceMetricsOverride', { width: 360, height: 740, deviceScaleFactor: 2, mobile: true })

const metric = async () => Object.fromEntries((await chrome.send('Performance.getMetrics')).metrics.map(m => [m.name, m.value]))

for (const ex of ['squat', 'bench']) {
  for (const cpu of [1, 4, 9]) {
    await chrome.send('Emulation.setCPUThrottlingRate', { rate: 1 })
    await chrome.send('Page.navigate', { url: 'http://127.0.0.1:4613/' }); await sleep(600)
    await chrome.evaluate(`localStorage.setItem('ananta.exercise', '${ex}')`)
    await chrome.send('Page.navigate', { url: 'http://127.0.0.1:4613/' }); await sleep(1500)
    await chrome.send('Emulation.setCPUThrottlingRate', { rate: cpu })
    await sleep(500)
    events = []
    const before = await metric()
    await chrome.send('Tracing.start', { traceConfig: { includedCategories: ['devtools.timeline', 'disabled-by-default-devtools.timeline', 'disabled-by-default-devtools.timeline.frame'] } })
    await sleep(7200)
    const done = new Promise(r => { traceDone = r })
    await chrome.send('Tracing.end'); await done
    const after = await metric()
    const named = n => events.filter(e => e.name === n)
    const draws = named('DrawFrame').map(e => e.ts).sort((a, b) => a - b)
    const gaps = draws.slice(1).map((t, i) => (t - draws[i]) / 1000)
    const span = (draws.at(-1) - draws[0]) / 1e6
    console.log(ex, `cpu ${cpu}x`, JSON.stringify({
      fps: +((draws.length - 1) / span).toFixed(1),
      longFramePct: +(100 * gaps.filter(g => g > 25).length / gaps.length).toFixed(1),
      worstGapMs: +Math.max(...gaps).toFixed(1),
      dropped: named('DroppedFrame').length,
      paints: named('Paint').length,
      layouts: after.LayoutCount - before.LayoutCount,
      styleRecalcs: after.RecalcStyleCount - before.RecalcStyleCount,
      mainThreadMs: +((after.TaskDuration - before.TaskDuration) * 1000).toFixed(0),
    }))
  }
}

// Tap to next painted frame for "Add set", at 4x CPU.
await chrome.send('Emulation.setCPUThrottlingRate', { rate: 4 })
const taps = []
for (let i = 0; i < 10; i++) {
  taps.push(await chrome.evaluate(`new Promise(done => { const b = document.querySelector('.primary'); const t = performance.now(); b.click(); requestAnimationFrame(() => setTimeout(() => done(performance.now() - t), 0)) })`))
  await sleep(150)
}
console.log('add set tap to frame, ms (4x): median', taps.sort((a, b) => a - b)[5].toFixed(1), 'worst', taps.at(-1).toFixed(1))
await chrome.close(); server.kill()
