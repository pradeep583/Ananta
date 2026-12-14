// Tiny static server with gzip, used to measure the built app. Usage: node serve.mjs <dir> <port>
import { createServer } from 'node:http'
import { readFile, stat } from 'node:fs/promises'
import { gzipSync } from 'node:zlib'
import { extname, join, resolve, sep } from 'node:path'
const [dir, port] = [resolve(process.argv[2]), Number(process.argv[3])]
const types = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.png': 'image/png', '.ico': 'image/x-icon', '.woff2': 'font/woff2' }
createServer(async (req, res) => {
  let p = join(dir, decodeURIComponent(new URL(req.url, 'http://x').pathname))
  if (p !== dir && !p.startsWith(dir + sep)) return res.writeHead(403).end()
  try { if ((await stat(p)).isDirectory()) p = join(p, 'index.html'); else await stat(p) } catch { p = join(dir, 'index.html') }
  const body = gzipSync(await readFile(p))
  res.writeHead(200, { 'content-type': types[extname(p)] ?? 'application/octet-stream', 'content-encoding': 'gzip', 'content-length': body.length, 'cache-control': 'no-store' }).end(body)
}).listen(port, '127.0.0.1', () => console.log(`${dir} on http://127.0.0.1:${port}`))
