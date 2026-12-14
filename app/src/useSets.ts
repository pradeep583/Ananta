import { useCallback, useEffect, useRef, useState } from 'react'
import { KEY, loadSets, saveSets, type SetEntry } from './store.ts'

export type Problem = 'unsaved' | 'unreadable' | null

export function useSets() {
  const [sets, setSets] = useState<SetEntry[]>([])
  const [loaded, setLoaded] = useState(false)
  const [problem, setProblem] = useState<Problem>(null)
  const memory = useRef<SetEntry[]>([])
  const unsaved = useRef(false)

  const read = useCallback(() => {
    try {
      const result = loadSets(window.localStorage)
      memory.current = result.sets
      setSets(result.sets)
      if (result.unreadable) setProblem('unreadable')
    } catch {
      unsaved.current = true
      setProblem('unsaved')
    }
    setLoaded(true)
  }, [])

  useEffect(() => {
    read()
    const onStorage = (e: StorageEvent) => { if (e.key === KEY) read() }
    window.addEventListener('storage', onStorage)
    return () => window.removeEventListener('storage', onStorage)
  }, [read])

  const change = useCallback((edit: (current: SetEntry[]) => SetEntry[]) => {
    let current = memory.current
    // Re-read so a second open tab is not overwritten. After a failed save, memory is the truth.
    if (!unsaved.current) {
      try { current = loadSets(window.localStorage).sets } catch { /* keep memory */ }
    }
    const next = edit(current)
    memory.current = next
    setSets(next)
    let ok = false
    try { ok = saveSets(window.localStorage, next) } catch { /* storage blocked */ }
    unsaved.current = !ok
    setProblem(p => (ok ? (p === 'unsaved' ? null : p) : 'unsaved'))
  }, [])

  const add = useCallback((entry: SetEntry) => change(all => [...all, entry]), [change])
  const remove = useCallback((id: string) => change(all => all.filter(s => s.id !== id)), [change])

  return { sets, loaded, problem, add, remove }
}
