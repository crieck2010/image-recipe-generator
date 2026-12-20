import 'dart:convert';

import 'package:recipe_engine/recipe_engine.dart';
import 'package:recipe_services/recipe_services.dart';
import 'package:test/test.dart';

const _mealJson = '''
{
  "meals": [
    {
      "idMeal": "99999",
      "strMeal": "Test Chicken",
      "strCategory": "Chicken",
      "strArea": "Testland",
      "strInstructions": "Season the chicken.\\r\\n\\r\\nRoast until done.\\r\\nRest and serve.",
      "strSource": "https://example.com/test-chicken",
      "strIngredient1": "Chicken Breasts",
      "strMeasure1": "2",
      "strIngredient2": "Olive Oil",
      "strMeasure2": "1 1/2 tbsp",
      "strIngredient3": "Salt",
      "strMeasure3": "to taste",
      "strIngredient4": "",
      "strMeasure4": ""
    },
    {
      "idMeal": "88888",
      "strMeal": "Test Pudding",
      "strCategory": "Dessert",
      "strArea": "Testland",
      "strInstructions": "Mix and chill.",
      "strSource": "",
      "strIngredient1": "Milk",
      "strMeasure1": "400ml",
      "strIngredient2": "Sugar",
      "strMeasure2": "1/2 cup"
    }
  ]
}
''';

class _FixedSource implements RecipeDataSource {
  _FixedSource(this.recipes);
  final List<Recipe> recipes;
  @override
  Future<List<Recipe>> loadRecipes() async => recipes;
}

Recipe _bare(String id) => Recipe(
      id: id,
      title: 'Recipe $id',
      ingredients: const [RecipeIngredient(ingredientName: 'egg')],
      instructions: const ['Cook.'],
    );

void main() {
  group('MealDbParser', () {
    final recipes = MealDbParser().parseCorpus(jsonDecode(_mealJson));

    test('parses meals into recipes with ids, category, and source', () {
      expect(recipes, hasLength(2));
      final chicken = recipes[0];
      expect(chicken.id, 'mealdb-99999');
      expect(chicken.title, 'Test Chicken');
      expect(chicken.category, 'Chicken');
      expect(chicken.mealType, 'dinner');
      expect(chicken.sourceUrl, 'https://example.com/test-chicken');
      expect(chicken.servings, isNull);
      expect(chicken.totalMinutes, isNull);
    });

    test('splits instructions on line breaks and drops blank steps', () {
      expect(recipes[0].instructions, [
        'Season the chicken.',
        'Roast until done.',
        'Rest and serve.',
      ]);
    });

    test('parses measures into quantity and unit, keeping raw text', () {
      final chicken = recipes[0];
      expect(chicken.ingredients[0].quantity, 2);
      expect(chicken.ingredients[1].quantity, 1.5);
      expect(chicken.ingredients[1].unit, 'tbsp');
      expect(chicken.ingredients[2].quantity, isNull);
      expect(chicken.ingredients[2].unit, 'to taste');
      final pudding = recipes[1];
      expect(pudding.ingredients[0].quantity, 400);
      expect(pudding.ingredients[0].unit, 'ml');
      expect(pudding.ingredients[1].quantity, 0.5);
      expect(pudding.mealType, 'snack');
      expect(pudding.sourceUrl, isNull);
    });

    test('parsed recipes match through the engine normalizer', () {
      final matches = RecipeMatcher().match(
        inventory: [
          Ingredient(name: 'Chicken breast'),
          Ingredient(name: 'Olive oil'),
        ],
        recipes: recipes,
      );
      expect(matches.map((m) => m.recipe.title), ['Test Chicken']);
    });
  });

  group('CompositeRecipeDataSource', () {
    test('merges sources and dedupes by id, first source wins', () async {
      final composite = CompositeRecipeDataSource([
        _FixedSource([_bare('a'), _bare('b')]),
        _FixedSource([_bare('b'), _bare('c')]),
      ]);
      final merged = await composite.loadRecipes();
      expect(merged.map((r) => r.id), ['a', 'b', 'c']);
    });
  });

  group('MealDbDataSource', () {
    test('loads from raw corpus JSON text', () async {
      final recipes = await MealDbDataSource(_mealJson).loadRecipes();
      expect(recipes, hasLength(2));
    });
  });
}
