# One More Floor - Game Specification

## Purpose

This document is the single source of truth for the design and technical direction of **One More Floor**.
All future changes must read this file first before modifying gameplay, progression, UI, architecture, or services.

## Product Summary

- **Game title:** One More Floor
- **Genre:** Risk-based arcade climber
- **Platform:** Mobile
- **Engine:** Flutter + Flame
- **Goal:** Create a premium-feeling minimalist game where the player constantly weighs greed versus safety

## Core Fantasy

The player is climbing an endless tower, one precise action at a time.
Every successful floor raises the tension and the reward, inviting the player to think:

**"Just one more floor."**

## Core Gameplay Loop

1. Start a run from floor 1.
2. A horizontal marker moves smoothly across a bar.
3. A safe zone is shown inside the bar.
4. The player taps to stop the marker.
5. If the marker lands inside the safe zone, the floor is cleared.
6. The tower rises by one floor and the reward pool increases.
7. The next floor becomes harder.
8. The run should continue smoothly after a successful hit, while Cash Out remains available as an always-visible risk-management choice.
9. If the player fails a hit, the run ends unless a one-time continue is used.

## Moment-to-Moment Player Choices

On each cleared floor, the player chooses between:

- **Continue:** Attempt the next floor for higher rewards
- **Cash Out:** End the run and bank the currently accumulated coins

## Failure Rules

- Missing the safe zone ends the run
- The player loses unbanked coins unless they use a one-time rewarded continue
- Continue is only available once per run

## Reward Design

The game supports infinite floors.
Rewards should grow faster than linearly to reinforce risk.

Reference reward curve:

- Floor 1 -> 10 coins
- Floor 2 -> 25 coins
- Floor 3 -> 45 coins
- Floor 4 -> 80 coins
- Floor 5 -> 140 coins

Implementation rule for MVP:

- Use a deterministic reward function that feels close to the reference curve
- Reward totals shown during a run represent current bankable coins

## Difficulty Design

Difficulty increases every floor by adjusting:

- Safe zone width
- Marker speed
- Small visual variation

Difficulty rules for MVP:

- Early floors should feel fair and readable
- Safe zone size should shrink gradually but never become impossible
- Marker speed should rise steadily while remaining visually trackable
- Values should clamp to solo-dev-friendly constants for easy tuning

## Monetization Design

The architecture must support:

1. **Interstitial Ads**
   - Trigger every 2 to 3 runs
   - Disabled permanently by Remove Ads purchase
2. **Rewarded Ads**
   - Continue after failure
   - Double coins after run
3. **Remove Ads Purchase**
   - One-time purchase
   - Removes interstitials only
   - Rewarded ads remain optional

MVP scope:

- Implement service interfaces and local stubs
- Keep monetization hooks isolated from gameplay logic

## Progression and Meta Systems

Persistent data:

- Total coins
- Best floor
- Purchased cosmetics
- Selected cosmetic choices
- Remove ads flag

Cosmetic categories:

- Tower skins
- Timing bar skins
- Marker skins
- Background themes
- Particle effects

Cosmetics do not affect gameplay balance.

Rarity tiers:

- Common
- Rare
- Epic
- Legendary
- Mythic

Pricing philosophy:

- Cheap items create early collection wins: 200 / 500 / 900
- Medium items support short-term goals: 1500 / 3000 / 5000
- Expensive items create long-term retention goals: 8000 / 12000 / 20000 / 35000 / 50000
- A few standout aspirational cosmetics should sit in the highest price bands and act as prestige targets

Current aspirational retention items:

- Cat Icon Premium
- Golden Cat
- Holographic Cat
- Black Titanium Bar
- Galaxy Bar
- Royal Aura particles

## Screens

### HomeScreen

Must include:

- Play button
- Coins display
- Best floor display
- Shop button
- Remove Ads button

### GameScreen

Must include:

