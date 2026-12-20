import 'dart:convert';
import 'dart:io';

import 'package:recipe_engine/recipe_engine.dart';

import 'shopping_list_store.dart';

/// On-device persistence for the shopping list (Milestone 3), as a
/// JSON file next to the inventory file. Same failure contract as
/// JsonFileInventoryStore: a missing or corrupt file loads as an
/// empty list, never a crash and never invented items.
class JsonFileShoppingListStore implements ShoppingListStore {
  JsonFileShoppingListStore(this.file);

  final File file;

  @override
  Future<List<ShoppingListItem>> load() async {
    try {
      if (!await file.exists()) return [];
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return [];
      return [
        for (final entry in decoded)
          if (entry is Map<String, Object?>)
            ShoppingListItem(
              displayName: entry['name'] as String,
              forRecipes: [
                for (final title in (entry['forRecipes'] as List? ?? const []))
                  title as String,
              ],
            ),
      ];
    } on FormatException {
      return [];
    } on FileSystemException {
      return [];
    }
  }

  @override
  Future<void> save(List<ShoppingListItem> items) async {
    await file.parent.create(recursive: true);
    final data = [
      for (final item in items)
        {'name': item.displayName, 'forRecipes': item.forRecipes},
    ];
    await file.writeAsString(jsonEncode(data));
  }
}
