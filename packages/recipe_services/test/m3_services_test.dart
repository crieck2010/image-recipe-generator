import 'dart:io';

import 'package:recipe_engine/recipe_engine.dart';
import 'package:recipe_services/recipe_services.dart';
import 'package:test/test.dart';

void main() {
  group('JsonFileShoppingListStore', () {
    late Directory dir;
    late File file;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('shopping_list_test');
      file = File('${dir.path}/shopping.json');
    });

    tearDown(() async {
      await dir.delete(recursive: true);
    });

    test('missing file loads empty; save and load round trips', () async {
      final store = JsonFileShoppingListStore(file);
      expect(await store.load(), isEmpty);
      await store.save(const [
        ShoppingListItem(
          displayName: 'Rice',
          forRecipes: ['Egg Fried Rice', 'Rice Pudding'],
        ),
        ShoppingListItem(displayName: 'Soy Sauce', forRecipes: ['Egg Fried Rice']),
      ]);
      final loaded = await store.load();
      expect(loaded.map((i) => i.displayName), ['Rice', 'Soy Sauce']);
      expect(loaded[0].forRecipes, ['Egg Fried Rice', 'Rice Pudding']);
    });

    test('corrupt file loads empty', () async {
      await file.writeAsString('not json');
      expect(await JsonFileShoppingListStore(file).load(), isEmpty);
    });
  });
}
