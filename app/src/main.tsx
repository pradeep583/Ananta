import { StrictMode, startTransition } from 'react'
import { createRoot, hydrateRoot } from 'react-dom/client'
import './styles.css'
import App from './App.tsx'

const root = document.getElementById('root')!
const app = (
  <StrictMode>
    <App />
  </StrictMode>
)
// As a transition, React hydrates in small slices instead of one long task.
if (root.hasChildNodes()) startTransition(() => { hydrateRoot(root, app) })
else createRoot(root).render(app)
