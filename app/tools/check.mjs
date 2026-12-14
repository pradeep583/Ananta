// Drives the built screen: add, delete, undo, reload, bad input, controls, 200% text.
import { openChrome, sleep, startServer } from './cdp.mjs'

const server = await startServer('dist', 4612)
const chrome = await openChrome()
const errors = []
chrome.on(m => {
  if (m.method === 'Runtime.exceptionThrown') errors.push(m.params.exceptionDetails.text)
  if (m.method === 'Runtime.consoleAPICalled' && ['error', 'warning'].includes(m.params.type)) errors.push(m.params.args.map(a => a.value ?? a.description).join(' '))
})
await chrome.send('Runtime.enable'); await chrome.send('Page.enable')
await chrome.send('Emulation.setDeviceMetricsOverride', { width: 360, height: 740, deviceScaleFactor: 2, mobile: true })
const go = async () => { await chrome.send('Page.navigate', { url: 'http://127.0.0.1:4612/' }); await sleep(800) }
const js = async e => { const v = await chrome.evaluate(e); await sleep(120); return v }
const click = label => js(`[...document.querySelectorAll('button')].find(b => (b.getAttribute('aria-label') ?? b.textContent).trim().startsWith(${JSON.stringify(label)})).click()`)
const type = (id, value) => js(`(() => { const i = document.getElementById('${id}'); Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set.call(i, ${JSON.stringify(value)}); i.dispatchEvent(new Event('input', { bubbles: true })) })()`)
const rows = () => js(`[...document.querySelectorAll('.sets li .set-value')].map(e => e.textContent)`)
const note = () => js(`document.querySelector('.notice').textContent`)
const log = async (name, value) => console.log(name.padEnd(28), JSON.stringify(value ?? await rows()))

await go(); await js('localStorage.clear()'); await go()
await click('Add set'); await log('one tap adds default set'); await log('notice', await note())
await type('in-kg', '42,5'); await type('in-reps', '5'); await click('Add set'); await log('typed 42,5 x 5')
await click('Delete set 1'); await log('deleted set 1'); await click('Undo'); await log('undo delete restores order')
await click('Add set'); await click('Undo'); await log('undo add')
await go(); await log('after reload')
await log('prefill after reload', await js(`[document.getElementById('in-kg').value, document.getElementById('in-reps').value]`))
await type('in-reps', '0'); await click('Add set'); await log('0 reps refused', await js(`document.getElementById('entry-error')?.textContent`)); await log('rows unchanged')
await click('Bench press'); await log('bench has its own list'); await go()
await log('bench choice remembered', await js(`document.querySelector('[aria-pressed=true]').textContent`))
await click('Squat')
await js(`localStorage.setItem('akhada.sets.v1', JSON.stringify({ sets: [{ id: 'y', ex: 'squat', kg: 40, reps: 8, at: Date.now() - 3 * 864e5 }] }))`); await go()
await log('last time line', await js(`document.querySelector('[aria-labelledby=sets-title] .muted')?.textContent`))
await click('Pause'); await log('paused states', await js(`[...new Set(document.getAnimations().map(a => a.playState))]`))
await click('Play'); await click('Half speed'); await log('half speed duration ms', await js(`[...new Set(document.getAnimations().map(a => a.effect.getTiming().duration))]`))
await js(`localStorage.setItem('akhada.sets.v1', '{broken')`); await go()
await log('corrupt data message', await js(`document.querySelector('.warning')?.textContent`))
await log('corrupt copy kept', await js(`localStorage.getItem('akhada.sets.backup')`))
await js(`Storage.prototype.setItem = () => { throw new Error('quota') }`); await click('Add set')
await log('full storage message', await js(`document.querySelector('.warning')?.textContent`)); await log('set still on screen')
await go()
await log('200% text', await js(`(() => { document.documentElement.style.fontSize = '200%'; return { overflowX: document.documentElement.scrollWidth > innerWidth, dock: Math.round(document.querySelector('.dock').offsetHeight), viewport: innerHeight, kgFieldWidth: Math.round(document.getElementById('in-kg').offsetWidth) } })()`))
console.log('console errors/warnings:', JSON.stringify(errors))
await chrome.close(); server.kill()
