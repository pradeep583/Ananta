# Ananta

A native Android gym + calm nutrition tracker in **Flutter**. No WebView, no Capacitor, no wrapping.
Android first, web later. "Ananta" is the current name (renamed from the working name "Akhada"; the package id and database file keep the old name so installs and saved data are not lost).

- App: `flutter/`. Progress log: `docs/progress.md`.
- `app/` is the earlier Vite slice: **reference only** (tokens, copy, animation timing). Don't reuse its code.
- Do not use the "Solo Leveling" name, art or terms.

## Before any work
Read docs/design-taste.md, docs/ui-principles.md, docs/gamification-design.md,
docs/research-build.md and docs/progress.md.

Where this file disagrees with those documents, this file wins. In particular, food is logged in
portions, so the calorie, macro and body-weight parts of ui-principles.md do not apply.

## How we work
- **Do not touch git unless the owner says to** (no commit, add, branch or anything else).
- Use free and open-source tools and free service tiers. Ask before anything that could cost money.
- Work in phases. At the end of each phase: update docs/progress.md, paste raw command
  output (tests, build size, profiling), list what is unverified, then **STOP and wait for an OK**.
- Never claim something works without running it. Report only what you ran.
- Name phone builds `release/ananta-v<N>.apk`, raising N and the pubspec version each time. Keep old ones.
- APK size is not a strict limit; quality and performance are.
- **Ask before adding any library.** Note its size and licence.
- Measure on the owner's real Android phone in release or profile mode, not only the emulator.
- Run the anti-slop checklist (docs/design-taste.md) before showing any screen. Show screenshots in
  light and dark, at large font size, and with reduced motion.

## Game rules that always apply
- XP and levels never decrease. No streak loss. Rest days count. No penalty quests. No guilt copy.
- Notifications off by default.
- Calm mode hides XP and food numbers. The game has an off switch.

## Code rules
- XP, level and rank rules are pure Dart (no Flutter imports) with unit tests, so they can be
  ported to web.
- Design tokens live in one file.
- All figure art is original.
- Food is portions (protein, veg/fruit, carbs, water). Never calories or body weight.
- Fonts need a Rupee glyph fallback.
