import 'dart:io';

import 'package:recipe_engine/recipe_engine.dart';
import 'package:recipe_services/recipe_services.dart';
import 'package:test/test.dart';

void main() {
  group('JsonFileInventoryStore', () {
    late Directory dir;
    late File file;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('inventory_store_test');
      file = File('${dir.path}/nested/inventory.json');
    });

    tearDown(() async {
      await dir.delete(recursive: true);
    });

    test('a missing file loads as an empty inventory', () async {
      final store = JsonFileInventoryStore(file);
      expect(await store.loadInventory(), isEmpty);
    });

    test('save then load round trips, creating parent folders', () async {
      final store = JsonFileInventoryStore(file);
      await store.saveInventory([
        Ingredient(name: 'Eggs', perishable: true),
        Ingredient(name: 'Milk', useFirst: true),
      ]);
      final loaded = await store.loadInventory();
      expect(loaded.map((i) => i.name), ['Eggs', 'Milk']);
      expect(loaded[0].perishable, isTrue);
      expect(loaded[1].useFirst, isTrue);
    });

    test('a corrupt file loads as empty instead of throwing', () async {
      await file.parent.create(recursive: true);
      await file.writeAsString('this is not json');
      final store = JsonFileInventoryStore(file);
      expect(await store.loadInventory(), isEmpty);
    });
  });

  group('BuiltInRecipeDataSource', () {
    test('corpus has about 30 complete recipes', () async {
      final recipes = await BuiltInRecipeDataSource().loadRecipes();
      expect(recipes.length, greaterThanOrEqualTo(30));
      for (final recipe in recipes) {
        expect(recipe.ingredients.length, greaterThanOrEqualTo(2),
            reason: recipe.title);
        expect(recipe.instructions, isNotEmpty, reason: recipe.title);
        expect(recipe.servings, isNotNull, reason: recipe.title);
        expect(recipe.totalMinutes, isNotNull, reason: recipe.title);
      }
      final ids = recipes.map((r) => r.id).toSet();
      expect(ids.length, recipes.length, reason: 'recipe ids are unique');
    });

    test('end to end: a realistic inventory produces correct Cook now results',
        () async {
      final recipes = await BuiltInRecipeDataSource().loadRecipes();
      final inventory = [
        Ingredient(name: 'Eggs'),
        Ingredient(name: 'Bread'),
        Ingredient(name: 'Cheddar Cheese'),
        Ingredient(name: 'Milk'),
        Ingredient(name: 'Banana'),
        Ingredient(name: 'Rolled Oats'),
        Ingredient(name: 'Honey'),
        Ingredient(name: 'Canned Tomatoes'),
        Ingredient(name: 'Onion'),
        Ingredient(name: 'Garlic'),
        Ingredient(name: 'Pasta'),
      ];
      final titles = RecipeMatcher()
          .match(inventory: inventory, recipes: recipes)
          .map((m) => m.recipe.title)
          .toList();
      expect(titles, containsAll(['Scrambled Eggs', 'Grilled Cheese', 'Banana Oatmeal', 'Tomato Pasta']));
      expect(titles, isNot(contains('Egg Fried Rice')));
      expect(titles, isNot(contains('Chicken Soup')));
    });
  });
}
