# Changelog

All notable changes to Image Recipe Generator are recorded here. Versions follow semantic versioning.

## [0.2.0] - 2026-12-19

Milestone 1: inventory and matching engine, no camera.

### Added

- Engine: IngredientNormalizer (lowercase, punctuation and
  parenthetical cleanup, simple singularization, synonym table of 40+
  variants collapsing to canonical names) used identically by inventory
  items and recipe lines.
- Engine: Staples, the editable staples set with the D-007 defaults.
- Engine: RecipeMatcher and RecipeMatch. A recipe matches when every
  required ingredient is on hand or, with the staples toggle on, a
  staple. Ranking: use-first ingredients used, then fewest uncommon
  (non-staple) ingredients, then shortest time, then title. Missing
  ingredients are computed for every recipe, ready for Milestone 3.
- Engine: Ingredient JSON serialization and copyWith.
- Services: JsonFileInventoryStore, on-device JSON file storage that
  loads a missing or corrupt file as an empty inventory.
- Services: BuiltInRecipeDataSource, a 34-recipe test corpus of real
  simple recipes with full instructions, replaced by the licensed
  corpus in Milestone 2.
- App: two-tab UI. My ingredients: typed entry with synonym-aware
  suggestions, duplicate detection on the normalized name, use-first
  star, delete, staples toggle, inventory persisted on device. Cook
  now: ranked matches with the staples state stated plainly on the
  results screen (D-007).

### Verified

- scripts/check.sh green: analyzer clean in all three packages;
  engine 14 tests, services 8 tests, app 1 widget test (typed
  inventory to Cook now results, end to end with fakes).

## [0.1.0] - 2026-12-19

### Added

- Repository created (Milestone 0).
- Flutter app skeleton in app, for Android and iOS, with a structure-only home screen naming the three app areas and the milestone each arrives in.
- packages/recipe_engine: pure Dart engine package with Ingredient and Recipe data models and unit tests.
- packages/recipe_services: service interface package (RecognitionService, RecipeDataSource, InventoryStore) with interface contract tests using fakes.
- MILESTONES.md (plan v1.0.0, approved 2026-12-19) and DECISIONS.md (D-001 to D-008) as the repo canonical project documents.
- scripts/check.sh running every analyzer and test in the repo.
