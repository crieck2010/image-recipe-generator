import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recipe_engine/recipe_engine.dart';
import 'package:recipe_services/recipe_services.dart';

import 'package:image_recipe_generator/main.dart';

class _MemoryStore implements InventoryStore {
  List<Ingredient> saved = [];

  @override
  Future<List<Ingredient>> loadInventory() async => List.of(saved);

  @override
  Future<void> saveInventory(List<Ingredient> items) async {
    saved = List.of(items);
  }
}

class _FakeCorpus implements RecipeDataSource {
  @override
  Future<List<Recipe>> loadRecipes() async => [
        Recipe(
          id: 'scrambled',
          title: 'Scrambled Eggs',
          ingredients: const [
            RecipeIngredient(ingredientName: 'eggs'),
            RecipeIngredient(ingredientName: 'butter'),
            RecipeIngredient(ingredientName: 'salt'),
          ],
          instructions: const ['Cook gently.'],
          servings: 2,
          totalMinutes: 10,
        ),
        Recipe(
          id: 'fried-rice',
          title: 'Egg Fried Rice',
          ingredients: const [
            RecipeIngredient(ingredientName: 'rice'),
            RecipeIngredient(ingredientName: 'eggs'),
            RecipeIngredient(ingredientName: 'soy sauce'),
          ],
          instructions: const ['Fry.'],
          servings: 2,
          totalMinutes: 20,
        ),
      ];
}

void main() {
  testWidgets('typed inventory produces Cook now results', (
    WidgetTester tester,
  ) async {
    final store = _MemoryStore();
    await tester.pumpWidget(
      ImageRecipeApp(store: store, dataSource: _FakeCorpus()),
    );
    await tester.pumpAndSettle();

    // Inventory tab is showing, empty.
    expect(find.text('Add an ingredient'), findsOneWidget);
    expect(find.text('Nothing here yet. Type what you have in your fridge and '
        'pantry, then check the Cook now tab.'), findsOneWidget);

    // Type and add eggs.
    await tester.enterText(find.byType(TextField), 'Eggs');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Eggs'), findsOneWidget);
    expect(store.saved.map((i) => i.name), ['Eggs']);

    // Cook now: scrambled eggs matches on staples, fried rice does not.
    await tester.tap(find.text('Cook now'));
    await tester.pumpAndSettle();
    expect(find.text('Scrambled Eggs'), findsOneWidget);
    expect(find.text('Egg Fried Rice'), findsNothing);
    expect(
      find.textContaining('Staples counted as on hand'),
      findsOneWidget,
    );
  });
}
