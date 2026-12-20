#!/usr/bin/env bash
# Run every analyzer and test in the repo. One command, from the repo root.
set -euo pipefail
cd "$(dirname "$0")/.."

for pkg in packages/recipe_engine packages/recipe_services; do
  echo "== $pkg =="
  (cd "$pkg" && dart pub get --offline >/dev/null 2>&1 || dart pub get)
  (cd "$pkg" && dart analyze)
  (cd "$pkg" && dart test)
done

echo "== app =="
(cd app && flutter pub get)
(cd app && flutter analyze)
(cd app && flutter test)
echo "All checks passed."
