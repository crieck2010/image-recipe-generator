/// Service interfaces for Image Recipe Generator.
///
/// Every external capability the app needs (image recognition, recipe
/// data, inventory storage) is an interface in this package. The engine
/// never imports this package. The UI talks to these interfaces, and
/// concrete implementations are chosen in the app, so a provider can be
/// swapped without rewriting the engine or the UI.
library;

export 'src/built_in_recipe_data_source.dart';
export 'src/composite_recipe_data_source.dart';
export 'src/inventory_store.dart';
export 'src/mealdb_data_source.dart';
export 'src/json_file_inventory_store.dart';
export 'src/json_file_shopping_list_store.dart';
export 'src/shopping_list_store.dart';
export 'src/recognition_service.dart';
export 'src/recipe_data_source.dart';
