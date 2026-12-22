# Image Recipe Generator: Milestone Plan

**Title:** Image Recipe Generator — Milestone Plan
**Version:** v1.0.1
**Date:** 2026-12-19 (261219)
**Author:** Muse, from Charlie Rieck's concept brief of 2026-12-19
**Status:** Approved by Charlie Rieck on 2026-12-19. This is the governing milestone plan. Building proceeds one milestone at a time under the milestone build loop, each item reviewed by Charlie before the next begins.
**Canonical location:** This repository (MILESTONES.md), per the Documentation Standard rule that the git repo is canonical for active code project living documents. The Google Drive copy (Software Development / Image Recipe Generator / Planning) is the milestone-boundary snapshot.
**Supersedes:** v0.1.0-draft (2026-12-19).
**Slug:** image-recipe-generator-milestones

## 1. Purpose

This document organizes Charlie's concept into milestones, features, and sub-features, ordered by dependency, for build under the milestone build loop: build one item, Charlie reviews, commit, update reference documents in the same cycle, then the next item.

The app concept, in Charlie's words as briefed on 2026-12-19: the user takes pictures of the ingredients they have, in the fridge, pantry, or cupboards. Image recognition identifies the different ingredients. The app then develops and suggests all possible recipes and meals that can be cooked with the ingredients the user has. Parameterization is offered: the user can say they are willing to go buy a set amount of additional ingredients, and the app then also shows recipes that become possible with those additions. The app is downloadable on Android and Apple devices. Android is built first, then Apple.

This document does not govern visual design, pricing, or store listing copy. Those get their own documents when Charlie directs them.

## 2. Product shape and technical recommendations

Charlie delegated the technical underpinnings to Muse as technical expert (2026-12-19). The recommendations below were approved by Charlie with this plan on 2026-12-19 and are governing decisions for the build, recorded in the project decision log as D-001 to D-007. Changing any of them takes a new version of this plan and a decision log entry.

**Recommendation T1, one codebase for Android and iOS: Flutter.** Build the mobile app in Flutter (Dart) so the Android build and the later Apple build share one codebase. Building Android first and then porting a native Android app to iOS would mean writing the app twice. Flutter is the recognized best practice for a solo developer shipping the same app to both stores, and its camera and machine learning plugin ecosystem covers what this app needs.

**Recommendation T2, engine and UI split, per Charlie's standing software methodology.** Three layers, strictly separated:

1. **Core engine (pure Dart package, zero UI imports, testable standalone):** ingredient normalization, the ingredient and recipe data models, and the recipe matching and ranking logic.
2. **Services layer:** image recognition, recipe data access, and local storage, each behind an interface the engine does not depend on.
3. **Thin UI layer (Flutter widgets):** camera, inventory review, recipe lists, recipe detail, and settings. No matching logic lives in the UI.

This split is what makes the iOS port cheap, makes the matching logic testable without a phone, and lets the image recognition provider be swapped without rewriting the app.

**Recommendation T3, recognition is a suggestion, never the truth.** Image recognition is probabilistic. The app always shows the recognized ingredient list for the user to confirm, remove, and add to before any recipe matching runs. A recognition result is never fed silently into matching. This is the single most important design rule in the app: a wrong ingredient list produces wrong recipes and destroys trust in one use.

**Recommendation T4, recognition provider behind an interface, cloud first.** For version 1, use a cloud vision model through the services layer, because packaged goods, produce in bags, and items on crowded shelves are hard for small on-device labelers. Keep the provider swappable so an on-device option (for example Google ML Kit) can be added later for speed, cost, or offline use. Provider choice, cost per scan, and privacy terms are UNVERIFIED at this draft and are settled in Milestone 4 against live pricing and terms.

