# Critic R1 (failures only)

today-A-light | Strength card is 7 unlabelled bars, so progress is unreadable in 3s | major | Name the muscles or show one number plus a word
today-A-light | Level chip, +7.5 kg chip, Good/Hard/Easy chips and "Change" are about 28px high (under 48) | major | Raise to 48px
today-A-light | Asterisk icon for "Last time: Pull" means nothing; circle-arrow on Level is reused for Personal bests | minor | One distinct icon per meaning
today-A-light | About 35% dead space below the tip; tip wraps to 2 lines; bordered rounded boxes break the radius-0-rows rule | minor | One-line tip, ruled rows not boxes
today-B-dark | Both panels share one tone with an 8px gap and no border, so zones merge; Level chip nearly invisible | major | Add a 1px divider or a tone step
today-B-dark | Active tab is only a 6px dot; same unlabelled bars, 28px chips and dead space as A | major | Pill or bar tab indicator, fix as above
muscles-A-light | Figure is crude overlapping rectangles (shoulder boxes overlap chest, empty waist box): placeholder look | major | Draw a real silhouette with clean joins
muscles-A-light | Level is shown by orange tint alone, with no labels on the figure; accent is misused as a heat map | major | Label each region with Lv N
muscles-A-light | Only 3 of 7 groups listed; chips are 28px high with unreadable 14px icons; large dead space | major | List all groups as 48px rows
muscles-B-dark | Torso and arm fills are about 1.3:1 against bg; head nearly invisible; level differences by luminance only | major | Raise the fill range and add a text label
muscles-B-dark | Shoulder capsules are thin slivers; same chip and dead-space defects as A | minor | Merge into the torso shape
muscle-page-A-dark | One asterisk icon repeats on all 4 exercises (decorative, no information) | minor | Remove the icons or use per-equipment icons
muscle-page-A-dark | Back arrow and Level chip are under 48px; two same-weight boxed cards for one idea; about 40% empty | major | 48px targets, merge into one rule-separated block
muscle-page-A-dark | Title "Back and triceps" doesn't match the figure's "Triceps" chip | minor | Use one naming scheme
muscle-page-B-light | Cream cards on a cream bg (about 1.05:1) and rows with no dividers, so tap areas are undefined | major | Add dividers or a stronger tone
muscle-page-B-light | Same asterisk icons; Level chip low contrast | minor | As above
growth-A-light | Chart has no axes, units or date labels, and 5 dots are unexplained; "Strength index 52 → 62 kg (estimate)" is jargon | blocker | Add min/max and week labels; say "Lat pulldown, 52 to 62 kg"
growth-A-light | Range chips are 28px high; "How hard I pushed" reads as "l" in Barlow; 3 link rows beside a chart break one idea per screen | major | 48px chips, "How hard it felt", move the rows to sub-pages
growth-A-light | About 35% dead space; no way to switch exercise | minor | Add an exercise selector
growth-B-dark | Same blockers and majors as A (no axes, 28px chips); chart panel is tone-only with no edge | major | As A
session-A-dark | No Log or Done button; Good looks pre-selected, and set 3 shows a grey tick before it is rated | blocker | One 56px "Log set" button; the tick appears only after logging
session-A-dark | Weight and reps can't be edited; the Failed icon "i /" reads as a typo; timer is unlabelled | major | Add steppers, a clear Failed icon, a "Rest" label
session-A-dark | Swap, Skip and timer chips are about 28px high; roughly 40% of the screen is empty; two progress measures compete | major | 48px, move the buttons to the bottom, show one measure
session-B-light | Same missing primary action and ambiguous Good state; set rows have no dividers; Swap/Skip are 28px | blocker | As A
session-B-light | Saffron Good uses colour plus tone only; the bars carry the meaning but are 12px tall | minor | Enlarge the glyphs

## Overall
- A (Chalk) fails the 3-second test less: borders keep Start, last-time ratings and progress as separate zones.
- B (Mitti) fails more: tonal panels merge and the active-tab cue shrinks to a dot.
- Both bury progress behind unlabelled bars.
