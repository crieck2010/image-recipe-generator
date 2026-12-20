import 'package:recipe_engine/recipe_engine.dart';

void main() {
  final eggs = Ingredient(name: 'Eggs', category: 'dairy', perishable: true);
  print('${eggs.name} -> ${eggs.normalizedName}');
}
