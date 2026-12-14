import { useState } from 'react'

export default function App() {
  const [sets, setSets] = useState(0)
  return (
    <main>
      <h1>Bench press</h1>
      <p>Sets today: {sets}</p>
      <button onClick={() => setSets(sets + 1)}>Add set</button>
    </main>
  )
}