**Recommendation T5, recipe data from a licensed or open dataset first, not generated recipes.** Matching only works as well as the recipe corpus. Start with an openly licensed recipe dataset loaded into a local corpus for the prototype, and evaluate commercial recipe application programming interfaces (APIs, for example Spoonacular or Edamam) for the release version. Costs and license terms are UNVERIFIED at this draft and are settled in Milestone 2. Recipes invented by a language model at runtime are excluded from version 1: quantities and food safety steps cannot be trusted without a real source recipe behind them.

**Recommendation T6, guest first, no account in version 1.** The app works with no sign-up. Inventory lives on the device. Accounts, sync, and cloud inventory are post-version-1 items, parked in Section 7.

**Recommendation T7, staples toggle.** Every kitchen is assumed to have some staples. A settings toggle, on by default, treats a short editable staples list (salt, black pepper, cooking oil, butter, flour, sugar, common dried spices) as always on hand, and says so plainly on the results screen. Without this, almost no real recipe ever fully matches and the app looks broken.

## 3. Core user flow

1. User photographs the fridge, pantry, and cupboards. Multiple photos, retakes allowed.
2. Recognition returns a candidate ingredient list, with a confidence indication per item.
3. User reviews the list: confirms, deletes wrong items, adds missed items, and can type or dictate additions. This reviewed list is the inventory.
4. Engine matches the inventory against the recipe corpus.
5. Results screen, in two groups: **Cook now** (every ingredient on hand, counting staples per the toggle) and, when the buy parameter is above zero, **With N more ingredients** (recipes missing no more than the number the user set), each such recipe naming exactly what to buy.
6. User opens a recipe: ingredients with quantities, which ones they have and which to buy, step by step instructions, servings, and time.
7. Optional: the missing items across chosen recipes collect into a shopping list.

## 4. Milestones

Build order is dependency order. Each milestone is one reviewable unit under the milestone build loop; any milestone that proves too large gets split in this document before building starts on it.

### Milestone 0: Foundation and decisions

- Git repository created, with the engine, services, and UI structure of Recommendation T2, a README, semantic versioning, and a changelog.
- This milestone plan approved by Charlie and issued as v1.0.0. Done 2026-12-19.
- Decision log started. Decisions recorded at approval: T1 to T7, as D-001 to D-007.
- One command Android debug build runs on an emulator.
- **Done when:** the empty structured app builds and runs, and Charlie has approved this plan.
- **Status, 2026-12-19:** Repository, engine/services/UI structure, README, changelog, and decision log are done and committed. Analyzer and full test suite pass (scripts/check.sh). The Android debug build and emulator run are not yet observed: the Linux VM used for the skeleton build cannot run them (egress proxy breaks the Gradle wrapper and SDK manager downloads, Gradle daemon socket dispatch fails, and the VM has no emulator virtualization support). This item stays open until an APK build is observed on a normal development machine, and the repo README carries the same note.

### Milestone 1: Inventory and matching engine, no camera

- Ingredient data model: name, normalized name, synonyms (for example scallion and green onion are one ingredient), category, and perishable flag.
- Manual inventory entry: add, remove, and edit ingredients by typing, with synonym aware search. This is also the correction path recognition will use later, so it is built first and built well.
- Local on-device storage of the inventory.
- Matching engine v1: a recipe matches when every required ingredient is in the inventory or in the staples set. Ranking: fewest uncommon ingredients first, then shortest time.
- Results screen showing Cook now recipes from a small built-in test corpus of about 30 recipes.
- Engine unit tests covering normalization, synonym handling, staples handling, and matching.
- **Done when:** typing a realistic inventory produces correct Cook now results against the test corpus, and the engine test suite passes.
- **Status, 2026-12-19:** Built and verified. Normalizer with synonym table, staples set, and matcher are in the engine with 14 engine tests; the JSON file inventory store and a 34-recipe built-in corpus are in services with 8 tests, including an end-to-end realistic-inventory match test; the app has the two-tab inventory and Cook now UI with a passing end-to-end widget test. Ranking runs use-first ingredients first (D-008), then fewest uncommon ingredients, then shortest time. scripts/check.sh is fully green. Delivered as app version 0.2.0 (see CHANGELOG). Approved by Charlie and committed 2026-12-19.

