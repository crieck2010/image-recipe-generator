# Image Recipe Generator — Milestone 4 test photo set

Status: received from Charlie 2026-12-21. Ground-truth labels below are Muse's visual read of each photo, written 2026-12-21, and confirmed correct by Charlie on 2026-12-21. M4 accuracy is measured against this confirmed list.

Photos are Charlie's own kitchen photos, consistent with D-010 (development uses the free Gemini tier with our own test photos only). This manifest is committed to the repo so the ground truth is versioned with the code. The photo files themselves are held in the local project docs workspace (image-recipe-generator/test-photo-set/) and are not committed, pending Charlie's ruling on putting personal photos in a public repo.

## test-01-fridge-door.jpg — refrigerator door shelves

- butter (Cabot salted, box and one stick)
- Greek yogurt (Hannaford whole, vanilla)
- salsa (jar, red lid)
- mustard (yellow squeeze bottle)
- hot sauce (Tabasco)
- juice (large clear bottle, label partly turned; apple juice is a guess)
- half and half (Hannaford carton)

## test-02-pantry-cupboard.jpg — wooden pantry cupboard

- oats (Hannaford old fashioned)
- hemp seeds (shelled hemp hearts)
- peanut butter (Great Value crunchy)
- raisins (Wegmans seedless)
- whey protein powder (ON Gold Standard, vanilla ice cream)
- greens powder (Amazing Grass Greens Blend)
- freeze-dried meal pouch (ReadyWise Noodles and Beef) — prepared meal, not a raw ingredient; a good negative case for the recognizer

## test-03-fridge-shelf-a.jpg and test-04-fridge-shelf-b.jpg — refrigerator main shelves, two framings of the same shelf

- grape jam (Welch's)
- hummus (Wegmans roasted garlic)
- eggs (brown, large, carton)
- deli meat (plastic package, label partly readable; exact meat unconfirmed)
- pickled vegetables (small mason jar; contents a guess)
- lidded orange pot, contents unknown — unidentifiable item; the recognizer should not invent an ingredient for it

The two framings are a deliberate consistency pair: the same shelf shot twice, so M4 can check the recognizer returns the same list both times.

## test-05-fridge-top.jpg — top of the refrigerator

- black beans (Goya can)
- brown paper bag, contents unknown — unidentifiable item
- decorative rooster statue — non-food distractor

## test-06-freezer-door.jpg — freezer door shelves

- broccoli (Great Value broccoli cuts, frozen bag)
- ham and cheese sandwich pockets (frozen box; prepared food)
- marinated meat pouch (garlic and herb, label partly readable; exact meat unconfirmed)

## test-07-freezer-main.jpg — freezer main compartment

- mixed berries (Wegmans frozen bag)
- second frozen bag, partly obscured (possibly more berries or greens; unconfirmed)
- ice (bag)
- ground turkey (package with red label)
- ground meat packages (two or three, labels partly obscured)
- frozen bread or pastry package (partly readable; unconfirmed)

## Open items for Charlie

1. Rule whether the photo files themselves are also committed to the public GitHub repo or stay local only. (Labels confirmed 2026-12-21; the manifest is committed to the repo, the photo files are not, pending this ruling.)
