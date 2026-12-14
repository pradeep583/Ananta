import { createServer } from 'vite'
import { renderToString } from 'react-dom/server'
import { createElement } from 'react'
import { cpSync, readFileSync, writeFileSync, rmSync } from 'node:fs'
const server = await createServer({ server: { middlewareMode: true }, appType: 'custom', logLevel: 'error' })
const { default: App } = await server.ssrLoadModule('/src/App.tsx')
const markup = renderToString(createElement(App))
await server.close()
rmSync('dist-prerender', { recursive: true, force: true })
cpSync('dist', 'dist-prerender', { recursive: true })
const html = readFileSync('dist-prerender/index.html', 'utf8')
writeFileSync('dist-prerender/index.html', html.replace('<div id="root"></div>', `<div id="root">${markup}</div>`))
