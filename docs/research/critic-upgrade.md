# Critic: upgrade mockups

Format: file | problem | severity | fix

## up-today-orange-light
- Today hero is a huge orange slab; text on orange is ink, "TODAY" label and subtitle OK. Darker-orange icon chips on orange are low contrast (~2:1) and unlabeled | major | drop chips or label with names
- Chips are 5 near-identical dumbbell glyphs; meaning unclear | minor | replace with exercise names list
- Three rounded cards of the same radius/fill under hero (the "same rounded box" reject) | major | make Last-time/Strength plain rows, no card
- "Last time" bar blocks: black pill, orange pill, grey dot with no legend; difficulty read by colour/size only | major | add counts inside or tick shapes
- Body figure on Today: arms/hands render as a flat beige slab, shoulders too wide, torso stub, legs thin and detached from hips; mid-body gap | major | redraw with consistent proportions
- Header Gold Lv 7 chip: shield icon unclear; chip ~40dp high | minor | grow to 48dp
- Empty 70px gap above nav; "Muscles" card title tiny vs row labels | minor | tighten
- Muted grey labels (Tuesday, Last time) on beige ~4:1 | minor | darken

## up-today-orange-dark
- Same layout defects. Figure's dark-brown muscle fill on near-black ~1.8:1, almost invisible chest/arms | major | lighten tint
- Black "Start workout" on orange fine; orange icon chips darker still low contrast | minor | remove

## up-today-teal-dark
- Teal breaks the "one accent hue / orange" identity and reads as generic fitness template | major | discard teal
- Figure muscle fills dark teal on dark ~2:1 | major | lighten

## up-session-orange-light
- Exercise figure is a thin stick man with arms straight out, not a lat pulldown; looks placeholder, clashes with the filled body figure | major | use same body drawing with cable
- Set rows: tiny difficulty glyphs (tally bars) ~24dp, unlabelled in rows | major | add words
- Feel row: Hard selected by orange fill only plus bar count; acceptable, but all four are identical tiles | minor | -
- Swap / Skip exercise buttons ~48dp but left-aligned, leaving huge dead space (y 1130-1400) | major | move into list or fill with next set input
- No input row for set 3 (weight/reps steppers) on screen; primary action missing | blocker | show current set entry with 56dp Save
- Rest bar: -15/+15 buttons ~50dp ok; ring has no label/time progress hint | minor | -
- Header "Exercise 2 of 5 · 7 of 20 sets" 2 counts, small grey ~3.5:1 | minor | simplify

## up-session-orange-dark
- Same as light; orange ring and Aim text fine. Stick figure white fine. Dead space identical | major | as above

## up-muscles-orange-light
- Body figure is clearly broken: head floating with no neck link, forearms/hands detached grey blocks, hands wider than arms, torso a trapezoid with a gap before legs, legs thin and short (about 40% of height), no pelvis/hips | blocker | redraw with correct proportions
- Muscle regions outlined with heavy grey strokes, overlapping chest/shoulder polygons | major | remove strokes, fix overlap
- Legend tiles (4 squares) tiny and unlabelled beyond text; "Fuller = higher level" 4 tints rely on colour alone | minor | add numbers
- Mini figures in list rows are ~24x80 px, near-unreadable | major | use text/ icon
- List is hairline-free but still identical rows in one big card | minor | -
- Front/Back toggle ~44dp tall, below 48 | minor | enlarge

## up-summary-orange-light
- Over 40% of screen is empty (y 920-1340) | major | centre content or add something useful
- Two stat tiles identical, small (74dp) | minor | -
- "+2.5" and "+110 XP" in brown accent: two rewards plus tick circle, against one-reward rule | major | pick one
- "Done" is bare text, ~48dp but weak | minor | outline button
- Generic Duolingo-style celebratory template | minor | -

## up-growth-orange-dark
- Chart: only two y labels, line ends at dot, no points labelled; x labels sparse | minor | -
- Delta pills ("+5 kg") low-key, "same" ambiguous | minor | -
- Tiny body icons again illegible; Chest/Biceps icons look identical blobs | major | remove
- 380px dead space below | minor | -
- Range chips ~48dp ok

## Verdicts
1. Partly. Hierarchy and a hero now exist, but the look is a rounded-card app template (Material-ish).
2. Biggest weakness: the body figure, malformed and inconsistent across screens, plus identical rounded cards.
3. Weakest: up-muscles-orange-light.

No gradients, glow, blur, purple or emoji seen.
