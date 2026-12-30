---
name: talktofit-3d-exercises
description: Build workout apps that show 3D exercise animations from the open-source TalktoFit library (684 exercises, male and female bodies, web/iPhone/Android players, MIT). Use when the user wants a workout or gym app, a training schedule with 3D exercise movements, or asks about talktofit-3d-exercises.
---

# TalktoFit 3D exercises

Source: https://github.com/cihataykas/talktofit-3d-exercises (MIT; the `data/equipment/gym-*` models are MIT by gym3d and their license text must ship with them). Live demo: https://cihataykas.github.io/talktofit-3d-exercises/

## Rules
- Ask for the user's own schedule first (days, exercises, sets, reps, kg or lb, male or female body). Use only their schedule; never invent exercises or a programme.
- Ask approval before every install (`npm install`, `git clone` of the ~460 MB repo) and say what it downloads.
- Workout logs (reps, weights) stay on the device (localStorage or IndexedDB). No accounts, no server, no analytics.
- Arabic UI: `<html lang="ar" dir="rtl">`, Gulf-friendly wording, an Arabic font (e.g. Tajawal from npm `@fontsource/tajawal`).
- Not medical advice; say so once in the app.

## Getting the library
`git clone --depth 1 https://github.com/cihataykas/talktofit-3d-exercises` (Node.js 22+; `npm install` adds `three` plus dev tools; no install hooks). `data/` is ~300 MB: ship only the clips the schedule uses, each with its rig, skin and equipment (see `docs/FORMAT.md`).

## Matching the schedule to exercises
`data/catalog.json` is a list of `{id, name, muscles:[{name, share}], mistakes:[{id,label,region}], frames, fps, set}` with English names. Search it:

```bash
python3 ~/.claude/skills/talktofit-3d-exercises/scripts/find_exercise.py <repo>/data/catalog.json "bench press" "lat pulldown"
```

Translate Arabic names to English gym terms first. Show the user each match and get it confirmed; an exercise with no match is shown without animation and reported.

## Web player
Copy `web/src/player` into the app, install `three`, serve `data/`:

```ts
import { ExercisePlayer } from './player'
const player = new ExercisePlayer(canvas, { data: '/data' })
await player.load(id, 'male', exercise.muscles.map(m => m.share)) // or 'female'
player.speed = 0.5
player.compare({ id: 'flare', region: 'elbows' }) // show a mistake; compare(null) to go back
```

iPhone (Swift package, iOS 18) and Android (exercise-player.aar, Android 12, Compose) are in the repo README.
