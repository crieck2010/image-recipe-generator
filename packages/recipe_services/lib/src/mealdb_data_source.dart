import 'dart:convert';

import 'package:recipe_engine/recipe_engine.dart';

import 'recipe_data_source.dart';

/// Converts TheMealDB meal records into engine recipes (Milestone 2,
/// decision D-009).
///
/// TheMealDB states no servings and no cooking times, so those fields
/// stay null rather than being invented; the detail screen scales by
/// multiplier for these recipes instead of by servings. Measures are
/// free text and are split by the engine's MeasureParser, keeping the
/// source's raw text whenever a measure has no numeric quantity.
class MealDbParser {
  MealDbParser({MeasureParser? measureParser})
      : _measures = measureParser ?? const MeasureParser();

  final MeasureParser _measures;

  /// TheMealDB categories mapped to the app's coarse meal types.
  static String mealTypeForCategory(String? category) {
    switch (category) {
      case 'Breakfast':
        return 'breakfast';
      case 'Dessert':
        return 'snack';
      case 'Side':
      case 'Starter':
        return 'lunch';
      default:
        return 'dinner';
    }
  }

  Recipe parseMeal(Map<String, Object?> meal) {
    final lines = <RecipeIngredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = (meal['strIngredient$i'] as String?)?.trim() ?? '';
      if (name.isEmpty) continue;
      final measureRaw = (meal['strMeasure$i'] as String?)?.trim() ?? '';
      final parsed = _measures.parse(measureRaw);
      lines.add(
        RecipeIngredient(
          ingredientName: name,
          quantity: parsed.quantity,
          // Unparseable measures keep their raw text in the unit slot
          // so the display shows exactly what the source wrote.
          unit: parsed.unit,
        ),
      );
    }
    final instructions = ((meal['strInstructions'] as String?) ?? '')
        .split(RegExp(r'\r?\n'))
        .map((step) => step.trim())
        .where((step) => step.isNotEmpty)
        .toList();
    final category = (meal['strCategory'] as String?)?.trim();
    final source = (meal['strSource'] as String?)?.trim();
    return Recipe(
      id: 'mealdb-${meal['idMeal']}',
      title: ((meal['strMeal'] as String?) ?? 'Untitled').trim(),
      ingredients: lines,
      instructions: instructions,
      mealType: mealTypeForCategory(category),
      category: category,
      sourceUrl: (source == null || source.isEmpty) ? null : source,
    );
  }

  List<Recipe> parseCorpus(Object? decodedJson) {
    final meals = switch (decodedJson) {
      List list => list,
      Map map => (map['meals'] as List?) ?? const [],
      _ => const [],
    };
    return [
      for (final meal in meals)
        if (meal is Map<String, Object?>) parseMeal(meal),
    ];
  }
}

/// The bundled TheMealDB corpus as a [RecipeDataSource].
///
/// The corpus JSON is produced at build time by tools/fetch_mealdb.py
/// from the official API (development test key) and ships inside the
/// app, so matching works fully offline (decisions D-002, D-006,
/// D-009). TheMealDB is credited in the app as the data source.
class MealDbDataSource implements RecipeDataSource {
  MealDbDataSource(this.corpusJson);

  /// Raw corpus JSON text (a list of meal records, or an object with a
  /// meals list).
  final String corpusJson;

  @override
  Future<List<Recipe>> loadRecipes() async {
    return MealDbParser().parseCorpus(jsonDecode(corpusJson));
  }
}
