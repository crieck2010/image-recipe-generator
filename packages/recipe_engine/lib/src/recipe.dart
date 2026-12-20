import 'normalizer.dart';

/// One ingredient line of a [Recipe], with its quantity as written in the
/// source recipe. Quantities are display and scaling data; matching in
/// version 1 works on ingredient presence, per decision recorded in the
/// milestone plan (OQ-4).
class RecipeIngredient {
  const RecipeIngredient({required this.ingredientName, this.quantity, this.unit});

  /// Ingredient name as written in the source recipe. The engine
  /// normalizes it to a matching key at match time (Milestone 1).
  final String ingredientName;

  /// Amount, where the source recipe gives one.
  final double? quantity;

  /// Unit, where the source recipe gives one, for example grams or cups.
  final String? unit;

  /// Canonical matching key, produced by the same normalizer the
  /// inventory uses, so both sides of a match are normalized identically.
  String get normalizedName =>
      const IngredientNormalizer().normalize(ingredientName);
}

/// A recipe from the recipe corpus (Milestone 2 loads the real corpus).
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.ingredients,
    required this.instructions,
    this.servings,
    this.totalMinutes,
    this.mealType,
    this.category,
    this.sourceUrl,
  });

  final String id;
  final String title;
  final List<RecipeIngredient> ingredients;
  final List<String> instructions;
  final int? servings;
  final int? totalMinutes;

  /// For example breakfast, lunch, dinner, snack.
  final String? mealType;

  /// Source category as the corpus names it, for example TheMealDB's
  /// Vegetarian, Seafood, or Dessert. Used by the diet filters when
  /// present. Optional.
  final String? category;

  /// Where the recipe came from, for attribution where the license
  /// requires it (decision D-009: TheMealDB is credited in the app).
  /// Optional.
  final String? sourceUrl;

  Recipe copyWith({List<RecipeIngredient>? ingredients, int? servings}) {
    return Recipe(
      id: id,
      title: title,
      ingredients: ingredients ?? this.ingredients,
      instructions: instructions,
      servings: servings ?? this.servings,
      totalMinutes: totalMinutes,
      mealType: mealType,
      category: category,
      sourceUrl: sourceUrl,
    );
  }
}
