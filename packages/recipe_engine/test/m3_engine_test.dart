import 'package:recipe_engine/recipe_engine.dart';
import 'package:test/test.dart';

Recipe _recipe(String id, String title, List<String> ingredients) {
  return Recipe(
    id: id,
    title: title,
    ingredients: [
      for (final name in ingredients) RecipeIngredient(ingredientName: name),
    ],
    instructions: const ['Cook.'],
  );
}

void main() {
  group('nearMatches (buy N)', () {
    final matcher = RecipeMatcher();
    // Known test inventory for the Milestone 3 done-when check.
    final inventory = [Ingredient(name: 'Eggs'), Ingredient(name: 'Milk')];
    final recipes = [
      _recipe('full', 'Scrambled Eggs', ['eggs', 'butter']),
      _recipe('one', 'Egg Salad', ['eggs', 'mayonnaise']),
      _recipe('two', 'Egg Fried Rice', ['eggs', 'rice', 'soy sauce']),
      _recipe('two-b', 'Milk Pudding', ['milk', 'sugar', 'cornstarch']),
      _recipe('three', 'Quiche', ['eggs', 'cheddar cheese', 'cream', 'pie crust']),
    ];

    test('N of 0 returns nothing', () {
      expect(
        matcher.nearMatches(inventory: inventory, recipes: recipes, maxMissing: 0),
        isEmpty,
      );
    });

    test('N of 2 returns exactly the recipes missing 1 or 2, ranked fewest first',
        () {
      final near = matcher.nearMatches(
        inventory: inventory,
        recipes: recipes,
        maxMissing: 2,
      );
      // Sugar is a staple, so Milk Pudding misses only cornstarch and
      // ranks in the one-missing group; Egg Fried Rice misses two.
      expect(near.map((m) => m.recipe.id), ['one', 'two-b', 'two']);
      expect(near[0].missingIngredients, ['mayonnaise']);
      expect(near[1].missingIngredients, ['cornstarch']);
      expect(near[2].missingIngredients, ['rice', 'soy sauce']);
    });

    test('full matches are excluded from near matches', () {
      final near = matcher.nearMatches(
        inventory: inventory,
        recipes: recipes,
        maxMissing: 5,
      );
      expect(near.map((m) => m.recipe.id), isNot(contains('full')));
      expect(near.map((m) => m.recipe.id), contains('three'));
    });

    test('missing display names come from the recipe lines', () {
      final near = matcher.nearMatches(
        inventory: inventory,
        recipes: recipes,
        maxMissing: 1,
      );
      expect(near.first.missingDisplayNames, ['mayonnaise']);
    });
  });

  group('ShoppingListBuilder', () {
    final matcher = RecipeMatcher();
    final inventory = [Ingredient(name: 'Eggs')];
    final selected = matcher.nearMatches(
      inventory: inventory,
      recipes: [
        _recipe('a', 'Egg Fried Rice', ['eggs', 'Rice', 'Soy Sauce']),
        _recipe('b', 'Rice Pudding', ['Rice', 'Milk', 'Sugar']),
      ],
      maxMissing: 3,
    );

    test('unions missing ingredients, deduped and sorted, with recipes', () {
      final items = ShoppingListBuilder().build(selected);
      expect(items.map((i) => i.displayName), ['Milk', 'Rice', 'Soy Sauce']);
      final rice = items.firstWhere((i) => i.displayName == 'Rice');
      expect(rice.forRecipes, ['Rice Pudding', 'Egg Fried Rice']);
    });

    test('plain text rendering names each item and its recipes', () {
      final text = ShoppingListBuilder()
          .toPlainText(ShoppingListBuilder().build(selected));
      expect(text, startsWith('Shopping list'));
      expect(text, contains('- Rice (for Rice Pudding, Egg Fried Rice)'));
      expect(text, contains('- Soy Sauce (for Egg Fried Rice)'));
    });
  });
}
