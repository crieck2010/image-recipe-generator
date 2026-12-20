#!/usr/bin/env python3
"""Build the bundled TheMealDB corpus for the app (Milestone 2, D-009).

Pulls the full meal list from the official TheMealDB API using the
free development test key (key "1"), by first letter (the documented
way to enumerate the database), keeps only the fields the app uses,
and writes app/assets/recipes_mealdb.json.

TheMealDB's terms allow copying content returned by the official API
endpoints. Free use is for development; publishing to an app store
requires the paid supporter subscription (one lifetime payment),
which Charlie takes before any public release. The app credits
TheMealDB as the data source.

Usage: python3 tools/fetch_mealdb.py
"""

import json
import string
import sys
import urllib.request
from pathlib import Path

BASE = "https://www.themealdb.com/api/json/v1/1/search.php?f="
KEEP = (
    ["idMeal", "strMeal", "strCategory", "strArea", "strInstructions", "strSource"]
    + [f"strIngredient{i}" for i in range(1, 21)]
    + [f"strMeasure{i}" for i in range(1, 21)]
)


def main() -> int:
    meals: dict[str, dict] = {}
    for letter in string.ascii_lowercase:
        with urllib.request.urlopen(BASE + letter, timeout=30) as response:
            data = json.load(response)
        for meal in data.get("meals") or []:
            meals[meal["idMeal"]] = {k: meal.get(k) for k in KEEP}
    out = Path(__file__).resolve().parent.parent / "app" / "assets" / "recipes_mealdb.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(list(meals.values()), separators=(",", ":")))
    categories: dict[str, int] = {}
    for meal in meals.values():
        categories[meal["strCategory"]] = categories.get(meal["strCategory"], 0) + 1
    print(f"wrote {len(meals)} meals to {out} ({out.stat().st_size} bytes)")
    print("categories:", dict(sorted(categories.items())))
    return 0


if __name__ == "__main__":
    sys.exit(main())
