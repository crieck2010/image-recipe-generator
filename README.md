# Image Recipe Generator

Photograph the ingredients you have, in your fridge, pantry, or cupboards. Image recognition identifies the ingredients, and the app suggests every recipe and meal you can cook with what you have. A parameter lets you allow buying up to a set number of additional ingredients, which unlocks near-match recipes that name exactly what to buy.

Android is built first, then Apple, from one Flutter codebase (decision D-001). Guest-first: no account is required to use the app.

## Status

Current version: v0.4.0. Milestones 0 to 3 are complete and committed:

- **Milestone 0, foundation:** repository, engine/services/UI structure, decision log, and checks.
- **Milestone 1, inventory and matching (no camera):** ingredient normalizer and matcher in the engine, inventory storage, and the Cook now UI.
- **Milestone 2, real recipe corpus:** 824 offline recipes (790 TheMealDB meals plus 34 curated recipes) behind a RecipeDataSource abstraction, with recipe detail, servings scaling, search, and diet and allergen filters.
- **Milestone 3, buy-N parameterization:** near-match recipes that name exactly which additional ingredients to buy, up to a set number.

scripts/check.sh is green across the repo: 51 tests passing in the engine, services, and app packages.

Milestone 4, image recognition, is designed and unblocked but not started: recognition sits behind the services-layer interface and will use the Gemini API, free tier for development with the owner's own photos only. Milestone 5 is the Android beta release; Milestone 6 is the Apple port.

**The project is currently paused** (since 2026-12-20). The governing plan is MILESTONES.md.

Verification limit, stated plainly: an Android debug APK build has not yet succeeded on the Linux VM where development takes place. That VM's egress proxy breaks the Java HTTP tunneling the Gradle wrapper and the Android SDK manager use to download their distributions, and the Gradle daemon socket dispatch fails there; both are VM environment faults, not project faults, and the analyzer and test verification above is unaffected. The first APK build is expected to run on a normal development machine: flutter build apk --debug, per the Build section below. This note is removed when an APK build has actually been observed.

## Structure

Engine and UI split, per decision D-002. Three layers, strictly separated:

- **packages/recipe_engine**: pure Dart core engine. Ingredient and recipe data models, ingredient normalization, and recipe matching and ranking. Zero UI framework imports, importable and testable standalone. Nothing in the engine imports the services layer or Flutter.
- **packages/recipe_services**: service interfaces only. Image recognition, recipe data access, and inventory storage each sit behind an interface, so a provider can be swapped without touching the engine or the UI.
- **app**: the thin Flutter UI. Camera, inventory review, recipe lists, recipe detail, settings. No matching logic lives in the UI.

## Project documents

- MILESTONES.md: the milestone plan, approved v1.0.0 on 2026-12-19. This repo copy is canonical; the Google Drive copy (Software Development / Image Recipe Generator / Planning) is the milestone-boundary snapshot.
- DECISIONS.md: the decision log, D-001 to D-010. This repo copy is canonical, same snapshot arrangement.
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
