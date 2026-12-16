# E: Visual depth without glass, blur, glow, gradients or purple

Research date: 2026-12-16. Read-only web research. No code or git changes.

Method note: the official pages (m3.material.io colour roles, elevation, the Material blog, Apple HIG colour and layout) returned only their titles when fetched, so claims that rest on them are tagged [unverified]. Verified claims come from the Flutter Material 3 breaking-changes page, the Android Developers Wear OS Material 3 Expressive post, the Gentler Streak site, and a DesignRush listicle (a secondary, editorial source, so its app observations are second-hand).

## Claims

| Topic | Claim | Tag |
|---|---|---|
| 1 Tonal elevation | Flutter's Material 3 ColorScheme added seven tone-based surface roles (surfaceBright, surfaceDim, surfaceContainerLowest, surfaceContainerLow, surfaceContainer, surfaceContainerHigh, surfaceContainerHighest) that replace the older elevation-tint approach. [src: https://docs.flutter.dev/release/breaking-changes/new-color-scheme-roles, accessed 2026-12-16] | verified |
| 1 Tonal elevation | Flutter widgets now default surfaceTintColor to null, and their default backgrounds come from the tone-based surface colours. [src: https://docs.flutter.dev/release/breaking-changes/new-color-scheme-roles, accessed 2026-12-16] | verified |
| 1 Tonal elevation | Migration mapping: background becomes surface, onBackground becomes onSurface, surfaceVariant becomes surfaceContainerHighest. [src: https://docs.flutter.dev/release/breaking-changes/new-color-scheme-roles, accessed 2026-12-16] | verified |
| 1 Tonal elevation | Material 3 uses five surface-container levels (Lowest, Low, Container, High, Highest) and treats tone, not shadow, as the way to show layering. Source: Material blog search summary. [unverified] | unverified |
| 1 Tonal elevation | The old elevation +1, +2 and +3 surfaces map to Surface Container Low, Surface Container and Surface Container High. Source: search summary of Material colour docs. [unverified] | unverified |
| 1 Tonal elevation | The Material colour roles page lists surface container tokens and says they are the default for contained areas. Page fetch returned title only. [unverified] | unverified |
| 2 Hero card | Home screens should lead with one summary card showing today's status against goals, with the day's workout directly below. Source: a contra.com case study in search results, not opened. [unverified] | unverified |
| 2 Hero card | A home screen is the main hub and should avoid overwhelming users with choices. Source: search result summary, not opened. [unverified] | unverified |
| 3 Typography and numbers | The MyFitnessPal home screen shows calories, protein and carbs in one clean circular chart with bold blue and white tones. [src: https://www.designrush.com/best-designs/apps/trends/fitness-app-design-examples, accessed 2026-12-16] | verified (secondary) |
| 3 Typography and numbers | ASICS Studio uses clear typography so its large library is easy to navigate. [src: https://www.designrush.com/best-designs/apps/trends/fitness-app-design-examples, accessed 2026-12-16] | verified (secondary) |
| 3 Typography and numbers | Apple HIG typography guidance and its type scale: not found (the HIG page returned title only). | unverified (no claim made) |
| 4 Spacing and grouping | Apple HIG layout guidance on margins, spacing and grouping: not found (the page returned title only). | unverified (no claim made) |
| 4 Spacing and grouping | Gentler Streak's visual language is described as "subtle and consistently pleasing", a phrase from an Apple award citation quoted on its site. [src: https://gentlerstories.com/gentlerstreak/, accessed 2026-12-16] | verified |
| 5 Illustration and art | Gentler Streak is credited with "delightfully designed charts and graphics", which suggests charts, not illustration, carry its warmth. [src: https://gentlerstories.com/gentlerstreak/, accessed 2026-12-16] | verified |
| 5 Illustration and art | Illustration-led focal points used by any named fitness app: not found in opened sources. | unverified (no claim made) |
| 6 Colour, one accent | Strava uses a dark background where bright orange accents draw the eye. [src: https://www.designrush.com/best-designs/apps/trends/fitness-app-design-examples, accessed 2026-12-16] | verified (secondary) |
| 6 Colour, one accent | Nike Run Club uses a clean white background with bright neon accents and a high-contrast layout built for reading stats mid-run. [src: https://www.designrush.com/best-designs/apps/trends/fitness-app-design-examples, accessed 2026-12-16] | verified (secondary) |
| 6 Colour, one accent | Kaia Health uses a clean light design with calming blues and greens, with daily plans in simple cards. [src: https://www.designrush.com/best-designs/apps/trends/fitness-app-design-examples, accessed 2026-12-16] | verified (secondary) |
| 6 Colour, one accent | Material 3 Expressive supports more colours, such as tertiary colours, so apps can show brand personality. [src: https://android-developers.googleblog.com/2025/08/introducing-material-3-expressive-for-wear-os.html, accessed 2026-12-16] | verified (Wear OS scope) |
| 6 Colour, one accent | Material 3 Expressive lets an app follow dynamic system colour or stick to brand colours. The dynamic system takes the two most common hues from the wallpaper and adds complementary ones. [src: https://android-developers.googleblog.com/2025/08/introducing-material-3-expressive-for-wear-os.html, accessed 2026-12-16] | verified (Wear OS scope) |
| 7 App structure | Gentler Streak rewards rest: missing a day does not reset progress, and the app avoids guilt and punishment. [src: https://gentlerstories.com/gentlerstreak/, accessed 2026-12-16] | verified |
| 7 App structure | The Strong logbook home is data-dense (sets, reps, weight), with a rest timer and plate calculator, on dark mode with green and blue accents. [src: https://www.designrush.com/best-designs/apps/trends/fitness-app-design-examples, accessed 2026-12-16] | verified (secondary) |
| 7 App structure | No app in the DesignRush article is described as using activity rings. The article describes ring hero cards only in search summaries. [src: https://www.designrush.com/best-designs/apps/trends/fitness-app-design-examples, accessed 2026-12-16] | verified (secondary) |
| 7 App structure | A designer's commentary says a bar measures while a ring feels personal. Source: search summary, not opened. [unverified] | unverified |
| 7 App structure | Strava, Apple Fitness, WHOOP, Hevy, Nike Training Club, Fitbod, Finch: home and workout structure (hero, rings, cards, bottom dock) from their own listings or teardowns. Not found in opened sources; only Strava's colour (above) and Strong's logbook were covered. | not found |
| 8 M3 Expressive shape | Components no longer have to be rigid; they can change shape in response to input, and a button can have a curved edge that suits round displays. [src: https://android-developers.googleblog.com/2025/08/introducing-material-3-expressive-for-wear-os.html, accessed 2026-12-16] | verified (Wear OS scope) |
| 8 M3 Expressive shape | Container shapes are told apart by varying corner radius, and shape morphing is central to motion. Source: Wear OS design-language search summary, not opened. [unverified] | unverified |

Counts: 16 verified claims, 7 unverified claims, and 4 "not found" or "no claim made" rows (Apple typography, Apple layout, illustration examples, and the app-structure gap). Total rows: 27, within the 30-claim limit.

## Techniques that obey the constraints

- Build three or four tonal surface steps from one neutral hue (Lowest to Highest) and separate content by tone, not outlines, as Flutter's roles do (claims 1.1 to 1.3).
- Give each screen one hero surface at the highest tone with a single large number, and keep everything else one step lower (claims 2.1, 1.1).
- Show a day's totals as one circular or flat arc chart, as MyFitnessPal does, with no glow or gradient (claim 3.1).
- Use one accent on a neutral or dark ground, as Strava and Nike Run Club do, and keep accents for actions and the key number only (claims 6.1, 6.2).
- Use the tertiary colour as the data colour for secondary series instead of a second accent (claim 6.4).
- Let charts carry the warmth: delightful, flat charts rather than illustration (claim 5.1).
- Make rest days look like progress, with copy that never resets a streak (claim 7.1).
- Vary corner radius per container type so cards read as different kinds of thing without borders (claim 8.1, unverified, so test before adopting).

## Not found

- Apple HIG colour rules for accent use, semantic colours and contrast (page returned title only).
- Apple HIG layout, spacing and grouping values (page returned title only).
- Material 3 colour-roles and elevation pages in full text (titles only).
- Home and workout screen structure for Strava, Apple Fitness, WHOOP, Hevy, Nike Training Club, Fitbod and Finch from their own listings.
- Any ring-based hero card from a verified source (only search summaries mention one).
- Illustration-led focal point examples from a verified fitness app.
- Typographic scale values or numeric-display specs from an official source.