### Milestone 2: Real recipe corpus and recipe detail

- Recipe corpus: TheMealDB, bundled into the app behind the RecipeDataSource interface (decision D-009, OQ-3 closed), with the project's own curated recipes as the standing supplement. License and cost are recorded in the decision log: free test key for development, one GBP 10 lifetime supporter payment before any public or store release, TheMealDB credited in the app.
- Ingredient lines from real recipes normalized into the engine ingredient model, with quantities and units preserved for display.
- Recipe detail screen: quantities, servings, time, step by step instructions, and source attribution where the license requires it.
- Search and basic filters on results: maximum time, and meal type (breakfast, lunch, dinner, snack).
- **Done when:** a realistic typed inventory returns real, cookable recipes with complete instructions, and corpus size and coverage are reported honestly in this document.
- **Status, 2026-12-19:** Built and verified. Corpus: 790 TheMealDB meals bundled as an app asset (tools/fetch_mealdb.py, official API, development test key) plus the 34 curated recipes, 824 total, matched fully offline through a composite data source. Detail screen with servings scaling (stepper when servings are stated, multiplier otherwise), numbered steps, and TheMealDB attribution shipped. Filters shipped: title search, meal type, maximum time, vegetarian and vegan, and eight allergen exclusion sets, all computed from ingredient lists and labeled as ingredient-based, not certified allergen data. Coverage, honestly: TheMealDB states no cooking times and no servings for any of its 790 recipes, so the time filter only bites on the curated recipes and TheMealDB recipes scale by multiplier; all 790 have complete ingredients and instructions, verified by parsing the real bundled corpus through the production parser and matcher (a 21-item sample inventory returns real matches). TheMealDB's own counter says 793 meals; enumeration by first letter yields 790, and 790 is what is bundled. scripts/check.sh fully green: engine 27 tests, services 14 tests, app 1 widget test. Delivered as app version 0.3.0 (see CHANGELOG). Approved by Charlie and committed 2026-12-20.

### Milestone 3: Parameterization, buy N more ingredients

- The parameter Charlie specified: a control on the results screen, **Willing to buy up to N ingredients**, N from 0 to 5, default 0.
- With N above zero, a second results group appears: recipes missing between 1 and N ingredients, ranked by fewest missing first, each card naming its missing ingredients.
- Shopping list: user can collect the missing ingredients from one or more chosen recipes into one list, viewable in the app and shareable as plain text.
- Substitutions are displayed where the corpus carries them (for example lemon juice for lime juice), clearly marked as substitutions, never silently swapped.
- **Done when:** setting N to 2 on a known test inventory returns exactly the recipes missing 1 or 2 ingredients, each with the correct missing items, and the shopping list matches the chosen recipes.

Status (2026-12-20): built as app version 0.4.0. nearMatches in the
engine (fewest missing first, then the usual ranking signals), the
buy-N control and second results group on Cook now, and a persistent
shopping list behind a ShoppingListStore interface with plain-text
copy-out. 51 tests green, including the done-when scenario as an
engine test and a full widget flow. Substitutions: neither corpus
carries substitution data (TheMealDB has no substitution field, the
curated corpus defines none), so none are displayed, per this
milestone's own condition; nothing is silently swapped. Approved by Charlie and committed 2026-12-20.

### Milestone 4: Image recognition

- Camera capture inside the app plus pick from photo library. Multiple photos per scan session (fridge, pantry, cupboards as separate photos).
- Services layer integration with the recognition provider selected under Recommendation T4, behind its interface, with the provider, cost per scan, and privacy terms recorded in the decision log before build.
- Review screen per Recommendation T3: recognized items listed with confidence, low confidence items flagged, one tap to remove, and the Milestone 1 manual entry path for additions and corrections. The reviewed list, not the raw recognition output, becomes the inventory.
- Failure handling: a failed or empty recognition result says so plainly and drops the user into manual entry. It never invents ingredients.
- A small fixed test set of real kitchen photos, agreed with Charlie, used to measure recognition accuracy honestly before this milestone is called done.
- **Done when:** the photo to inventory to recipes flow works end to end on the test photo set, and the measured recognition accuracy on that set is recorded in this document, whatever the number is.

