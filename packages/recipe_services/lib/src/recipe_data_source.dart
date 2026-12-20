import 'package:recipe_engine/recipe_engine.dart';

/// Access to the recipe corpus.
///
/// The Milestone 2 implementation loads a real licensed or open recipe
/// dataset, or a commercial recipe API, per decision D-005. Recipes are
/// never generated at runtime.
abstract interface class RecipeDataSource {
  /// Loads the full corpus available to this build.
  Future<List<Recipe>> loadRecipes();
}
