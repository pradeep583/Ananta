// Runs Lighthouse (mobile, Slow 4G + 4x CPU) several times per build and prints medians.
import { execFileSync } from 'node:child_process'
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs'
mkdirSync('results', { recursive: true })
const targets = [['vite-csr', 4601], ['vite-prerender', 4602], ['expo-blank', 4603], ['expo-router-static', 4604]]
const median = a => [...a].sort((x, y) => x - y)[Math.floor(a.length / 2)]
const summary = []
for (const [method, runs] of [['simulate', 5], ['devtools', 5]]) {
  for (const [name, port] of targets) {
    const rows = []
    for (let i = 1; i <= runs; i++) {
      const out = `results/${name}-${method}-${i}.json`
      try {
        execFileSync(process.execPath, ['tools/node_modules/lighthouse/cli/index.js', `http://127.0.0.1:${port}/`, '--only-categories=performance', `--throttling-method=${method}`, '--output=json', `--output-path=${out}`, '--chrome-flags=--headless=new', '--quiet'], { stdio: 'pipe' })
      } catch (e) { /* on Windows Lighthouse can fail while deleting its temp profile after writing the report */ }
      try {
        const r = JSON.parse(readFileSync(out, 'utf8')); const a = r.audits
        rows.push({ score: Math.round(r.categories.performance.score * 100), fcp: a['first-contentful-paint'].numericValue, lcp: a['largest-contentful-paint'].numericValue, tbt: a['total-blocking-time'].numericValue, cls: a['cumulative-layout-shift'].numericValue, tti: a['interactive']?.numericValue, bytes: a['total-byte-weight'].numericValue, bench: r.environment.benchmarkIndex })
      } catch (e) { console.log('failed', name, method, i) }
    }
    const m = k => median(rows.map(r => r[k] ?? 0))
    const s = { name, method, runs: rows.length, score: m('score'), fcpMs: Math.round(m('fcp')), lcpMs: Math.round(m('lcp')), lcpRange: [Math.round(Math.min(...rows.map(r => r.lcp))), Math.round(Math.max(...rows.map(r => r.lcp)))], tbtMs: Math.round(m('tbt')), cls: +m('cls').toFixed(3), ttiMs: Math.round(m('tti')), transferKB: +(m('bytes') / 1024).toFixed(1), hostBenchmarkIndex: Math.round(m('bench')) }
    summary.push(s); console.log(JSON.stringify(s))
    writeFileSync('results/summary.json', JSON.stringify(summary, null, 2))
  }
}
