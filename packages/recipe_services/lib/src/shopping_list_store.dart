import 'package:recipe_engine/recipe_engine.dart';

/// Persistence for the shopping list (Milestone 3), behind an
/// interface like every other service in this layer.
abstract class ShoppingListStore {
  Future<List<ShoppingListItem>> load();
  Future<void> save(List<ShoppingListItem> items);
}

/// In-memory store: tests, previews, and a safe fallback when no
/// file store is available.
class InMemoryShoppingListStore implements ShoppingListStore {
  InMemoryShoppingListStore([List<ShoppingListItem>? initial])
      : _items = List.of(initial ?? const []);

  List<ShoppingListItem> _items;

  @override
  Future<List<ShoppingListItem>> load() async => List.of(_items);

  @override
  Future<void> save(List<ShoppingListItem> items) async {
    _items = List.of(items);
  }
}
