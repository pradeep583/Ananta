// Screenshots of the exercise screen at 360 and 412 px, light, dark and reduced motion.
import { mkdirSync, writeFileSync } from 'node:fs'
import { openChrome, sleep, startServer } from './cdp.mjs'

mkdirSync('screenshots', { recursive: true })
const server = await startServer('dist', 4611)
const chrome = await openChrome()
const errors = []
chrome.on(m => {
  if (m.method === 'Runtime.exceptionThrown') errors.push(m.params.exceptionDetails.text)
  if (m.method === 'Runtime.consoleAPICalled' && m.params.type === 'error') errors.push(JSON.stringify(m.params.args.map(a => a.value ?? a.description)))
})
await chrome.send('Runtime.enable'); await chrome.send('Page.enable')

async function view(width, height, { scheme = 'light', motion = 'no-preference' } = {}) {
  await chrome.send('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 2, mobile: true })
  await chrome.send('Emulation.setEmulatedMedia', { features: [{ name: 'prefers-color-scheme', value: scheme }, { name: 'prefers-reduced-motion', value: motion }] })
  await chrome.send('Page.navigate', { url: 'http://127.0.0.1:4611/' }); await sleep(900)
  await chrome.evaluate('document.fonts.ready.then(() => true)')
}
const click = text => chrome.evaluate(`(() => { const b = [...document.querySelectorAll('button')].find(x => (x.getAttribute('aria-label') ?? x.textContent).trim().startsWith(${JSON.stringify(text)})); b.click(); return true })()`).then(() => sleep(120))
// Freeze every loop at a fraction of the cycle: 0 start, 0.47 bottom.
const pose = at => chrome.evaluate(`(() => { for (const a of document.getAnimations()) { a.pause(); a.currentTime = ${at} * a.effect.getTiming().duration } return new Promise(r => requestAnimationFrame(() => requestAnimationFrame(() => r(true)))) })()`)
async function shot(name, { full = false } = {}) {
  const params = { format: 'png' }
  if (full) {
    const { cssContentSize } = await chrome.send('Page.getLayoutMetrics')
    params.captureBeyondViewport = true
    params.clip = { x: 0, y: 0, width: cssContentSize.width, height: cssContentSize.height, scale: 1 }
  }
  const { data } = await chrome.send('Page.captureScreenshot', params)
  writeFileSync(`screenshots/${name}.png`, Buffer.from(data, 'base64'))
}
const audit = () => chrome.evaluate(`(() => {
  const small = [...document.querySelectorAll('button, input')].filter(e => e.offsetParent || e.getClientRects().length).map(e => ({ n: e.getAttribute('aria-label') ?? e.textContent ?? e.id, r: e.getBoundingClientRect() })).filter(x => x.r.width && (x.r.width < 43.5 || x.r.height < 43.5)).map(x => x.n + ' ' + Math.round(x.r.width) + 'x' + Math.round(x.r.height))
  return { overflowX: document.documentElement.scrollWidth > innerWidth, smallTargets: small, dock: Math.round(document.querySelector('.dock').getBoundingClientRect().height), viewport: innerHeight, fonts: [...document.fonts].filter(f => f.status === 'loaded').length }
})()`)

for (const [w, h] of [[360, 740], [412, 915]]) {
  await view(w, h); await chrome.evaluate('localStorage.clear()'); await view(w, h)
  await pose(0); await shot(`${w}-1-squat-empty`)
  console.log(w, 'empty', JSON.stringify(await audit()))
  await pose(0.47); await shot(`${w}-2-squat-bottom`)
  await pose(0.22); await shot(`${w}-3-squat-mid`)
  await click('Add set'); await click('Add 2.5 kilograms'); await click('Add set')
  await pose(0.47); await shot(`${w}-4-squat-logged-full`, { full: true })
  console.log(w, 'logged', JSON.stringify(await audit()))
  await chrome.evaluate('window.scrollTo(0, document.body.scrollHeight)'); await sleep(200); await shot(`${w}-5-squat-sets`)
  await chrome.evaluate('window.scrollTo(0, 0)'); await click('Bench press'); await sleep(200)
  await pose(0); await shot(`${w}-6-bench-top`)
  await pose(0.47); await shot(`${w}-7-bench-bottom`)
  await shot(`${w}-8-bench-full`, { full: true })
}
await view(360, 740, { scheme: 'dark' }); await pose(0.47); await shot('360-9-dark-full', { full: true })
await view(360, 740, { motion: 'reduce' }); await shot('360-10-reduced-motion')
console.log('reduced motion, running animations:', await chrome.evaluate('document.getAnimations().length'))
console.log('errors:', JSON.stringify(errors))
await chrome.close(); server.kill()
