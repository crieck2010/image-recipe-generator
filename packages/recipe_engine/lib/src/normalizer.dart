/// Turns a raw ingredient name, however it was typed, written in a
/// recipe, or recognized from a photo, into the canonical matching key.
///
/// The same normalization runs on inventory items and on recipe
/// ingredient lines, so the two sides always meet on equal terms:
/// lowercasing, whitespace and punctuation cleanup, simple English
/// singularization, then synonym canonicalization.
///
/// The rules are deliberately simple and documented, not clever. A name
/// the rules get wrong is fixed by adding a synonym entry, never by
/// adding a special case to matching.
class IngredientNormalizer {
  const IngredientNormalizer();

  /// Synonym table: variant name (already singularized and lowercased)
  /// to canonical name. Canonical names are the names recipes in the
  /// corpus use.
  static const Map<String, String> synonyms = {
    'scallion': 'green onion',
    'spring onion': 'green onion',
    'chickpea': 'garbanzo bean',
    'aubergine': 'eggplant',
    'courgette': 'zucchini',
    'capsicum': 'bell pepper',
    'coriander leaf': 'cilantro',
    'icing sugar': 'powdered sugar',
    'confectioners sugar': 'powdered sugar',
    'caster sugar': 'sugar',
    'granulated sugar': 'sugar',
    'brown rice': 'rice',
    'white rice': 'rice',
    'jasmine rice': 'rice',
    'basmati rice': 'rice',
    'long grain rice': 'rice',
    'vegetable oil': 'cooking oil',
    'canola oil': 'cooking oil',
    'sunflower oil': 'cooking oil',
    'avocado oil': 'cooking oil',
    'spaghetti': 'pasta',
    'penne': 'pasta',
    'fusilli': 'pasta',
    'macaroni': 'pasta',
    'fettuccine': 'pasta',
    'linguine': 'pasta',
    'rigatoni': 'pasta',
    'rotini': 'pasta',
    'ground black pepper': 'black pepper',
    'table salt': 'salt',
    'sea salt': 'salt',
    'kosher salt': 'salt',
    'chilli powder': 'chili powder',
    'chilli': 'chili pepper',
    'chile': 'chili pepper',
    'double cream': 'heavy cream',
    'single cream': 'heavy cream',
    'whipping cream': 'heavy cream',
    'sour cream': 'sour cream',
    'greek yoghurt': 'greek yogurt',
    'yoghurt': 'yogurt',
    'minced beef': 'ground beef',
    'beef mince': 'ground beef',
    'minced chicken': 'ground chicken',
    'chicken fillet': 'chicken breast',
    'spring greens': 'lettuce',
    'cos lettuce': 'lettuce',
    'romaine lettuce': 'lettuce',
    'iceberg lettuce': 'lettuce',
  };

  /// Words that end in s but are not plurals, or whose singular keeps
  /// the s. Checked before the generic plural rules.
  static const Set<String> _notPlural = {
    'rice',
    'cheese',
    'hummus',
    'couscous',
    'molasses',
    'watercress',
    'swiss chard',
    'asparagus',
    'oats',
    'rolled oats',
    'grits',
  };

  /// The canonical matching key for [raw].
  String normalize(String raw) {
    var name = raw.toLowerCase().trim();
    // Drop anything in parentheses, for example "tomatoes (canned)".
    name = name.replaceAll(RegExp(r'\([^)]*\)'), ' ');
    // Punctuation becomes spaces, then whitespace collapses.
    name = name.replaceAll(RegExp(r'[^a-z0-9 ]'), ' ');
    name = name.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (name.isEmpty) return name;
    name = _singularizePhrase(name);
    return synonyms[name] ?? name;
  }

  /// Singularizes the last word of a phrase, which is where English
  /// puts the plural for ingredient names (green onions, cherry
  /// tomatoes).
  String _singularizePhrase(String name) {
    if (_notPlural.contains(name)) return name;
    final words = name.split(' ');
    words[words.length - 1] = _singularizeWord(words.last);
    return words.join(' ');
  }

  String _singularizeWord(String word) {
    if (word.length < 3) return word;
    if (_notPlural.contains(word)) return word;
    // strawberries -> strawberry, tomatoes -> tomato.
    if (word.endsWith('ies') && word.length > 3) {
      return '${word.substring(0, word.length - 3)}y';
    }
    if (word.endsWith('oes') || word.endsWith('ches') || word.endsWith('shes')) {
      return word.substring(0, word.length - 2);
    }
    // eggs -> egg, onions -> onion, peas -> pea. Words ending in ss or
    // us (glass, cactus) are not plurals of this shape.
    if (word.endsWith('s') && !word.endsWith('ss') && !word.endsWith('us')) {
      return word.substring(0, word.length - 1);
    }
    return word;
  }

  /// Every name the app can suggest while the user types: canonical
  /// names plus their variants, sorted. Used by the inventory entry
  /// search in the app.
  List<String> get vocabulary {
    final names = <String>{...synonyms.keys, ...synonyms.values};
    return names.toList()..sort();
  }
}
