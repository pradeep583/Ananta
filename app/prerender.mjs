// Writes the first screen into dist/index.html at build time, so it paints before the script runs.
import { createServer } from 'vite'
import { renderToString } from 'react-dom/server'
import { createElement } from 'react'
import { readFileSync, writeFileSync } from 'node:fs'

const server = await createServer({ server: { middlewareMode: true }, appType: 'custom', logLevel: 'error' })
const { default: App } = await server.ssrLoadModule('/src/App.tsx')
const markup = renderToString(createElement(App))
await server.close()
const html = readFileSync('dist/index.html', 'utf8')
if (!html.includes('<div id="root"></div>')) throw new Error('root element not found')
writeFileSync('dist/index.html', html.replace('<div id="root"></div>', () => `<div id="root">${markup}</div>`))
