/// Core engine for Image Recipe Generator.
///
/// Pure Dart, zero UI framework imports. This package holds the data
/// models and, from Milestone 1 onward, the ingredient normalization and
/// recipe matching logic. It must never import the services layer or
/// Flutter: the UI and services depend on the engine, never the reverse.
library;

export 'src/ingredient.dart';
export 'src/matcher.dart';
export 'src/normalizer.dart';
export 'src/recipe.dart';
export 'src/staples.dart';
