# Image Recipe Generator: Decision Log

**Title:** Image Recipe Generator — Decision Log
**Version:** v1.2.0
**Date:** 2026-12-20 (261220)
**Author:** Muse
**Status:** Living document, approved decisions of record. New decisions are added by a new version of this log, never by editing a filed version in place.
**Canonical location:** This repository (DECISIONS.md), per the Documentation Standard rule that the git repo is canonical for active code project living documents. The Google Drive copy (Software Development / Image Recipe Generator / Planning) is the milestone-boundary snapshot.
**Supersedes:** None. This is the first version of this family.
**Slug:** image-recipe-generator-decision-log

## Decisions

All decisions below were made by Charlie Rieck on 2026-12-19, by approving the milestone plan v1.0.0, which carried technical recommendations T1 to T7 from Muse. Charlie delegated the technical underpinnings to Muse as technical expert and approved the plan as presented.

| ID | Date | Decision | Source |
|---|---|---|---|
| D-001 | 2026-12-19 | One codebase for Android and iOS: Flutter (Dart). Android built first, Apple second, from the same codebase. | Plan T1 |
| D-002 | 2026-12-19 | Engine and UI split in three layers: pure Dart core engine (ingredient normalization, data models, matching and ranking, zero UI imports), a services layer (recognition, recipe data, storage, each behind an interface), and a thin Flutter UI layer. | Plan T2 |
| D-003 | 2026-12-19 | Recognition is a suggestion, never the truth: the user always reviews, corrects, and confirms the recognized ingredient list before matching runs. No silent matching on raw recognition output. | Plan T3 |
| D-004 | 2026-12-19 | Recognition provider: cloud first, behind a swappable services interface. Provider, cost per scan, and privacy terms are settled at Milestone 4 (OQ-2 and OQ-5) and recorded here when ruled. | Plan T4 |
| D-005 | 2026-12-19 | Recipe data from a real licensed or open dataset or a commercial recipe API. No runtime language model invented recipes in version 1. Source settled at Milestone 2 (OQ-3) and recorded here when ruled. | Plan T5 |
| D-006 | 2026-12-19 | Guest first: no user account in version 1. Inventory lives on the device. Accounts and sync are parked. | Plan T6 |
| D-007 | 2026-12-19 | Staples toggle, on by default: a short editable staples list (salt, black pepper, cooking oil, butter, flour, sugar, common dried spices) counts as always on hand, and the results screen says so plainly. | Plan T7 |
| D-008 | 2026-12-19 | Suggestions adopted into version 1: allergy and diet filters (Milestone 2), use first ranking for perishables (Milestone 1), and servings scaling (Milestone 2). Suggestions parked: barcode scanning, expiry tracking, and nutrition estimates. Monetization remains open as OQ-6. | Plan Section 5 |
| D-009 | 2026-12-19 | Recipe data source (OQ-3 closed): TheMealDB, bundled into the app behind the RecipeDataSource interface as the Milestone 2 corpus, with the project's own curated recipes (the Milestone 1 approach) as the standing supplement filling gaps over time. Basis: the recipe data source comparison v1.0.0 (Drive, Specs folder). TheMealDB is the only candidate passing all four hard tests: its license allows storing and shipping the data, the cost is one GBP 10 lifetime supporter payment instead of a monthly meter, its ingredient fields are structured, and it supports offline guest-first operation. Accepted trade-off, recorded plainly: 793 recipes. No purchase yet, by Charlie's ruling the same day: the free test key covers development, and the supporter subscription is taken before any public or store release. The app credits TheMealDB as the data source, as its paid terms require. | Charlie's ruling on the OQ-3 comparison, 2026-12-19 |

| D-010 | 2026-12-20 | Recognition provider (OQ-2 closed): the Gemini API, Flash-Lite class model, behind the existing RecognitionService interface. Basis: the recognition provider comparison v1.0.0 (Drive, Specs folder). Deciding test: output fit. Gemini is the only candidate that returns a structured ingredient list the review screen can use directly; the classical label APIs (Google Cloud Vision, Amazon Rekognition, Azure Vision) return generic scene vocabulary, and Clarifai's food model returns dish-level concepts at higher cost with murkier data terms. Conditions ruled by Charlie: (1) development uses the free tier with our own test photos only, because free-tier content may be used to improve Google's products and may be read by human reviewers; no end-user photo ever goes to the free tier; (2) before any public or store release, the app switches to a paid-tier key (about USD 0.30 per 1,000 scans at December 2026 rates; paid-tier content is not used for training). No purchase yet. (3) The architecture keeps the on-device path open, per Charlie's instruction the same day: the RecognitionService interface stays provider-neutral (no Gemini-specific types in the interface or the engine), so an on-device ML Kit implementation can be added later behind the same interface for speed, cost, or offline use. | Charlie's ruling on the OQ-2 comparison, 2026-12-20 |

## Open decisions

Open questions OQ-1 to OQ-7 are carried in the milestone plan, Section 6. When Charlie rules on one, the ruling is recorded here in the next version of this log and the plan is updated at its next version. OQ-3 was ruled on 2026-12-19 and is closed by D-009; the milestone plan v1.0.1 records the closure. OQ-2 was ruled on 2026-12-20 and is closed by D-010; the milestone plan v1.0.2 records the closure.

## Date and Version History

| Version | Date | Author | Change |
|---|---|---|---|
| v1.0.0 | 2026-12-19 | Muse | Log created at Milestone 0 with decisions D-001 to D-008, all from Charlie's approval of the milestone plan v1.0.0 on 2026-12-19. |
| v1.1.0 | 2026-12-19 | Muse | D-009 added: Charlie's ruling on OQ-3 (TheMealDB bundled corpus, curated supplement, no purchase yet). |
| v1.2.0 | 2026-12-20 | Muse | D-010 added: Charlie's ruling on OQ-2 (Gemini API, free tier for development with own photos only, paid tier before release, on-device ML Kit path kept open in the architecture). |

Project: Image Recipe Generator · Scheme: Personal #16a765 / Secondary #3c4043 / Tertiary #f9ab00 · Doc ID: 261219_image-recipe-generator-decision-log_v1.2.0 | 2026-12-20
