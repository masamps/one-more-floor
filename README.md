# One More Floor

One More Floor is a premium-feeling minimalist mobile game built with Flutter and Flame.
The player stops a moving marker inside a shrinking safe zone, decides whether to keep climbing, and tries to resist the urge to go just one floor higher.

## Source of Truth

Read `GAME_SPEC.md` before making gameplay, UI, economy, or architecture changes.
That file is the canonical design document for the project.

## MVP Included In This Repo

- Playable Flame-based tower climb loop
- Infinite floor progression
- Risk-based cash-out flow
- Game over flow with one-time rewarded-continue hook
- Local persistence for coins, best floor, remove-ads state, and cosmetic ownership
- Home, game, game over, shop, and settings screens
- Stubbed ad and purchase services for future integration

## Stack

- Flutter
- Flame
- Shared Preferences for local persistence

## Project Structure

```text
lib/
  main.dart
  game/
    one_more_floor_game.dart
    components/
    systems/
  services/
  ui/
    screens/
    widgets/
test/
```

## Getting Started

### Requirements

- Flutter SDK 3.27.x or newer
- Dart SDK 3.10.x or newer
- Xcode for iOS builds
- Android Studio / Android SDK for Android builds

### Install dependencies

```bash
flutter pub get
```

### Run the game

```bash
flutter run
```

### Verify the project

```bash
flutter analyze
flutter test
```

## Architecture Notes

- `lib/game/` contains the Flame runtime and gameplay rules.
- `lib/game/systems/` contains tunable difficulty, floor, and reward logic.
- `lib/game/components/` contains the visual game pieces rendered by Flame.
- `lib/ui/` contains app screens, HUD, and reusable interface widgets.
- `lib/services/` contains persistence and monetization boundaries.

The code intentionally favors simple seams over heavy abstraction so a solo developer can keep shipping quickly.

## Product Direction

- Minimalist Apple-inspired presentation
- Smooth motion and soft gradients
- Readable, maintainable solo-dev-friendly code
- Monetization isolated behind stubs until production SDKs are added

## Roadmap

- Real ad SDK integration
- Real in-app purchase flow for Remove Ads
- Cosmetic previews and selection
- Audio, haptics, and polish pass
- Expanded progression and meta systems

## Current Caveats

- Ads and purchases are stubbed by design
- Shop inventory is functional as a data/persistence foundation, but cosmetics are not yet visually applied
- Settings are placeholders and not yet persisted
