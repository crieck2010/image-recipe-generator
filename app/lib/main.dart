import 'dart:io';

import 'package:flutter/services.dart' as flutter_services;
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
  const ImageRecipeApp({super.key, this.store, this.dataSource, this.shoppingStore});

  /// Injectable for tests; defaults to the on-device JSON file store.
  final InventoryStore? store;

  /// Injectable for tests; defaults to the built-in test corpus.
  final RecipeDataSource? dataSource;

  /// Injectable for tests; defaults to a JSON file beside the inventory.
  final ShoppingListStore? shoppingStore;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Image Recipe Generator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: HomePage(
        store: store,
        dataSource: dataSource,
        shoppingStore: shoppingStore,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.store, this.dataSource, this.shoppingStore});

  final InventoryStore? store;
  final RecipeDataSource? dataSource;
  final ShoppingListStore? shoppingStore;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _normalizer = IngredientNormalizer();

  final _matcher = RecipeMatcher();
  final _entryController = TextEditingController();

  InventoryStore? _store;
  ShoppingListStore? _shoppingStore;
  List<Ingredient> _inventory = [];
  List<Recipe> _recipes = [];
  List<ShoppingListItem> _shoppingList = [];
  bool _staplesEnabled = true;
  int _tab = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // Any store failure degrades to empty state, never an endless
    // loading spinner: the app must always reach a usable screen.
    try {
      _store = widget.store ?? await _defaultStore();
      _shoppingStore = widget.shoppingStore ?? await _defaultShoppingStore();
      final dataSource = widget.dataSource ?? await _defaultDataSource();
      final inventory = await _store!.loadInventory();
      final recipes = await dataSource.loadRecipes();
      final shoppingList = await _shoppingStore!.load();
      if (!mounted) return;
      setState(() {
        _inventory = inventory;
        _recipes = recipes;
        _shoppingList = shoppingList;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<ShoppingListStore> _defaultShoppingStore() async {
    final dir = await getApplicationDocumentsDirectory();
    return JsonFileShoppingListStore(File('${dir.path}/shopping_list.json'));
  }

  Future<void> _persistShoppingList() async {
    await _shoppingStore?.save(_shoppingList);
  }

  /// True when every missing ingredient of [match] is on the shopping
  /// list credited to this recipe.
  bool _isOnShoppingList(RecipeMatch match) {
    const normalizer = IngredientNormalizer();
    return match.missingIngredients.every((key) {
      return _shoppingList.any(
        (item) =>
            normalizer.normalize(item.displayName) == key &&
            item.forRecipes.contains(match.recipe.title),
      );
    });
  }

  void _toggleShoppingList(RecipeMatch match) {
    const normalizer = IngredientNormalizer();
    setState(() {
      if (_isOnShoppingList(match)) {
        _shoppingList = [
          for (final item in _shoppingList)
            if (match.missingIngredients
                .contains(normalizer.normalize(item.displayName)))
              ShoppingListItem(
                displayName: item.displayName,
                forRecipes: [
                  for (final title in item.forRecipes)
                    if (title != match.recipe.title) title,
                ],
              )
            else
              item,
        ]..removeWhere((item) => item.forRecipes.isEmpty);
      } else {
        final items = [..._shoppingList];
        for (var i = 0; i < match.missingIngredients.length; i++) {
          final key = match.missingIngredients[i];
          final index = items.indexWhere(
            (item) => normalizer.normalize(item.displayName) == key,
          );
          if (index >= 0) {
            final existing = items[index];
            if (!existing.forRecipes.contains(match.recipe.title)) {
              items[index] = ShoppingListItem(
                displayName: existing.displayName,
                forRecipes: [...existing.forRecipes, match.recipe.title],
              );
            }
          } else {
            items.add(
              ShoppingListItem(
                displayName: match.missingDisplayNames[i],
                forRecipes: [match.recipe.title],
              ),
            );
          }
        }
        items.sort((a, b) => a.displayName.compareTo(b.displayName));
        _shoppingList = items;
      }
    });
    _persistShoppingList();
  }

  void _openShoppingList() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ShoppingListPage(
          items: _shoppingList,
          onRemove: (item) {
            setState(() {
              _shoppingList = _shoppingList.where((i) => i != item).toList();
            });
            _persistShoppingList();
          },
          onClear: () {
            setState(() => _shoppingList = []);
            _persistShoppingList();
          },
        ),
      ),
    );
  }

  /// The full corpus (Milestone 2, decision D-009): the bundled
  /// TheMealDB data plus the project's own curated recipes as the
  /// standing supplement.
  Future<RecipeDataSource> _defaultDataSource() async {
    final mealDbJson = await flutter_services.rootBundle
        .loadString('assets/recipes_mealdb.json');
    return CompositeRecipeDataSource([
      BuiltInRecipeDataSource(),
      MealDbDataSource(mealDbJson),
    ]);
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
      appBar: AppBar(
        title: const Text('Image Recipe Generator'),
        actions: [
          IconButton(
            icon: Badge(
              label: Text('${_shoppingList.length}'),
              isLabelVisible: _shoppingList.isNotEmpty,
              child: const Icon(Icons.shopping_basket_outlined),
            ),
            tooltip: 'Shopping list',
            onPressed: _openShoppingList,
          ),
        ],
      ),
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

  // Results filter state (Milestone 2).
  String _query = '';
  int? _maxMinutes;
  String? _mealType;
  bool _vegetarianOnly = false;
  bool _veganOnly = false;
  final Set<String> _excludedAllergens = {};

  RecipeFilter get _filter => RecipeFilter(
        query: _query,
        maxMinutes: _maxMinutes,
        mealTypes: _mealType == null ? const {} : {_mealType!},
        vegetarianOnly: _vegetarianOnly,
        veganOnly: _veganOnly,
        excludedAllergens: _excludedAllergens,
      );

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
    final allMatches = _matcher.match(
      inventory: _inventory,
      recipes: _recipes,
      staplesEnabled: _staplesEnabled,
    );
    final filter = _filter;
    final matches =
        allMatches.where((m) => filter.allows(m.recipe)).toList();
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
        TextField(
          decoration: const InputDecoration(
            labelText: 'Search recipes',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final type in const ['breakfast', 'lunch', 'dinner', 'snack'])
              ChoiceChip(
                label: Text(type),
                selected: _mealType == type,
                onSelected: (selected) =>
                    setState(() => _mealType = selected ? type : null),
              ),
            for (final minutes in const [15, 30, 45])
              ChoiceChip(
                label: Text('under $minutes min'),
                selected: _maxMinutes == minutes,
                onSelected: (selected) =>
                    setState(() => _maxMinutes = selected ? minutes : null),
              ),
            FilterChip(
              label: const Text('Vegetarian'),
              selected: _vegetarianOnly,
              onSelected: (selected) =>
                  setState(() => _vegetarianOnly = selected),
            ),
            FilterChip(
              label: const Text('Vegan'),
              selected: _veganOnly,
              onSelected: (selected) => setState(() => _veganOnly = selected),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final allergen in Allergens.names)
              FilterChip(
                label: Text('No $allergen'),
                selected: _excludedAllergens.contains(allergen),
                onSelected: (selected) => setState(() {
                  if (selected) {
                    _excludedAllergens.add(allergen);
                  } else {
                    _excludedAllergens.remove(allergen);
                  }
                }),
              ),
          ],
        ),
        if (_excludedAllergens.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Allergen filters check ingredient lists only. They are '
              'not certified allergen data: an allergen can hide inside '
              'a packaged or compound ingredient.',
            ),
          ),
        if (_maxMinutes != null)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Recipes with no stated cooking time are hidden while a '
              'time limit is set.',
            ),
          ),
        const SizedBox(height: 8),
        Text(
          filter.isActive
              ? '${matches.length} of ${allMatches.length} matches shown'
              : '${matches.length} matches',
        ),
        const SizedBox(height: 8),
        if (matches.isEmpty)
          const Text(
            'No recipe you can cook fits these filters. Loosening a '
            'filter, or adding a few more ingredients, usually unlocks '
            'several.',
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
                  if (match.recipe.category != null) match.recipe.category!,
                  if (match.useFirstCount > 0)
                    'uses ${match.useFirstCount} use-first ingredient'
                        '${match.useFirstCount == 1 ? '' : 's'}',
                  'Uses: ${match.recipe.ingredients.map((l) => l.ingredientName).join(', ')}',
                ].join('\n'),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RecipeDetailPage(recipe: match.recipe),
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 16),
        const Divider(),
        Text(
          'Willing to buy up to',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (var n = 0; n <= 5; n++)
              ChoiceChip(
                label: Text('$n'),
                selected: _buyN == n,
                onSelected: (_) => setState(() => _buyN = n),
              ),
          ],
        ),
        const Text('more ingredients'),
        if (_buyN > 0) ...[
          const SizedBox(height: 12),
          Text(
            'With up to $_buyN more ingredient${_buyN == 1 ? '' : 's'}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ..._nearMatchCards(),
        ],
        const SizedBox(height: 16),
        const Text(
          'Recipe data and imagery: TheMealDB (themealdb.com), plus '
          'recipes written for this app.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // Buy-N state (Milestone 3).
  int _buyN = 0;

  List<Widget> _nearMatchCards() {
    final near = _matcher
        .nearMatches(
          inventory: _inventory,
          recipes: _recipes,
          maxMissing: _buyN,
          staplesEnabled: _staplesEnabled,
        )
        .where((m) => _filter.allows(m.recipe))
        .toList();
    if (near.isEmpty) {
      return const [
        Text('No recipes are within that many ingredients of what you have.'),
      ];
    }
    return [
      for (final match in near)
        Card(
          child: ListTile(
            title: Text(match.recipe.title),
            subtitle: Text(
              'Missing: ${match.missingDisplayNames.join(', ')}',
            ),
            trailing: IconButton(
              icon: Icon(
                _isOnShoppingList(match)
                    ? Icons.playlist_add_check
                    : Icons.playlist_add,
              ),
              tooltip: _isOnShoppingList(match)
                  ? 'Remove missing ingredients from shopping list'
                  : 'Add missing ingredients to shopping list',
              onPressed: () => _toggleShoppingList(match),
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RecipeDetailPage(recipe: match.recipe),
                ),
              );
            },
          ),
        ),
    ];
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }
}

