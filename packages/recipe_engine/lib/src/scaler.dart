import 'recipe.dart';

/// Scales recipe quantities (decision D-008, Milestone 2).
///
/// Pure arithmetic on the quantities the source stated. Lines without
/// a numeric quantity ("to taste") pass through unchanged: the scaler
/// never invents an amount.
class RecipeScaler {
  const RecipeScaler();

  /// Returns a copy of [recipe] with every numeric quantity multiplied
  /// by [factor]. When the recipe states servings, the servings count
  /// is scaled too (rounded, minimum 1).
  Recipe scale(Recipe recipe, double factor) {
    return recipe.copyWith(
      servings:
          recipe.servings == null ? null : (recipe.servings! * factor).round().clamp(1, 999),
      ingredients: [
        for (final line in recipe.ingredients)
          RecipeIngredient(
            ingredientName: line.ingredientName,
            quantity: line.quantity == null ? null : line.quantity! * factor,
            unit: line.unit,
          ),
      ],
    );
  }

  /// Scales [recipe] to serve [targetServings]. Throws when the recipe
  /// does not state its servings: without a base, a servings target is
  /// meaningless, and the UI falls back to a multiplier instead.
  Recipe scaleToServings(Recipe recipe, int targetServings) {
    final base = recipe.servings;
    if (base == null || base <= 0) {
      throw ArgumentError('Recipe ${recipe.id} does not state servings');
    }
    return scale(recipe, targetServings / base);
  }
}
