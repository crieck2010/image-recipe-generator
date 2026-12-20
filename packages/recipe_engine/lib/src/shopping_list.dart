import 'matcher.dart';
import 'normalizer.dart';

/// One shopping list entry: an ingredient to buy, with the recipes
/// that need it.
class ShoppingListItem {
  const ShoppingListItem({required this.displayName, required this.forRecipes});

  /// The ingredient name as a recipe writes it.
  final String displayName;

  /// Titles of the selected recipes that need this ingredient.
  final List<String> forRecipes;
}

/// Builds the shopping list for Milestone 3: the union of missing
/// ingredients across the recipes the user picked, deduplicated on the
/// normalized name, sorted alphabetically, each item naming the
/// recipes it unlocks.
class ShoppingListBuilder {
  const ShoppingListBuilder({IngredientNormalizer? normalizer})
      : _normalizer = normalizer ?? const IngredientNormalizer();

  final IngredientNormalizer _normalizer;

  List<ShoppingListItem> build(Iterable<RecipeMatch> selected) {
    final displayByKey = <String, String>{};
    final recipesByKey = <String, List<String>>{};
    for (final match in selected) {
      for (var i = 0; i < match.missingIngredients.length; i++) {
        final key = match.missingIngredients[i];
        displayByKey.putIfAbsent(key, () => match.missingDisplayNames[i]);
        recipesByKey.putIfAbsent(key, () => []).add(match.recipe.title);
      }
    }
    final keys = displayByKey.keys.toList()
      ..sort((a, b) => displayByKey[a]!.compareTo(displayByKey[b]!));
    return [
      for (final key in keys)
        ShoppingListItem(
          displayName: displayByKey[key]!,
          forRecipes: recipesByKey[key]!,
        ),
    ];
  }

  /// The list as plain text, for sharing (Milestone 3: shareable as
  /// plain text).
  String toPlainText(List<ShoppingListItem> items) {
    final buffer = StringBuffer('Shopping list\n');
    for (final item in items) {
      buffer.writeln('- ${item.displayName} (for ${item.forRecipes.join(', ')})');
    }
    return buffer.toString().trimRight();
  }

  /// Normalized keys of a built list, for persistence and dedupe in
  /// the app.
  List<String> keysOf(List<ShoppingListItem> items) =>
      items.map((i) => _normalizer.normalize(i.displayName)).toList();
}
