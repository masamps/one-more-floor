# Architecture Overview

This repository is structured for a production-minded solo project: low ceremony, explicit boundaries, and small files that are easy to tune.

## Guiding Rules

- `GAME_SPEC.md` is the product source of truth.
- Gameplay rules live in systems, not UI widgets.
- Flame components stay visual and focused.
- External integrations stay behind service interfaces.

## Layers

### App shell

`lib/main.dart`

- Boots Flutter
- Initializes persistence
- Injects shared services into the app

### Gameplay layer

`lib/game/`

- `one_more_floor_game.dart` orchestrates the run lifecycle
- `systems/` defines tunable difficulty, floor, and reward logic
- `components/` renders the marker, safe zone, and tower presentation

### UI layer

`lib/ui/`

- `screens/` manages navigation and player flows
- `widgets/` contains reusable presentation primitives

### Services layer

`lib/services/`

- `save_service.dart` persists player progress locally
- `ad_service.dart` isolates ad timing and rewarded hooks
- `purchase_service.dart` isolates billing hooks

## Testing Strategy

- Widget tests validate app boot and top-level screen rendering
- System tests validate deterministic reward and difficulty behavior
- Future tests should prioritize run flow and persistence edge cases

## Why This Shape Works For A First Commit

- The main gameplay loop is already playable
- Future SDK integrations have clear insertion points
- Tuning values can be changed without touching UI code
- The repo is documented enough for future contributors or future-you to re-enter quickly
