// Lighthouse (from ../spikes/tools), three runs per setup, median reported.
import { execFileSync } from 'node:child_process'
import { mkdirSync, readFileSync, rmSync, existsSync } from 'node:fs'
import { resolve } from 'node:path'
import { startServer } from './cdp.mjs'

const cli = resolve('../spikes/tools/node_modules/lighthouse/cli/index.js')
mkdirSync('screenshots/lighthouse', { recursive: true })
const server = await startServer('dist', 4614)
const setups = { simulated: [], devtools: ['--throttling-method=devtools'], 'simulated-9x': ['--throttling.cpuSlowdownMultiplier=9'] }
for (const [name, extra] of Object.entries(setups)) {
  const runs = []
  for (let i = 1; i <= 3; i++) {
    const out = resolve(`screenshots/lighthouse/${name}-${i}.json`)
    rmSync(out, { force: true })
    try {
      execFileSync(process.execPath, [cli, 'http://127.0.0.1:4614/', '--only-categories=performance,accessibility', '--output=json', `--output-path=${out}`, '--chrome-flags=--headless=new', '--quiet', ...extra], { stdio: 'ignore' })
    } catch { /* on Windows the temp profile cleanup can fail after the report is written */ }
    if (!existsSync(out)) continue
    const r = JSON.parse(readFileSync(out, 'utf8'))
    const v = id => r.audits[id].numericValue
    runs.push({ perf: r.categories.performance.score * 100, a11y: r.categories.accessibility.score * 100, fcp: v('first-contentful-paint'), lcp: v('largest-contentful-paint'), tbt: v('total-blocking-time'), cls: v('cumulative-layout-shift'), bench: r.environment.benchmarkIndex,
      failed: Object.values(r.audits).filter(a => r.categories.accessibility.auditRefs.some(x => x.id === a.id) && a.score === 0).map(a => a.id) })
  }
  const median = key => runs.map(r => r[key]).sort((a, b) => a - b)[Math.floor(runs.length / 2)]
  console.log(name, `runs=${runs.length}`, JSON.stringify(Object.fromEntries(['perf', 'a11y', 'fcp', 'lcp', 'tbt', 'cls', 'bench'].map(k => [k, +median(k).toFixed(3)]))), JSON.stringify([...new Set(runs.flatMap(r => r.failed))]))
}
server.kill()
