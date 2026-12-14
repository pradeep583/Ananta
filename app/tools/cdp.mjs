// Minimal Chrome DevTools Protocol client (Node's built-in WebSocket, no library).
import { spawn } from 'node:child_process'
import { mkdtempSync, readFileSync, rmSync, existsSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

const CHROME = process.env.CHROME_PATH ?? 'C:/Program Files/Google/Chrome/Application/chrome.exe'
export const sleep = ms => new Promise(r => setTimeout(r, ms))

export async function startServer(dir, port) {
  const server = spawn(process.execPath, ['tools/serve.mjs', dir, String(port)], { stdio: 'ignore' })
  for (let i = 0; i < 50; i++) { try { await fetch(`http://127.0.0.1:${port}/`); return server } catch { await sleep(100) } }
  throw new Error('server did not start')
}

export async function openChrome() {
  const profile = mkdtempSync(join(tmpdir(), 'akhada-chrome-'))
  const proc = spawn(CHROME, ['--headless=new', '--remote-debugging-port=0', `--user-data-dir=${profile}`, '--hide-scrollbars', '--no-first-run', 'about:blank'], { stdio: 'ignore' })
  const portFile = join(profile, 'DevToolsActivePort')
  for (let i = 0; i < 100 && !existsSync(portFile); i++) await sleep(100)
  await sleep(200)
  const port = readFileSync(portFile, 'utf8').split('\n')[0]
  const page = (await (await fetch(`http://127.0.0.1:${port}/json/list`)).json()).find(t => t.type === 'page')
  const ws = new WebSocket(page.webSocketDebuggerUrl)
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej })
  let id = 0
  const pending = new Map()
  const listeners = []
  ws.onmessage = e => {
    const m = JSON.parse(e.data)
    if (m.id) { const p = pending.get(m.id); pending.delete(m.id); m.error ? p.rej(new Error(m.error.message)) : p.res(m.result) }
    else listeners.forEach(fn => fn(m))
  }
  const send = (method, params = {}) => new Promise((res, rej) => { pending.set(++id, { res, rej }); ws.send(JSON.stringify({ id, method, params })) })
  const evaluate = async expression => {
    const r = await send('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true })
    if (r.exceptionDetails) throw new Error(r.exceptionDetails.exception?.description ?? r.exceptionDetails.text)
    return r.result.value
  }
  const close = async () => {
    try { await send('Browser.close') } catch { /* already closing */ }
    proc.kill(); await sleep(500)
    try { rmSync(profile, { recursive: true, force: true }) } catch { /* Windows may still hold files */ }
  }
  return { send, evaluate, close, on: fn => listeners.push(fn) }
}
