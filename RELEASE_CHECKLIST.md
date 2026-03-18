# One More Floor Release Checklist

This checklist is for internal release testing readiness of the MVP.
It assumes the current scope from `GAME_SPEC.md`: playable core loop, persistence, stubbed monetization, cosmetics, and retention systems.

## Current Audit Summary

### Ready enough for internal testing

- Core gameplay loop is implemented and playable.
- Floor progression, hit quality, reward accumulation, and cash out flow are present.
- Best floor and coins persist locally.
- Shop cosmetics persist and affect visuals only.
- Daily missions, achievements, and login streak are implemented.
- `flutter analyze` and `flutter test` are currently passing.

### Known weak spots

- Ads are still stubbed in [lib/services/ad_service.dart](/Users/matheussampaio/Documents/Pessoal/Projetos/One More Floor/lib/services/ad_service.dart).
- Remove Ads purchase is still stubbed in [lib/services/purchase_service.dart](/Users/matheussampaio/Documents/Pessoal/Projetos/One More Floor/lib/services/purchase_service.dart).
- Settings remain placeholder-only and are not persisted in [lib/ui/screens/settings_screen.dart](/Users/matheussampaio/Documents/Pessoal/Projetos/One More Floor/lib/ui/screens/settings_screen.dart).
- Audio and haptics behavior are not implemented, even though toggles are shown.
- There is no real crash reporting / production analytics backend yet.
- Manual device-level performance and install verification still need to be done.

## Gameplay Verification

- [ ] First launch opens successfully and reaches Home without visual glitches.
- [ ] First-run onboarding appears once, advances correctly, and does not block play.
- [ ] Marker movement feels smooth and continuous on a real device.
- [ ] Safe / Great / Perfect / Fail results feel readable and match bar position.
- [ ] Run auto-continues after successful hits without looking like a reload.
- [ ] `Cash Out` is visible when run coins are available and banks the correct amount.
- [ ] Failure ends the run correctly and opens Game Over.
- [ ] Rewarded continue is offered only once per run.
- [ ] Double coins flow adds the correct bonus amount only once.
- [ ] Difficulty feels fair on early floors and meaningfully harder by mid floors.
- [ ] Late floors remain readable and do not feel impossible due to tuning bugs.

## Save / Load Verification

- [ ] Total coins persist after app restart.
- [ ] Best floor persists after app restart.
- [ ] Purchased cosmetics persist after app restart.
- [ ] Selected active cosmetics persist after app restart.
- [ ] Remove Ads flag persists after app restart.
- [ ] Onboarding completion persists and does not replay after completion.
- [ ] Daily mission state refreshes correctly across day changes.
- [ ] Login streak behaves correctly on same day, next day, and missed day cases.

## Ads Verification

- [ ] Interstitial cadence behaves as expected across multiple runs.
- [ ] Rewarded continue path returns to the run correctly.
- [ ] Rewarded double-coins path grants the intended amount.
- [ ] Ad-related buttons disable correctly while actions are in progress.
- [ ] Stubbed flows are clearly understood by internal testers as non-production behavior.

## Remove Ads Flow Verification

- [ ] Remove Ads button is visible on Home before purchase.
- [ ] Remove Ads purchase updates state immediately.
- [ ] Interstitials stop appearing after Remove Ads is owned.
- [ ] Rewarded ads remain available after Remove Ads is owned.
- [ ] Home screen reflects the owned state correctly after restart.

## Mission And Shop Verification

- [ ] Daily missions progress on the correct gameplay events.
- [ ] Mission rewards are granted exactly once per completion.
- [ ] Achievements unlock on the intended milestones.
- [ ] Streak rewards are added only once per day.
- [ ] Shop items cannot be bought without enough coins.
- [ ] Buying an item deducts the correct amount.
- [ ] Bought item becomes owned and selectable immediately.
- [ ] Active tower skin, background theme, and particle effect all apply in gameplay.

## Performance Checks

- [ ] Cold app launch is acceptable on at least one low/mid-tier device.
- [ ] First transition from Home to Game is smooth.
- [ ] Repeated short runs do not visibly stutter after several minutes.
- [ ] No obvious memory growth or hitching during repeated Game Over / replay loops.
- [ ] Flame scene remains smooth while onboarding and debug-disabled production UI overlays are present.
- [ ] App stays responsive when backgrounded and resumed.

## UI Consistency Checks

- [ ] Home, Game, Game Over, Shop, and Settings feel visually cohesive.
- [ ] Button hierarchy is clear and consistent across screens.
- [ ] Cards, shadows, glow, and gradients feel intentionally matched.
- [ ] Typography hierarchy is consistent across titles, subtitles, and body copy.
- [ ] Text remains readable on smaller phones.
- [ ] No clipped panels, overlapping text, or broken spacing in portrait layout.
- [ ] Debug-only overlay does not appear in release builds.

## Blockers For A First Public Release

### Blocker 1: Monetization is not production-real

- Ads are simulated delays, not real interstitial/rewarded providers.
- Remove Ads purchase is simulated, not real billing.
- This is the biggest blocker if the public release is expected to validate monetization behavior.

### Blocker 2: Settings screen exposes non-functional product controls

- Music and haptics toggles imply functionality that does not exist yet.
- For a public build, this weakens trust and can create bug reports from expected behavior mismatch.

### Blocker 3: No device-level release verification is captured yet

- The repo has strong unit/widget coverage, but no recorded install/build/device smoke checklist.
- A first public release should not rely on simulator-only confidence.

## Smallest Fix Set Before External Testing

1. Replace stubbed ad and purchase services with real provider integrations or temporarily hide monetization entry points from public builds.
2. Either persist and honor settings toggles, or remove/hide the Settings options until they are real.
3. Run manual smoke tests on at least one Android device and one iPhone, covering 10 to 20 repeated runs, background/resume, and restart persistence.
4. Verify release builds do not expose debug-only tools or development logging.
5. Add one short internal test pass focused only on economy sanity:
   - short run cash out
   - fail after a good run
   - continue once
   - double coins once
   - buy one cosmetic

## Recommendation

Current state is suitable for internal release testing and structured QA.
Current state is not yet suitable for a first public release if public testers are expected to exercise real monetization or trust the Settings screen as production-complete.
