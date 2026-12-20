/// An ingredient the user has on hand.
///
/// [normalizedName] is the matching key: two ingredients with the same
/// normalized name are the same ingredient, however they were typed or
/// recognized. Synonym handling (for example scallion and green onion)
/// lands in Milestone 1 with the normalization table.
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

  /// Lowercased, trimmed name used as the matching key.
  String get normalizedName => name.toLowerCase().trim();

  @override
  bool operator ==(Object other) =>
      other is Ingredient && other.normalizedName == normalizedName;

  @override
  int get hashCode => normalizedName.hashCode;

  @override
  String toString() => 'Ingredient($name)';
}
