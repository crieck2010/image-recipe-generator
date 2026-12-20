import 'package:recipe_engine/recipe_engine.dart';
import 'package:test/test.dart';

void main() {
  group('Ingredient', () {
    test('normalizedName lowercases and trims', () {
      expect(Ingredient(name: '  Eggs ').normalizedName, 'eggs');
    });

    test('equality is by normalized name', () {
      expect(Ingredient(name: 'Eggs'), Ingredient(name: 'eggs'));
      expect(Ingredient(name: 'Eggs') == Ingredient(name: 'Milk'), isFalse);
    });
  });

  group('Recipe', () {
    test('holds its ingredient lines and instructions', () {
      const recipe = Recipe(
        id: 'test-1',
        title: 'Scrambled Eggs',
        ingredients: [
          RecipeIngredient(ingredientName: 'Eggs', quantity: 3),
          RecipeIngredient(ingredientName: 'Butter', quantity: 1, unit: 'tbsp'),
        ],
        instructions: ['Melt butter.', 'Add beaten eggs.', 'Stir until set.'],
        servings: 1,
        totalMinutes: 10,
        mealType: 'breakfast',
      );
      expect(recipe.ingredients.length, 2);
      expect(recipe.ingredients.first.normalizedName, 'eggs');
      expect(recipe.instructions.length, 3);
    });
  });
}
