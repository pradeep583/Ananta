// Tab through the screen: every control reachable, named, and not hidden behind the logger.
import { openChrome, sleep, startServer } from './cdp.mjs'

const server = await startServer('dist', 4615)
const chrome = await openChrome()
await chrome.send('Page.enable')
await chrome.send('Emulation.setDeviceMetricsOverride', { width: 360, height: 740, deviceScaleFactor: 1, mobile: true })
const url = 'http://127.0.0.1:4615/'
await chrome.send('Page.navigate', { url }); await sleep(600)
await chrome.evaluate(`localStorage.setItem('ananta.sets.v1', JSON.stringify({ sets: [{ id: 'a', ex: 'squat', kg: 20, reps: 8, at: Date.now() }] }))`)
await chrome.send('Page.navigate', { url }); await sleep(900)
const seen = []
for (let i = 0; i < 20; i++) {
  for (const type of ['keyDown', 'keyUp']) await chrome.send('Input.dispatchKeyEvent', { type, key: 'Tab', code: 'Tab', windowsVirtualKeyCode: 9 })
  await sleep(150)
  const f = await chrome.evaluate(`(() => { const e = document.activeElement; if (e === document.body) return null; const r = e.getBoundingClientRect(), d = document.querySelector('.dock'); return { name: e.getAttribute('aria-label') || e.labels?.[0]?.textContent || e.textContent.trim(), hidden: !d.contains(e) && r.bottom > d.getBoundingClientRect().top + 1 } })()`)
  if (!f) break
  seen.push(f.name + (f.hidden ? '  << HIDDEN' : ''))
}
console.log(seen.join('\n'))
await chrome.close(); server.kill()
