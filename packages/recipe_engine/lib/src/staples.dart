import 'normalizer.dart';

/// The staples set: ingredients a kitchen is assumed to always have.
///
/// Decision D-007: a staples toggle, on by default, treats a short
/// editable list as always on hand, and the results screen says so
/// plainly. The list is data, not code: the app passes the user's edited
/// list in, and this class only normalizes and answers membership.
class Staples {
  Staples(Iterable<String> names, {IngredientNormalizer? normalizer})
      : _normalizer = normalizer ?? const IngredientNormalizer(),
        names = Set.unmodifiable(
          names.map((n) => (normalizer ?? const IngredientNormalizer()).normalize(n)),
        );

  final IngredientNormalizer _normalizer;

  /// Normalized staple names.
  final Set<String> names;

  /// The default staples list from decision D-007: salt, black pepper,
  /// cooking oil, butter, flour, sugar, and common dried spices.
  static const List<String> defaultNames = [
    'salt',
    'black pepper',
    'cooking oil',
    'butter',
    'flour',
    'sugar',
    'paprika',
    'cumin',
    'chili powder',
    'garlic powder',
    'onion powder',
    'dried oregano',
    'cinnamon',
  ];

  factory Staples.defaults() => Staples(defaultNames);

  /// True when [rawName] normalizes to a staple.
  bool contains(String rawName) => names.contains(_normalizer.normalize(rawName));
}
