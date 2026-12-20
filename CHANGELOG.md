# Changelog

All notable changes to Image Recipe Generator are recorded here. Versions follow semantic versioning.

## [0.1.0] - 2026-12-19

### Added

- Repository created (Milestone 0).
- Flutter app skeleton in app, for Android and iOS, with a structure-only home screen naming the three app areas and the milestone each arrives in.
- packages/recipe_engine: pure Dart engine package with Ingredient and Recipe data models and unit tests.
- packages/recipe_services: service interface package (RecognitionService, RecipeDataSource, InventoryStore) with interface contract tests using fakes.
- MILESTONES.md (plan v1.0.0, approved 2026-12-19) and DECISIONS.md (D-001 to D-008) as the repo canonical project documents.
- scripts/check.sh running every analyzer and test in the repo.