- Active Flame game view
- Current floor
- Current run coins
- Cash Out button
- Clear tap interaction feedback
- Instructional text placed in a safe HUD area that never collides with the tower silhouette
- Contextual helper copy that appears mainly in the first floors / first sessions and then gets out of the way

### GameOverScreen

Must include:

- Floors reached
- Coins earned
- Continue button when available
- Play Again button
- Double coins entry point stub

### ShopScreen

Must include:

- Cosmetic categories
- Item preview
- Rarity display
- Owned state
- Equipped state
- Affordable/locked state
- Clear price display
- Buy / equip flow
- Purchased and equipped cosmetics must persist locally
- Shop cards should feel premium, restrained, and collection-motivating

### SettingsScreen

Must include:

- Audio placeholder toggles
- Haptics placeholder toggles
- Reset/utility placeholders if needed

## Visual Direction

The visual language should feel premium, minimal, and modern.

### Style pillars

- Apple-inspired restraint
- Soft gradients
- Clean typography
- Rounded geometry
- Elegant spacing
- Smooth motion
- Subtle glow and depth

### Visual implementation notes

- Backgrounds use soft gradient palettes instead of flat fills
- Tower floors appear as rounded rectangles
- The tower starts from a compact single-floor state and grows upward only through player success
- Early floors should keep the tower visually modest so the structure feels earned instead of prebuilt
- Safe zone is highlighted with glow and contrast
- Marker is slender, smooth, and can support premium cosmetic silhouettes while staying elegant
- Timing bar skins should remain clean and readable even when using premium finishes like chrome, aurora, holographic, or black titanium
- UI cards use translucent or softly elevated surfaces
- Avoid noisy textures or dense iconography

## Motion Direction

Animation goals:

- Marker movement uses smooth constant motion
- Successful hit triggers bounce + glow
- Failure triggers quick shake
- Floor progress triggers upward movement / camera shift feel without any sense of full-screen reload
- Floor-to-floor progression should preserve visual momentum by carrying marker motion forward and easing the safe zone into its next position
- The active game surface should stay visually persistent between successful floors, with HUD feedback updating independently from the playfield
- Post-hit transitions should resolve in a short, elegant beat so the climb feels continuous rather than paused or reset
- Screen transitions use fade + scale

Motion should feel fluid and intentional, not flashy.

## Technical Architecture

Project structure:

```text
lib/
  main.dart
  game/
    one_more_floor_game.dart
    components/
      marker_component.dart
      safe_zone_component.dart
      tower_component.dart
    systems/
      floor_system.dart
      difficulty_system.dart
      reward_system.dart
  ui/
    screens/
      home_screen.dart
      game_screen.dart
      game_over_screen.dart
      shop_screen.dart
      settings_screen.dart
    widgets/
      primary_button.dart
      coin_display.dart
  services/
    ad_service.dart
    purchase_service.dart
    save_service.dart
```

Architectural rules:

- Keep gameplay rules in systems, not UI widgets
- Keep persistence and monetization in services
- Keep Flame components small and focused
- Optimize for readability and solo developer iteration speed

## MVP Feature Checklist

Version 1 must include:

- Playable marker stop gameplay
- Floor-by-floor progression
- Infinite run support
- Cash out flow
- Game over flow
- Coins persistence
- Best floor persistence
- Clean premium-feeling UI
- Stub services for ads, IAP, and shop

## Coding Standards

- Code must be modular and readable
- Add concise comments for:
  - Core game loop
  - Difficulty scaling
  - Reward calculations
- Prefer simple abstractions over over-engineering
- Keep constants centralized where practical

## Future Expansion Notes

Expected future additions:

- Real ad SDK integration
- Real in-app purchase flow
- Cosmetic selection and live application
- Audio and haptics polish
- Daily rewards / missions
- Better meta progression

## Non-Goals for MVP

- Multiplayer
- Complex tower physics
- Narrative systems
- Deep inventory systems
- Live ops backend
