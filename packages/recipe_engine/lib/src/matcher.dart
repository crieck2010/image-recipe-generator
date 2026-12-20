import 'ingredient.dart';
import 'normalizer.dart';
import 'recipe.dart';
import 'staples.dart';

/// The evaluation of one recipe against one inventory.
///
/// Milestone 1 surfaces only full matches ([isMatch]) as Cook now
/// results. The missing ingredient list is computed now because
/// Milestone 3 (buy up to N more ingredients) ranks on exactly it.
class RecipeMatch {
  const RecipeMatch({
    required this.recipe,
    required this.missingIngredients,
    required this.missingDisplayNames,
    required this.useFirstCount,
    required this.uncommonCount,
  });

  final Recipe recipe;

  /// Normalized names of required ingredients that are neither in the
  /// inventory nor, when the staples toggle is on, in the staples set.
  final List<String> missingIngredients;

  /// The same missing ingredients as the recipe itself names them, for
  /// display and for the shopping list (Milestone 3). Parallel to
  /// [missingIngredients].
  final List<String> missingDisplayNames;

  /// How many of the recipe's ingredients the user marked use first.
  /// Adopted ranking signal, decision D-008.
  final int useFirstCount;

  /// How many of the recipe's required ingredients are not staples.
  /// Fewer means a simpler recipe built on distinctive ingredients
  /// rather than pantry bulk.
  final int uncommonCount;

  bool get isMatch => missingIngredients.isEmpty;
}

/// Evaluates recipes against an inventory and ranks the full matches.
///
/// Ranking, in order:
/// 1. More use-first ingredients used first (decision D-008).
/// 2. Fewer uncommon (non-staple) ingredients first (plan Milestone 1).
/// 3. Shortest total time first; recipes with no time listed go last.
/// 4. Title, so the order is stable.
class RecipeMatcher {
  RecipeMatcher({IngredientNormalizer? normalizer})
      : _normalizer = normalizer ?? const IngredientNormalizer();

  final IngredientNormalizer _normalizer;

  static final Staples _defaultStaples = Staples.defaults();

  /// Evaluates one recipe. [inventory] is the user's confirmed
  /// inventory; [staples] applies only when [staplesEnabled] is true.
  RecipeMatch evaluate(
    Recipe recipe, {
    required Iterable<Ingredient> inventory,
    Staples? staples,
    bool staplesEnabled = true,
  }) {
    final onHand = <String>{};
    final useFirst = <String>{};
    for (final item in inventory) {
      onHand.add(_normalizer.normalize(item.name));
      if (item.useFirst) useFirst.add(_normalizer.normalize(item.name));
    }
    final activeStaples = staplesEnabled ? (staples ?? Staples.defaults()) : null;

    final missing = <String>[];
    final missingDisplay = <String>[];
    var useFirstCount = 0;
    var uncommonCount = 0;
    for (final line in recipe.ingredients) {
      final key = _normalizer.normalize(line.ingredientName);
      final isStaple = activeStaples?.contains(key) ?? false;
      // Uncommon is measured against the default staples list, toggle
      // or not: a staple is a common ingredient by definition, and the
      // ranking must not change shape when the toggle flips.
      if (!_defaultStaples.contains(key)) uncommonCount++;
      
      if (useFirst.contains(key)) useFirstCount++;
      if (!onHand.contains(key) && !isStaple) {
        missing.add(key);
        missingDisplay.add(line.ingredientName);
      }
    }
    return RecipeMatch(
      recipe: recipe,
      missingIngredients: missing,
      missingDisplayNames: missingDisplay,
      useFirstCount: useFirstCount,
      uncommonCount: uncommonCount,
    );
  }

  /// Full matches only, ranked as documented on this class.
  List<RecipeMatch> match({
    required Iterable<Ingredient> inventory,
    required Iterable<Recipe> recipes,
    Staples? staples,
    bool staplesEnabled = true,
  }) {
    final inventoryList = inventory.toList();
    final matches = recipes
        .map(
          (r) => evaluate(
            r,
            inventory: inventoryList,
            staples: staples,
            staplesEnabled: staplesEnabled,
          ),
        )
        .where((m) => m.isMatch)
        .toList();
    matches.sort(_compare);
    return matches;
  }

  /// Near matches for the buy-N parameterization (Milestone 3):
  /// recipes missing between 1 and [maxMissing] ingredients, ranked by
  /// fewest missing first, then by the same signals as [match].
  List<RecipeMatch> nearMatches({
    required Iterable<Ingredient> inventory,
    required Iterable<Recipe> recipes,
    required int maxMissing,
    Staples? staples,
    bool staplesEnabled = true,
  }) {
    if (maxMissing <= 0) return const [];
    final inventoryList = inventory.toList();
    final results = recipes
        .map(
          (r) => evaluate(
            r,
            inventory: inventoryList,
            staples: staples,
            staplesEnabled: staplesEnabled,
          ),
        )
        .where(
          (m) =>
              m.missingIngredients.isNotEmpty &&
              m.missingIngredients.length <= maxMissing,
        )
        .toList();
    results.sort((a, b) {
      final byMissing =
          a.missingIngredients.length.compareTo(b.missingIngredients.length);
      if (byMissing != 0) return byMissing;
      return _compare(a, b);
    });
    return results;
  }

  int _compare(RecipeMatch a, RecipeMatch b) {
    final byUseFirst = b.useFirstCount.compareTo(a.useFirstCount);
    if (byUseFirst != 0) return byUseFirst;
    final byUncommon = a.uncommonCount.compareTo(b.uncommonCount);
    if (byUncommon != 0) return byUncommon;
    final aTime = a.recipe.totalMinutes ?? 1 << 30;
    final bTime = b.recipe.totalMinutes ?? 1 << 30;
    final byTime = aTime.compareTo(bTime);
    if (byTime != 0) return byTime;
    return a.recipe.title.compareTo(b.recipe.title);
  }
}
