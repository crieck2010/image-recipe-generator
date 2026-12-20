import 'package:recipe_engine/recipe_engine.dart';

/// Persistence for the user's confirmed ingredient inventory.
///
/// Version 1 stores the inventory on the device only (decision D-006,
/// guest first, no account). The Milestone 1 implementation is a local
/// store behind this interface.
abstract interface class InventoryStore {
  Future<List<Ingredient>> loadInventory();
  Future<void> saveInventory(List<Ingredient> items);
}
