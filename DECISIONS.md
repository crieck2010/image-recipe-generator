# Image Recipe Generator: Decision Log

**Title:** Image Recipe Generator — Decision Log
**Version:** v1.0.0
**Date:** 2026-12-19 (261219)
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

## Open decisions

Open questions OQ-1 to OQ-7 are carried in the milestone plan v1.0.0, Section 6. When Charlie rules on one, the ruling is recorded here in the next version of this log and the plan is updated at its next version.

## Date and Version History

| Version | Date | Author | Change |
|---|---|---|---|
| v1.0.0 | 2026-12-19 | Muse | Log created at Milestone 0 with decisions D-001 to D-008, all from Charlie's approval of the milestone plan v1.0.0 on 2026-12-19. |

Project: Image Recipe Generator · Scheme: Personal #16a765 / Secondary #3c4043 / Tertiary #f9ab00 · Doc ID: 261219_image-recipe-generator-decision-log_v1.0.0 | 2026-12-19
