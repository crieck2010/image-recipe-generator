import 'dart:convert';
import 'dart:io';

import 'package:recipe_engine/recipe_engine.dart';

import 'inventory_store.dart';

/// On-device inventory storage as a JSON file (Milestone 1).
///
/// The app supplies the file, inside the application documents
/// directory, so the inventory never leaves the device (decision
/// D-006). A missing or unreadable file loads as an empty inventory:
/// losing the file must never crash the app or invent ingredients.
class JsonFileInventoryStore implements InventoryStore {
  JsonFileInventoryStore(this.file);

  final File file;

  @override
  Future<List<Ingredient>> loadInventory() async {
    try {
      if (!await file.exists()) return [];
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return [];
      return [
        for (final entry in decoded)
          if (entry is Map<String, Object?>) Ingredient.fromJson(entry),
      ];
    } on FormatException {
      return [];
    } on FileSystemException {
      return [];
    }
  }

  @override
  Future<void> saveInventory(List<Ingredient> items) async {
    await file.parent.create(recursive: true);
    final data = [for (final item in items) item.toJson()];
    await file.writeAsString(jsonEncode(data));
  }
}
