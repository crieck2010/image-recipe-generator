import 'package:recipe_engine/recipe_engine.dart';
import 'package:test/test.dart';

Recipe _recipe(
  String id,
  List<String> ingredients, {
  String? category,
  String? mealType,
  int? minutes,
  int? servings,
  List<RecipeIngredient>? lines,
}) {
  return Recipe(
    id: id,
    title: 'Recipe $id',
    ingredients:
        lines ?? [for (final n in ingredients) RecipeIngredient(ingredientName: n)],
    instructions: const ['Cook.'],
    category: category,
    mealType: mealType,
    totalMinutes: minutes,
    servings: servings,
  );
}

void main() {
  group('MeasureParser', () {
    const parser = MeasureParser();

    test('plain quantities with attached or separate units', () {
      expect(parser.parse('400g').quantity, 400);
      expect(parser.parse('400g').unit, 'g');
      expect(parser.parse('2 cloves').quantity, 2);
      expect(parser.parse('2 cloves').unit, 'cloves');
      expect(parser.parse('2').quantity, 2);
      expect(parser.parse('2').unit, isNull);
    });

    test('fractions and mixed numbers', () {
      expect(parser.parse('1/2 cup').quantity, 0.5);
      expect(parser.parse('1/2 cup').unit, 'cup');
      expect(parser.parse('1 1/2 tbsp').quantity, 1.5);
      expect(parser.parse('1 1/2 tbsp').unit, 'tbsp');
      expect(parser.parse('½ tsp').quantity, 0.5);
      expect(parser.parse('1½ cups').quantity, 1.5);
    });

    test('ambiguous measures keep the raw text and no quantity', () {
      expect(parser.parse('to taste').quantity, isNull);
      expect(parser.parse('to taste').unit, 'to taste');
      expect(parser.parse('2-3 cloves').quantity, isNull);
      expect(parser.parse('pinch').quantity, isNull);
      expect(parser.parse('').quantity, isNull);
    });
  });

  group('formatQuantity', () {
    test('formats whole numbers, fractions, and decimals', () {
      expect(formatQuantity(2), '2');
      expect(formatQuantity(0.5), '1/2');
      expect(formatQuantity(1.5), '1 1/2');
      expect(formatQuantity(0.25), '1/4');
      expect(formatQuantity(2.75), '2 3/4');
      expect(formatQuantity(1.33), '1 1/3');
      expect(formatQuantity(1.37), '1.37');
    });
  });

  group('RecipeScaler', () {
    const scaler = RecipeScaler();
    final recipe = _recipe(
      's',
      const [],
      servings: 2,
      lines: const [
        RecipeIngredient(ingredientName: 'flour', quantity: 200, unit: 'g'),
        RecipeIngredient(ingredientName: 'salt', unit: 'to taste'),
      ],
    );

    test('scale multiplies quantities and servings, leaves text measures', () {
      final doubled = scaler.scale(recipe, 2);
      expect(doubled.ingredients[0].quantity, 400);
      expect(doubled.servings, 4);
      expect(doubled.ingredients[1].quantity, isNull);
      expect(doubled.ingredients[1].unit, 'to taste');
    });

    test('scaleToServings uses the stated base', () {
      final one = scaler.scaleToServings(recipe, 1);
      expect(one.ingredients[0].quantity, 100);
      expect(one.servings, 1);
    });

    test('scaleToServings throws without a stated base', () {
      expect(
        () => scaler.scaleToServings(_recipe('x', const []), 2),
        throwsArgumentError,
      );
    });
  });

  group('DietClassifier', () {
    const diet = DietClassifier();

    test('category is trusted when present', () {
      expect(diet.isVegetarian(_recipe('a', ['beef'], category: 'Vegetarian')),
          isTrue);
      expect(diet.isVegan(_recipe('b', ['milk'], category: 'Vegan')), isTrue);
    });

    test('computed from ingredients otherwise', () {
      expect(diet.isVegetarian(_recipe('c', ['egg', 'cheddar cheese'])), isTrue);
      expect(diet.isVegan(_recipe('c', ['egg', 'cheddar cheese'])), isFalse);
      expect(diet.isVegetarian(_recipe('d', ['chicken breast', 'rice'])), isFalse);
      expect(diet.isVegan(_recipe('e', ['rice', 'soy sauce', 'broccoli'])), isTrue);
      expect(diet.isVegan(_recipe('f', ['rice', 'honey'])), isFalse);
    });
  });

  group('RecipeFilter', () {
    final pasta = _recipe(
      'p',
      ['pasta', 'canned tomatoes', 'garlic'],
      mealType: 'dinner',
      minutes: 25,
    );

    test('title query is case-insensitive substring', () {
      expect(const RecipeFilter(query: 'recipe p').allows(pasta), isTrue);
      expect(const RecipeFilter(query: 'soup').allows(pasta), isFalse);
    });

    test('max time excludes longer and unknown times', () {
      expect(const RecipeFilter(maxMinutes: 30).allows(pasta), isTrue);
      expect(const RecipeFilter(maxMinutes: 20).allows(pasta), isFalse);
      final noTime = _recipe('n', ['rice']);
      expect(const RecipeFilter(maxMinutes: 30).allows(noTime), isFalse);
    });

    test('meal type and allergen exclusions', () {
      expect(
        const RecipeFilter(mealTypes: {'dinner'}).allows(pasta),
        isTrue,
      );
      expect(
        const RecipeFilter(mealTypes: {'breakfast'}).allows(pasta),
        isFalse,
      );
      expect(
        const RecipeFilter(excludedAllergens: {'Gluten'}).allows(pasta),
        isFalse,
      );
      expect(
        const RecipeFilter(excludedAllergens: {'Peanut'}).allows(pasta),
        isTrue,
      );
    });

    test('eggplant is not egg: allergen matching is on whole names', () {
      final eggplantDish = _recipe('g', ['eggplant', 'rice']);
      expect(
        const RecipeFilter(excludedAllergens: {'Egg'}).allows(eggplantDish),
        isTrue,
      );
    });
  });
}
