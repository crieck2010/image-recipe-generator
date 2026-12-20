# Image Recipe Generator

Photograph the ingredients you have, in your fridge, pantry, or cupboards. Image recognition identifies the ingredients, and the app suggests every recipe and meal you can cook with what you have. A parameter lets you allow buying up to a set number of additional ingredients, which unlocks near-match recipes that name exactly what to buy.

Downloadable on Android and Apple. Android is built first, then Apple, from one Flutter codebase (decision D-001).

## Status

Milestone 0, app skeleton. The structure below exists and is verified: on 2026-12-19, scripts/check.sh passed clean (analyzer with no issues and all tests green in the engine package, the services package, and the app). No feature is built yet: inventory and matching arrive in Milestone 1, the real recipe corpus in Milestone 2, the buy-more parameter in Milestone 3, and image recognition in Milestone 4. The governing plan is MILESTONES.md.

Verification limit, stated plainly: an Android debug APK build has not yet succeeded on the Linux VM where the skeleton was built. That VM's egress proxy breaks the Java HTTP tunneling the Gradle wrapper and the Android SDK manager use to download their distributions, and the Gradle daemon socket dispatch fails there; both are VM environment faults, not project faults, and the analyzer and test verification above is unaffected. The first APK build is expected to run on a normal development machine: flutter build apk --debug, per the Build section below. This note is removed when an APK build has actually been observed.

## Structure

Engine and UI split, per decision D-002. Three layers, strictly separated:

- **packages/recipe_engine**: pure Dart core engine. Ingredient and recipe data models, ingredient normalization, and recipe matching and ranking. Zero UI framework imports, importable and testable standalone. Nothing in the engine imports the services layer or Flutter.
- **packages/recipe_services**: service interfaces only. Image recognition, recipe data access, and inventory storage each sit behind an interface, so a provider can be swapped without touching the engine or the UI.
- **app**: the thin Flutter UI. Camera, inventory review, recipe lists, recipe detail, settings. No matching logic lives in the UI.

## Project documents

- MILESTONES.md: the milestone plan, approved v1.0.0 on 2026-12-19. This repo copy is canonical; the Google Drive copy (Software Development / Image Recipe Generator / Planning) is the milestone-boundary snapshot.
- DECISIONS.md: the decision log, D-001 to D-008. This repo copy is canonical, same snapshot arrangement.
- CHANGELOG.md: release history, semantic versioning.

## Checks

Run every analyzer and test in the repo:

```sh
./scripts/check.sh
```

## Build

Android debug build (requires the Android SDK, see flutter doctor):

```sh
cd app
flutter build apk --debug
```

## Working method

Milestone build loop: build one milestone item, review, commit, update MILESTONES.md and DECISIONS.md in the same cycle, then the next item. One feature, one commit.
