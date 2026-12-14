// Sizes of the HTML and every script and stylesheet the first page references.
import { readFileSync } from 'node:fs'
import { gzipSync, brotliCompressSync } from 'node:zlib'
import { join } from 'node:path'
const kb = n => +(n / 1024).toFixed(1)
for (const [name, dir] of [['vite-csr', 'vite-react/dist'], ['vite-prerender', 'vite-react/dist-prerender'], ['expo-blank', 'expo-blank/dist'], ['expo-router-static', 'expo-router-static/dist']]) {
  const html = readFileSync(join(dir, 'index.html'), 'utf8')
  const refs = [...new Set([...html.matchAll(/<script[^>]+src="([^"]+)"|<link[^>]+href="([^"]+\.(?:js|css))"/g)].map(m => m[1] ?? m[2]))]
  const files = [['index.html', Buffer.from(html)], ...refs.map(r => [r, readFileSync(join(dir, r.split('?')[0]))])]
  const sum = (f, fn) => kb(files.filter(f).reduce((a, [, b]) => a + fn(b), 0))
  const js = ([n]) => n.endsWith('.js')
  console.log(JSON.stringify({ name, jsFiles: files.filter(js).length, jsRawKB: sum(js, b => b.length), jsGzipKB: sum(js, b => gzipSync(b).length), jsBrotliKB: sum(js, b => brotliCompressSync(b).length), htmlGzipKB: sum(([n]) => n === 'index.html', b => gzipSync(b).length), totalGzipKB: sum(() => true, b => gzipSync(b).length), textInHtml: html.includes('Bench press') }))
}
