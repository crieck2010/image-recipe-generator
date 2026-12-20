/// One ingredient a recognition provider thinks it sees in a photo.
///
/// Recognition output is a suggestion, never the truth (decision D-003):
/// the app always presents these to the user for review and correction
/// before any recipe matching runs.
class RecognizedIngredient {
  const RecognizedIngredient({required this.name, required this.confidence});

  /// Ingredient name as the provider reported it.
  final String name;

  /// Provider confidence, 0.0 to 1.0. Providers that do not report a
  /// confidence report 0.0, which the UI treats as unflagged low
  /// confidence.
  final double confidence;
}

/// Identifies ingredients in kitchen photos.
///
/// The Milestone 4 implementation is a cloud vision provider behind this
/// interface (decision D-004). An on-device implementation can replace
/// it without touching the engine or the UI.
abstract interface class RecognitionService {
  /// Recognizes ingredients in the photos at [imagePaths] (fridge,
  /// pantry, cupboards, one photo per location is typical).
  ///
  /// Implementations must return an empty list when nothing is
  /// recognized, and must throw on provider failure, so the UI can say
  /// plainly that recognition failed and offer manual entry. An
  /// implementation never invents ingredients to fill a result.
  Future<List<RecognizedIngredient>> recognizeIngredients(
    List<String> imagePaths,
  );
}