/// Shopping list screen (Milestone 3): the collected missing
/// ingredients, each naming the recipes it unlocks, shareable as
/// plain text through the clipboard.
class ShoppingListPage extends StatefulWidget {
  const ShoppingListPage({
    super.key,
    required this.items,
    required this.onRemove,
    required this.onClear,
  });

  final List<ShoppingListItem> items;
  final void Function(ShoppingListItem item) onRemove;
  final void Function() onClear;

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  late List<ShoppingListItem> items;

  @override
  void initState() {
    super.initState();
    items = List.of(widget.items);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Clear list',
              onPressed: () {
                widget.onClear();
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
      body: items.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Nothing on the list yet. Set "Willing to buy up to" '
                  'above zero on the Cook now tab and add a recipe\'s '
                  'missing ingredients.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final item in items)
                  ListTile(
                    title: Text(item.displayName),
                    subtitle: Text('for ${item.forRecipes.join(', ')}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Remove',
                      onPressed: () {
                        widget.onRemove(item);
                        setState(() => items.remove(item));
                      },
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy as plain text'),
                  onPressed: () async {
                    final text =
                        const ShoppingListBuilder().toPlainText(items);
                    await flutter_services.Clipboard.setData(
                      flutter_services.ClipboardData(text: text),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Shopping list copied as plain text'),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
    );
  }
}

/// Recipe detail screen (Milestone 2): quantities, servings, time,
/// step by step instructions, and source attribution.
///
/// Servings scaling (decision D-008): when the recipe states servings,
/// a stepper scales to the target servings. TheMealDB states no
/// servings, so its recipes scale by a plain multiplier instead. Lines
/// without a numeric quantity are shown exactly as written.
class RecipeDetailPage extends StatefulWidget {
  const RecipeDetailPage({super.key, required this.recipe});

  final Recipe recipe;

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  static const _scaler = RecipeScaler();

  late int _servings;
  double _factor = 1;

  @override
  void initState() {
    super.initState();
    _servings = widget.recipe.servings ?? 1;
  }

  Recipe get _displayed {
    final base = widget.recipe;
    if (base.servings != null) {
      return _scaler.scaleToServings(base, _servings);
    }
    return _scaler.scale(base, _factor);
  }

  String _lineText(RecipeIngredient line) {
    final parts = <String>[
      if (line.quantity != null) formatQuantity(line.quantity!),
      if (line.unit != null) line.unit!,
      line.ingredientName,
    ];
    return parts.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final displayed = _displayed;
    return Scaffold(
      appBar: AppBar(title: Text(recipe.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            [
              if (recipe.totalMinutes != null) '${recipe.totalMinutes} min',
              if (recipe.category != null) recipe.category!,
              if (recipe.mealType != null) recipe.mealType!,
            ].join(' · '),
          ),
          const SizedBox(height: 12),
          if (recipe.servings != null) ...[
            Row(
              children: [
                const Text('Servings'),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _servings > 1
                      ? () => setState(() => _servings--)
                      : null,
                ),
                Text('$_servings'),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _servings < 24
                      ? () => setState(() => _servings++)
                      : null,
                ),
              ],
            ),
          ] else ...[
            const Text('Scale quantities'),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                for (final factor in const [0.5, 1.0, 2.0, 3.0])
                  ChoiceChip(
                    label: Text('${formatQuantity(factor)}x'),
                    selected: _factor == factor,
                    onSelected: (_) => setState(() => _factor = factor),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'This recipe does not state servings, so quantities '
              'scale by multiplier.',
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Ingredients',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final line in displayed.ingredients)
            ListTile(
              dense: true,
              leading: const Icon(Icons.fiber_manual_record, size: 8),
              title: Text(_lineText(line)),
            ),
          const SizedBox(height: 12),
          Text(
            'Method',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (var i = 0; i < recipe.instructions.length; i++)
            ListTile(
              dense: true,
              leading: CircleAvatar(
                radius: 12,
                child: Text('${i + 1}', style: const TextStyle(fontSize: 11)),
              ),
              title: Text(recipe.instructions[i]),
            ),
          const SizedBox(height: 16),
          if (recipe.id.startsWith('mealdb-'))
            const Text(
              'Recipe data: TheMealDB (themealdb.com)',
              textAlign: TextAlign.center,
            ),
          if (recipe.sourceUrl != null)
            Text(
              'Source: ${recipe.sourceUrl}',
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}
