import 'normalizer.dart';
import 'recipe.dart';

/// Allergen ingredient sets, matched on normalized ingredient names.
///
/// These are ingredient-list checks, computed from what a recipe says
/// it contains (Milestone 2, decision D-008). They are NOT certified
/// allergen data: a recipe can contain an allergen inside a compound
/// ingredient these sets do not name. The app labels the filters
/// accordingly, in plain language, wherever they appear.
class Allergens {
  Allergens._();

  static const Map<String, Set<String>> ingredientKeys = {
    'Peanut': {'peanut', 'peanut butter'},
    'Tree nut': {
      'almond',
      'walnut',
      'cashew',
      'pecan',
      'hazelnut',
      'pistachio',
      'macadamia nut',
      'brazil nut',
      'pine nut',
      'chestnut',
    },
    'Shellfish': {
      'shrimp',
      'prawn',
      'crab',
      'lobster',
      'scallop',
      'mussel',
      'clam',
      'oyster',
      'squid',
    },
    'Fish': {
      'salmon',
      'tuna',
      'canned tuna',
      'cod',
      'haddock',
      'trout',
      'sardine',
      'anchovy',
      'sea bass',
      'fish sauce',
      'fish',
    },
    'Egg': {'egg'},
    'Dairy': {
      'milk',
      'butter',
      'cream',
      'heavy cream',
      'cheese',
      'cheddar cheese',
      'mozzarella cheese',
      'parmesan cheese',
      'cream cheese',
      'yogurt',
      'greek yogurt',
      'sour cream',
    },
    'Gluten': {
      'flour',
      'pasta',
      'bread',
      'flour tortilla',
      'couscous',
      'breadcrumb',
      'soy sauce',
    },
    'Soy': {'soy sauce', 'tofu', 'edamame', 'soy milk', 'miso'},
  };

  static List<String> get names => ingredientKeys.keys.toList();
}

/// Ingredient-based diet classification.
///
/// A recipe counts as vegetarian when none of its ingredients is meat,
/// fish, or shellfish, and vegan when it is also free of egg, dairy,
/// and honey. A corpus category of Vegetarian or Vegan is trusted
/// first. Like the allergen sets, this is computed from ingredient
/// lists, not certified data.
class DietClassifier {
  const DietClassifier({IngredientNormalizer? normalizer})
      : _normalizer = normalizer ?? const IngredientNormalizer();

  final IngredientNormalizer _normalizer;

  static const Set<String> _meatAndFish = {
    'beef',
    'ground beef',
    'chicken',
    'chicken breast',
    'pork',
    'lamb',
    'bacon',
    'ham',
    'sausage',
    'turkey',
    'duck',
    'veal',
    'venison',
    'salami',
    'pepperoni',
    'prosciutto',
    'chorizo',
    'anchovy',
    'salmon',
    'tuna',
    'canned tuna',
    'cod',
    'haddock',
    'trout',
    'sardine',
    'sea bass',
    'fish',
    'shrimp',
    'prawn',
    'crab',
    'lobster',
    'scallop',
    'mussel',
    'clam',
    'oyster',
    'squid',
    'gelatin',
  };

  Set<String> _keys(Recipe recipe) =>
      recipe.ingredients.map((l) => _normalizer.normalize(l.ingredientName)).toSet();

  bool isVegetarian(Recipe recipe) {
    final category = recipe.category?.toLowerCase();
    if (category == 'vegetarian' || category == 'vegan') return true;
    return !_keys(recipe).any(_meatAndFish.contains);
  }

  bool isVegan(Recipe recipe) {
    if (recipe.category?.toLowerCase() == 'vegan') return true;
    if (!isVegetarian(recipe)) return false;
    final keys = _keys(recipe);
    final dairy = Allergens.ingredientKeys['Dairy']!;
    return !keys.any(
      (k) => dairy.contains(k) || k == 'egg' || k == 'honey',
    );
  }
}

/// Search and filter state for the results screen (Milestone 2):
/// title search, maximum time, meal type, diet, allergen exclusions.
class RecipeFilter {
  const RecipeFilter({
    this.query = '',
    this.maxMinutes,
    this.mealTypes = const {},
    this.vegetarianOnly = false,
    this.veganOnly = false,
    this.excludedAllergens = const {},
  });

  /// Free text matched against the recipe title, case-insensitively.
  final String query;

  /// Recipes stating a longer time are excluded. Recipes with no time
  /// stated are excluded too while this is set: an unknown time cannot
  /// be shown to fit a limit. The UI says so.
  final int? maxMinutes;

  /// Lowercase meal types (breakfast, lunch, dinner, snack). Empty
  /// means all.
  final Set<String> mealTypes;

  final bool vegetarianOnly;
  final bool veganOnly;

  /// Allergen names from [Allergens.ingredientKeys] to exclude.
  final Set<String> excludedAllergens;

  bool get isActive =>
      query.trim().isNotEmpty ||
      maxMinutes != null ||
      mealTypes.isNotEmpty ||
      vegetarianOnly ||
      veganOnly ||
      excludedAllergens.isNotEmpty;

  bool allows(Recipe recipe, {DietClassifier diet = const DietClassifier()}) {
    if (query.trim().isNotEmpty &&
        !recipe.title.toLowerCase().contains(query.trim().toLowerCase())) {
      return false;
    }
    if (maxMinutes != null) {
      final minutes = recipe.totalMinutes;
      if (minutes == null || minutes > maxMinutes!) return false;
    }
    if (mealTypes.isNotEmpty &&
        !(recipe.mealType != null && mealTypes.contains(recipe.mealType))) {
      return false;
    }
    if (veganOnly && !diet.isVegan(recipe)) return false;
    if (vegetarianOnly && !diet.isVegetarian(recipe)) return false;
    if (excludedAllergens.isNotEmpty) {
      const normalizer = IngredientNormalizer();
      final keys = recipe.ingredients
          .map((l) => normalizer.normalize(l.ingredientName))
          .toSet();
      for (final allergen in excludedAllergens) {
        final set = Allergens.ingredientKeys[allergen];
        if (set != null && keys.any(set.contains)) return false;
      }
    }
    return true;
  }
}
