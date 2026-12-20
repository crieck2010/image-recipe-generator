import 'package:recipe_engine/recipe_engine.dart';
import 'package:recipe_services/recipe_services.dart';
import 'package:test/test.dart';

class _FakeRecognition implements RecognitionService {
  @override
  Future<List<RecognizedIngredient>> recognizeIngredients(
    List<String> imagePaths,
  ) async => const [RecognizedIngredient(name: 'Eggs', confidence: 0.9)];
}

class _FakeRecipes implements RecipeDataSource {
  @override
  Future<List<Recipe>> loadRecipes() async => const [];
}

class _FakeStore implements InventoryStore {
  List<Ingredient> saved = [];
  @override
  Future<List<Ingredient>> loadInventory() async => saved;
  @override
  Future<void> saveInventory(List<Ingredient> items) async => saved = items;
}

void main() {
  test('recognition interface returns candidates with confidence', () async {
    final results = await _FakeRecognition().recognizeIngredients(['a.jpg']);
    expect(results.single.name, 'Eggs');
    expect(results.single.confidence, 0.9);
  });

  test('recipe data source interface loads a corpus list', () async {
    expect(await _FakeRecipes().loadRecipes(), isEmpty);
  });

  test('inventory store interface round-trips ingredients', () async {
    final store = _FakeStore();
    await store.saveInventory([Ingredient(name: 'Milk')]);
    final loaded = await store.loadInventory();
    expect(loaded.single.normalizedName, 'milk');
  });
}
