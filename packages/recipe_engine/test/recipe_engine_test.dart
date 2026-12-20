import 'package:recipe_engine/recipe_engine.dart';
import 'package:test/test.dart';

Recipe _recipe(
  String id,
  String title,
  List<String> ingredients, {
  int? minutes,
}) {
  return Recipe(
    id: id,
    title: title,
    ingredients: [
      for (final name in ingredients) RecipeIngredient(ingredientName: name),
    ],
    instructions: const ['Cook.'],
    totalMinutes: minutes,
  );
}

void main() {
  group('Ingredient', () {
    test('normalizedName is the singular canonical key', () {
      expect(Ingredient(name: '  Eggs ').normalizedName, 'egg');
    });

    test('equality is by normalized name, synonyms included', () {
      expect(Ingredient(name: 'Scallions'), Ingredient(name: 'Green onions'));
      expect(Ingredient(name: 'Eggs') == Ingredient(name: 'Milk'), isFalse);
    });

    test('JSON round trip preserves fields', () {
      final item = Ingredient(
        name: 'Milk',
        category: 'dairy',
        perishable: true,
        useFirst: true,
      );
      final back = Ingredient.fromJson(item.toJson());
      expect(back.name, 'Milk');
      expect(back.category, 'dairy');
      expect(back.perishable, isTrue);
      expect(back.useFirst, isTrue);
    });
  });

  group('IngredientNormalizer', () {
    const n = IngredientNormalizer();

    test('lowercases, trims, and strips punctuation and parentheticals', () {
      expect(n.normalize('  Cherry Tomatoes (canned) '), 'cherry tomato');
      expect(n.normalize('Green Onions!'), 'green onion');
    });

    test('singularizes common plural shapes', () {
      expect(n.normalize('eggs'), 'egg');
      expect(n.normalize('onions'), 'onion');
      expect(n.normalize('tomatoes'), 'tomato');
      expect(n.normalize('strawberries'), 'strawberry');
      expect(n.normalize('peaches'), 'peach');
    });

    test('does not singularize words that only look plural', () {
      expect(n.normalize('rice'), 'rice');
      expect(n.normalize('cheese'), 'cheese');
      expect(n.normalize('rolled oats'), 'rolled oats');
      expect(n.normalize('asparagus'), 'asparagus');
    });

    test('canonicalizes synonyms after singularizing', () {
      expect(n.normalize('scallions'), 'green onion');
      expect(n.normalize('chickpeas'), 'garbanzo bean');
      expect(n.normalize('aubergine'), 'eggplant');
      expect(n.normalize('vegetable oil'), 'cooking oil');
      expect(n.normalize('spaghetti'), 'pasta');
      expect(n.normalize('sea salt'), 'salt');
    });
  });

  group('Staples', () {
    test('defaults contain the D-007 list, normalized', () {
      final staples = Staples.defaults();
      expect(staples.contains('Salt'), isTrue);
      expect(staples.contains('vegetable oil'), isTrue);
      expect(staples.contains('garlic powder'), isTrue);
      expect(staples.contains('eggs'), isFalse);
    });

    test('a custom list replaces the defaults', () {
      final staples = Staples(['soy sauce']);
      expect(staples.contains('soy sauce'), isTrue);
      expect(staples.contains('salt'), isFalse);
    });
  });

  group('RecipeMatcher', () {
    final matcher = RecipeMatcher();
    final eggsAndBread = [
      Ingredient(name: 'Eggs'),
      Ingredient(name: 'Bread'),
    ];

    test('a recipe matches when every ingredient is on hand or a staple', () {
      final grilledCheese = _recipe('1', 'Grilled Cheese', [
        'bread',
        'cheddar cheese',
        'butter',
      ]);
      final matches = matcher.match(
        inventory: [...eggsAndBread, Ingredient(name: 'Cheddar cheese')],
        recipes: [grilledCheese],
      );
      expect(matches.single.recipe.id, '1');
    });

    test('a missing non-staple ingredient blocks the match', () {
      final omelette = _recipe('2', 'Omelette', ['eggs', 'cheddar cheese']);
      final matches = matcher.match(
        inventory: eggsAndBread,
        recipes: [omelette],
      );
      expect(matches, isEmpty);
      final evaluated = matcher.evaluate(omelette, inventory: eggsAndBread);
      expect(evaluated.missingIngredients, ['cheddar cheese']);
    });

    test('with the staples toggle off, staples must be on hand', () {
      final eggsOnToast = _recipe('3', 'Eggs on Toast', [
        'eggs',
        'bread',
        'butter',
      ]);
      final on = matcher.match(inventory: eggsAndBread, recipes: [eggsOnToast]);
      expect(on, hasLength(1));
      final off = matcher.match(
        inventory: eggsAndBread,
        recipes: [eggsOnToast],
        staplesEnabled: false,
      );
      expect(off, isEmpty);
    });

    test('synonyms match across inventory and recipe wording', () {
      final salad = _recipe('4', 'Onion Salad', ['green onions', 'lemon']);
      final matches = matcher.match(
        inventory: [Ingredient(name: 'Scallions'), Ingredient(name: 'Lemon')],
        recipes: [salad],
      );
      expect(matches, hasLength(1));
    });

    test('ranking: use-first beats simpler, simpler beats longer', () {
      final inventory = [
        Ingredient(name: 'Eggs', useFirst: true),
        Ingredient(name: 'Bread'),
        Ingredient(name: 'Cheddar cheese'),
        Ingredient(name: 'Milk'),
      ];
      final plain = _recipe('a', 'Buttered Toast', ['bread', 'butter'], minutes: 5);
      final usesEgg = _recipe('b', 'Egg and Cheese Toast', [
        'bread',
        'eggs',
        'cheddar cheese',
      ], minutes: 15);
      final milky = _recipe('c', 'Milk Toast', ['bread', 'milk'], minutes: 30);
      final quicker = _recipe('d', 'Milk Toast Quick', ['bread', 'milk'], minutes: 10);
      final ranked = matcher.match(
        inventory: inventory,
        recipes: [plain, milky, usesEgg, quicker],
      );
      expect(ranked.map((m) => m.recipe.id).toList(), ['b', 'a', 'd', 'c']);
    });
  });
}
