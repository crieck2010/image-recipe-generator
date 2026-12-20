import 'normalizer.dart';

/// An ingredient the user has on hand.
///
/// [normalizedName] is the matching key, produced by
/// [IngredientNormalizer]: two ingredients with the same normalized
/// name are the same ingredient, however they were typed or recognized,
/// and synonyms (scallion, green onion) collapse to one canonical name.
class Ingredient {
  Ingredient({
    required String name,
    this.category,
    this.perishable = false,
    this.useFirst = false,
  }) : name = name.trim();

  /// Display name as the user or recognition provided it.
  final String name;

  /// Broad category, for example produce, dairy, meat, pantry. Optional.
  final String? category;

  /// True for ingredients that spoil: fresh produce, dairy, meat.
  final bool perishable;

  /// True when the user marks this ingredient as needing use soon.
  /// Adopted into version 1 by decision D-008: recipes using use-first
  /// ingredients rank higher (Milestone 1 ranking).
  final bool useFirst;

  static const IngredientNormalizer _normalizer = IngredientNormalizer();

  /// Canonical matching key for this ingredient.
  String get normalizedName => _normalizer.normalize(name);

  Ingredient copyWith({bool? useFirst, String? category, bool? perishable}) {
    return Ingredient(
      name: name,
      category: category ?? this.category,
      perishable: perishable ?? this.perishable,
      useFirst: useFirst ?? this.useFirst,
    );
  }

  Map<String, Object?> toJson() => {
        'name': name,
        'category': category,
        'perishable': perishable,
        'useFirst': useFirst,
      };

  factory Ingredient.fromJson(Map<String, Object?> json) {
    return Ingredient(
      name: json['name'] as String,
      category: json['category'] as String?,
      perishable: json['perishable'] as bool? ?? false,
      useFirst: json['useFirst'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Ingredient && other.normalizedName == normalizedName;

  @override
  int get hashCode => normalizedName.hashCode;

  @override
  String toString() => 'Ingredient($name)';
}
