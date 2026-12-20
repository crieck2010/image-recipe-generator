# Changelog

All notable changes to Image Recipe Generator are recorded here. Versions follow semantic versioning.

## [0.4.0] - 2026-12-20

### Added
- Milestone 3, the buy-N parameterization: a "Willing to buy up to N
  ingredients" control on the Cook now tab (0 to 5, default 0). With
  N above 0, a second results group shows recipes missing 1 to N
  ingredients, ranked fewest missing first, each card naming its
  missing ingredients.
- Engine: RecipeMatcher.nearMatches with the same staples handling as
  full matching; RecipeMatch now also carries the missing ingredients
  in the recipe's own words for display.
- Shopping list: add a near match's missing ingredients from its
  card, across as many recipes as you like; the list deduplicates,
  names the recipes each item unlocks, persists on device
  (JsonFileShoppingListStore behind a ShoppingListStore interface),
  and copies out as plain text. Basket icon in the app bar with a
  count badge.
- Tests: 51 total (33 engine, 16 services, 2 app widget), including
  the milestone's done-when scenario as an engine test (N of 2 on a
  known inventory returns exactly the recipes missing 1 or 2, with
  the correct items) and a widget test driving the whole flow.

### Noted
- Substitutions: neither corpus carries substitution data
  (TheMealDB has no substitution field; the curated corpus defines
  none), so v1 displays no substitutions, per the milestone's "where
  the corpus carries them" condition. Nothing is ever silently
  swapped in a recipe.
- Load failures in the app now degrade to an empty state instead of
  an endless loading spinner.

## [0.3.0] - 2026-12-19

Milestone 2: real recipe corpus (TheMealDB, decision D-009) and the
recipe detail screen.

### Added

- Corpus: tools/fetch_mealdb.py pulls the full TheMealDB database
  through the official API (development test key) and bundles it as
  app/assets/recipes_mealdb.json: 790 meals, about 1.7 MB. Combined
  with the 34 curated recipes through CompositeRecipeDataSource, the
  app now matches against 824 recipes, fully offline.
- Services: MealDbParser and MealDbDataSource (TheMealDB records to
  engine recipes, measures split by the engine MeasureParser, category
  mapped to meal type, source URL kept for attribution) and
  CompositeRecipeDataSource (merge with id dedupe, first source wins).
- Engine: MeasureParser (fractions, mixed numbers, unicode fractions,
  attached units; ranges and vague measures keep their raw text) and
  formatQuantity. RecipeScaler (scale by factor or to target servings,
  D-008). RecipeFilter with title search, maximum time, meal type,
  vegetarian and vegan (DietClassifier: category trusted, otherwise
  computed from ingredients), and eight allergen exclusion sets
  (Allergens), all computed from ingredient lists and labeled in the
  UI as ingredient-based, not certified allergen data. Recipe gains
  optional category and sourceUrl fields.
- App: Cook now gains search, meal type and maximum time chips,
  vegetarian and vegan filters, allergen exclusion chips with a plain
  disclaimer, and a shown-of-total count. Recipe detail screen:
  servings stepper (or multiplier chips when the recipe states no
  servings), scaled ingredient quantities, numbered method steps, and
  TheMealDB attribution on the results screen and on each of its
  recipe pages.

### Coverage, stated honestly

- TheMealDB states no cooking times and no servings for any of its
  790 recipes. The maximum time filter therefore only bites on the
  curated recipes, and TheMealDB recipes scale by multiplier. All 790
  have complete ingredient lists and instructions (verified by parsing
  the real bundled corpus through the production parser and matcher).
- TheMealDB's own counter says 793 meals; enumeration by first letter
  through the official API yields 790. The bundled corpus is the 790.

### Verified

- scripts/check.sh green: analyzer clean in all three packages;
  engine 27 tests, services 14 tests, app 1 widget test (now covering
  detail navigation and servings scaling end to end).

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
