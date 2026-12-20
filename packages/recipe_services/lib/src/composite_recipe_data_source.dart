import 'package:recipe_engine/recipe_engine.dart';

import 'recipe_data_source.dart';

/// Merges several recipe sources into one corpus.
///
/// Used in Milestone 2 to combine the bundled TheMealDB corpus with
/// the project's own curated recipes (decision D-009: the curated set
/// is the standing supplement). Duplicate recipe ids keep the first
/// source's version, so source order is priority order.
class CompositeRecipeDataSource implements RecipeDataSource {
  CompositeRecipeDataSource(this.sources);

  final List<RecipeDataSource> sources;

  @override
  Future<List<Recipe>> loadRecipes() async {
    final seen = <String>{};
    final merged = <Recipe>[];
    for (final source in sources) {
      for (final recipe in await source.loadRecipes()) {
        if (seen.add(recipe.id)) merged.add(recipe);
      }
    }
    return merged;
  }
}
