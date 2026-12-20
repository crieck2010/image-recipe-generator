import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:recipe_engine/recipe_engine.dart';
import 'package:recipe_services/recipe_services.dart';

void main() {
  runApp(const ImageRecipeApp());
}

/// Image Recipe Generator.
///
/// Milestone 1: manual inventory (typed entry with synonym-aware
/// suggestions, use-first flags, staples toggle) stored on device, and
/// the matching engine's Cook now results against the built-in test
/// corpus. All matching logic lives in packages/recipe_engine; this
/// file is only the thin UI over it and the service interfaces, per
/// decision D-002.
class ImageRecipeApp extends StatelessWidget {
  const ImageRecipeApp({super.key, this.store, this.dataSource});

  /// Injectable for tests; defaults to the on-device JSON file store.
  final InventoryStore? store;

  /// Injectable for tests; defaults to the built-in test corpus.
  final RecipeDataSource? dataSource;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Image Recipe Generator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: HomePage(store: store, dataSource: dataSource),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.store, this.dataSource});

  final InventoryStore? store;
  final RecipeDataSource? dataSource;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _normalizer = IngredientNormalizer();

  final _matcher = RecipeMatcher();
  final _entryController = TextEditingController();

  InventoryStore? _store;
  List<Ingredient> _inventory = [];
  List<Recipe> _recipes = [];
  bool _staplesEnabled = true;
  int _tab = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _store = widget.store ?? await _defaultStore();
    final dataSource = widget.dataSource ?? BuiltInRecipeDataSource();
    final inventory = await _store!.loadInventory();
    final recipes = await dataSource.loadRecipes();
    if (!mounted) return;
    setState(() {
      _inventory = inventory;
      _recipes = recipes;
      _loading = false;
    });
  }

  Future<InventoryStore> _defaultStore() async {
    final dir = await getApplicationDocumentsDirectory();
    return JsonFileInventoryStore(File('${dir.path}/inventory.json'));
  }

  Future<void> _persist() async {
    await _store?.saveInventory(_inventory);
  }

  /// Names the entry field can suggest: every ingredient the corpus
  /// uses, plus the normalizer's synonym vocabulary, so typing
  /// "scallion" finds "green onion" as the same thing.
  List<String> get _suggestions {
    final query = _normalizer.normalize(_entryController.text);
    if (query.isEmpty) return const [];
    final names = <String>{
      for (final recipe in _recipes)
        for (final line in recipe.ingredients) line.ingredientName,
      ..._normalizer.vocabulary,
    };
    return names
        .where((name) => _normalizer.normalize(name).contains(query))
        .take(6)
        .toList();
  }

  void _addIngredient(String raw) {
    final name = raw.trim();
    if (name.isEmpty) return;
    final key = _normalizer.normalize(name);
    if (_inventory.any((item) => item.normalizedName == key)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$name is already in your inventory')),
      );
      return;
    }
    setState(() {
      _inventory = [..._inventory, Ingredient(name: name)];
      _entryController.clear();
    });
    _persist();
  }

  void _removeIngredient(Ingredient item) {
    setState(() {
      _inventory = _inventory.where((i) => i != item).toList();
    });
    _persist();
  }

  void _toggleUseFirst(Ingredient item) {
    setState(() {
      _inventory = [
        for (final i in _inventory)
          if (i == item) i.copyWith(useFirst: !i.useFirst) else i,
      ];
    });
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Image Recipe Generator')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tab == 0
              ? _inventoryTab()
              : _recipesTab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.kitchen),
            label: 'My ingredients',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Cook now',
          ),
        ],
      ),
    );
  }

  Widget _inventoryTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _entryController,
                decoration: const InputDecoration(
                  labelText: 'Add an ingredient',
                  hintText: 'For example: eggs, scallions, canned tomatoes',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: _addIngredient,
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: FilledButton(
                onPressed: () => _addIngredient(_entryController.text),
                child: const Text('Add'),
              ),
            ),
          ],
        ),
        for (final suggestion in _suggestions)
          ListTile(
            dense: true,
            leading: const Icon(Icons.add),
            title: Text(suggestion),
            onTap: () => _addIngredient(suggestion),
          ),
        const SizedBox(height: 8),
        SwitchListTile(
          title: const Text('Count staples as on hand'),
          subtitle: const Text(
            'Salt, black pepper, cooking oil, butter, flour, sugar, and '
            'common dried spices.',
          ),
          value: _staplesEnabled,
          onChanged: (value) => setState(() => _staplesEnabled = value),
        ),
        const Divider(),
        if (_inventory.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Nothing here yet. Type what you have in your fridge and '
              'pantry, then check the Cook now tab.',
              textAlign: TextAlign.center,
            ),
          ),
        for (final item in _inventory)
          ListTile(
            title: Text(item.name),
            subtitle: item.useFirst ? const Text('Use first') : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    item.useFirst ? Icons.star : Icons.star_border,
                    color: item.useFirst ? Colors.amber : null,
                  ),
                  tooltip: 'Use first',
                  onPressed: () => _toggleUseFirst(item),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Remove',
                  onPressed: () => _removeIngredient(item),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _recipesTab() {
    if (_inventory.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Add some ingredients first, and the recipes you can cook '
            'with them will appear here.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final matches = _matcher.match(
      inventory: _inventory,
      recipes: _recipes,
      staplesEnabled: _staplesEnabled,
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Cook now',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          _staplesEnabled
              ? 'Staples counted as on hand: salt, black pepper, cooking '
                  'oil, butter, flour, sugar, and common dried spices.'
              : 'Staples not counted: every ingredient must be in your '
                  'inventory.',
        ),
        const SizedBox(height: 12),
        if (matches.isEmpty)
          const Text(
            'No recipe in the current set uses only what you have. '
            'Adding a few more ingredients usually unlocks several.',
          ),
        for (final match in matches)
          Card(
            child: ListTile(
              title: Text(match.recipe.title),
              subtitle: Text(
                [
                  if (match.recipe.totalMinutes != null)
                    '${match.recipe.totalMinutes} min',
                  if (match.recipe.servings != null)
                    'serves ${match.recipe.servings}',
                  if (match.useFirstCount > 0)
                    'uses ${match.useFirstCount} use-first ingredient'
                        '${match.useFirstCount == 1 ? '' : 's'}',
                  'Uses: ${match.recipe.ingredients.map((l) => l.ingredientName).join(', ')}',
                ].join('\n'),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }
}
