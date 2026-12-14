// One icon set: 24px grid, 2px stroke, square joins.
const Icon = ({ d }: { d: string }) => (
  <svg className="icon" viewBox="0 0 24 24" aria-hidden="true">
    <path d={d} />
  </svg>
)

export const Minus = () => <Icon d="M5 12h14" />
export const Plus = () => <Icon d="M5 12h14M12 5v14" />
export const Pause = () => <Icon d="M8 5v14M16 5v14" />
export const Play = () => <Icon d="M7 5l12 7-12 7z" />
export const Bin = () => <Icon d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13M10 11v5M14 11v5" />