Provider ruled 2026-12-20 (D-010, OQ-2 closed): the Gemini API, Flash-Lite class, per the recognition provider comparison v1.0.0 in Drive Specs. Development on the free tier with our own test photos only; paid-tier key before any public release; no purchase yet. The RecognitionService interface stays provider-neutral so an on-device ML Kit implementation can be added later behind the same interface (Charlie's instruction, recorded in D-010).

Test photo set received 2026-12-21: 7 of Charlie's own fridge, pantry, and freezer photos, with a ground-truth manifest confirmed correct by Charlie the same day (test-photo-set/MANIFEST.md in this repo; the photo files are held locally pending his ruling on committing personal photos to a public repo). The set includes two framings of the same fridge shelf as a consistency pair, plus deliberate hard cases: a lidded pot and a paper bag with unknown contents, and a non-food distractor. Next step before any M4 code: the Milestone 4 spec sheet, per the project's spec-before-code rule.

### Milestone 5: Android beta release

- Signed Android build, versioned, with a changelog entry.
- Google Play internal testing track: Charlie and invited testers install the downloadable app.
- Privacy policy page and store listing draft, as separate documents Charlie approves before anything is submitted. Nothing is published under Charlie's account without his approval.
- Crash and error reporting that does not include user photos.
- **Done when:** a tester can install the app from the Play internal track, scan a fridge, and cook from a result, with no step performed by the developer on the tester's behalf.

### Milestone 6: Apple port and release

- iOS build from the same Flutter codebase. Expected new work is limited to Apple signing, camera permission wording, and store requirements, because of Recommendation T1.
- TestFlight beta, then App Store submission after Charlie approves the listing and privacy documents.
- **Done when:** the iOS app passes TestFlight review and delivers the same Milestone 1 to 4 behavior as Android, verified against the same test inventory and photo set.

## 5. Suggestions from Muse, for Charlie to rule on

Charlie invited suggestions (2026-12-19). By approving this plan on 2026-12-19, Charlie adopted Suggestions 1 to 3 into version 1 at the milestones named, and Suggestions 4 to 6 as parked items in Section 7. Suggestion 7 (monetization) remains open as OQ-6.

1. **Allergy and diet filters (recommended for version 1, inside Milestone 2):** filters for common allergens and for vegetarian and vegan. A recipe suggestion that ignores a stated allergy is a safety problem, not a preference problem, so this is the one suggestion Muse pushes to include early.
2. **Use first ranking (recommended for version 1, inside Milestone 1 ranking):** perishable ingredients the user marks as needing use soon float their recipes higher. This is the highest value ranking signal after basic matching and costs little.
3. **Servings scaling (recommended for version 1, inside Milestone 2):** quantities scale to a servings selector on the recipe detail screen.
4. **Barcode scan as a second input (post version 1, parked):** scanning packaged goods is more reliable than photo recognition for those items, but it is a second input system. Parked until the photo flow is proven.
5. **Expiry tracking and reminders (post version 1, parked):** useful, but it needs dates the photos cannot provide, so it depends on manual entry habits the app has not earned yet.
6. **Nutrition estimates (post version 1, parked):** depends on the recipe data source carrying nutrition data, which Milestone 2 will establish.
7. **Monetization (undecided, recorded as Open Question 6):** free with a scan limit, one time unlock, or subscription are all open. No monetization code is written until Charlie rules.

## 6. Open questions

Each question names its owner and the milestone it blocks. Questions do not block drafting this plan; they block the milestone named.

1. **OQ-1, App name.** Image Recipe Generator is the working project name and the chat name. A store name is needed before Milestone 5. Owner: Charlie. Blocks: Milestone 5.
2. **OQ-2, Recognition provider and budget.** Which cloud vision provider, and what cost per scan is acceptable? Owner: Charlie, on Muse's priced comparison. Blocks: Milestone 4.
3. **OQ-3, Recipe data source. CLOSED 2026-12-19 by decision D-009:** TheMealDB, bundled into the app behind the RecipeDataSource interface, with the project's own curated recipes as the standing supplement. Basis: recipe data source comparison v1.0.0 (Drive, Specs folder). No purchase yet: the free test key covers development; the GBP 10 lifetime supporter subscription is taken before any public or store release.
4. **OQ-4, Quantities from photos.** A photo shows presence, not amount. Version 1 treats an ingredient as on hand in sufficient quantity and says so on the results screen. Is that acceptable for version 1? Owner: Charlie. Blocks: Milestone 1 acceptance wording only.
5. **OQ-5, Photo privacy.** Photos leave the device only to the recognition provider, are not stored by the app after the scan, and are never used for training by us. The provider's own retention terms are part of the OQ-2 comparison. Owner: Charlie to confirm the policy. Blocks: Milestone 4.
6. **OQ-6, Monetization model.** See Suggestion 7. Owner: Charlie. Blocks: nothing in version 1 unless Charlie rules otherwise.
7. **OQ-7, Project document colors.** This document uses the Personal scheme until Charlie assigns the project its own calendar and document colors. Owner: Charlie. Blocks: nothing.

## 7. Parked items

Parked means recorded and deliberately not built, until Charlie's word. Listing an item here authorizes nothing.

- User accounts, cloud sync, and shared household inventories.
- Barcode scanning (Suggestion 4).
- Expiry tracking and reminders (Suggestion 5).
- Nutrition estimates (Suggestion 6).
- Meal planning across a week, and grocery store ordering integrations.
- On-device recognition as the primary path (kept as a services layer option under Recommendation T4).

## 8. Risks, stated plainly

- **Recognition accuracy is the product risk.** Crowded shelves, occluded items, and look alike produce are where recognition fails. Recommendation T3 (mandatory user review) is the mitigation, and Milestone 4 measures accuracy honestly instead of assuming it.
- **Recipe corpus quality is the quiet risk.** A large corpus with badly parsed ingredient lines matches worse than a smaller clean one. Milestone 2 reports coverage honestly for this reason.
- **Recurring cost risk.** Cloud recognition and commercial recipe APIs charge per use. A free app with per scan costs and no monetization ruling (OQ-6) loses money per user. This must be priced before Milestone 5, not after.
- **Store review risk.** Both stores scrutinize food and health claims. Version 1 makes no health claims, and allergy filters are labeled as aids, not guarantees.

## 9. Date and Version History

| Version | Date | Author | Change |
|---|---|---|---|
| v1.0.0 | 2026-12-19 | Muse | Approved by Charlie Rieck on 2026-12-19. Recommendations T1 to T7 become governing decisions D-001 to D-007 in the project decision log. Suggestions 1 to 3 adopted into version 1; Suggestions 4 to 6 parked; Suggestion 7 remains open as OQ-6. Milestone 0 plan approval item marked done. |
| v1.0.1 | 2026-12-19 | Muse | OQ-3 closed by Charlie's ruling (decision D-009): TheMealDB bundled corpus named in Milestone 2 and in the OQ-3 entry. No other content changed. |
| v0.1.0-draft | 2026-12-19 | Muse | First draft, from Charlie's concept brief of 2026-12-19 in the image recipe generator chat. Concept, core flow, technical recommendations T1 to T7, Milestones 0 to 6, suggestions, open questions, parked items, and risks recorded. Awaiting Charlie's approval, changes, or rulings on the open questions. |

Project: Image Recipe Generator · Scheme: Personal #16a765 / Secondary #3c4043 / Tertiary #f9ab00 · Doc ID: 261219_image-recipe-generator-milestones_v1.0.1 | 2026-12-19
