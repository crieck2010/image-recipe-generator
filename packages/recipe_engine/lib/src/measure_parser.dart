/// A recipe measure ("1/2 cup", "400g", "2 cloves", "to taste") split
/// into a numeric quantity and a unit, for display and scaling.
class ParsedMeasure {
  const ParsedMeasure({this.quantity, this.unit, required this.raw});

  /// Numeric amount, when the measure states one that can be scaled.
  /// Null for ranges ("2-3"), words ("pinch"), and vague amounts.
  final double? quantity;

  /// The unit text after the quantity ("cup", "g", "cloves"), or the
  /// whole measure when there is no quantity ("to taste").
  final String? unit;

  /// The measure exactly as the source wrote it.
  final String raw;
}

/// Parses free-text measures of the shape recipe corpora use, notably
/// TheMealDB's strMeasure fields (Milestone 2, decision D-009).
///
/// Deliberately conservative: anything ambiguous (ranges, "a pinch",
/// "as needed") parses to a null quantity with the raw text preserved
/// as the unit, so the app displays what the source wrote instead of
/// inventing a number.
class MeasureParser {
  const MeasureParser();

  static const Map<String, double> _unicodeFractions = {
    '½': 0.5,
    '¼': 0.25,
    '¾': 0.75,
    '⅓': 1 / 3,
    '⅔': 2 / 3,
    '⅛': 0.125,
    '⅜': 0.375,
    '⅝': 0.625,
    '⅞': 0.875,
  };

  ParsedMeasure parse(String rawInput) {
    final raw = rawInput.trim();
    if (raw.isEmpty) return ParsedMeasure(raw: raw);
    var rest = raw;

    // Unicode fraction, alone or after a whole number ("1½").
    for (final entry in _unicodeFractions.entries) {
      if (rest.contains(entry.key)) {
        final parts = rest.split(entry.key);
        final whole = double.tryParse(parts[0].trim());
        if (parts.length == 2 && (parts[0].trim().isEmpty || whole != null)) {
          final unit = parts[1].trim();
          return ParsedMeasure(
            quantity: (whole ?? 0) + entry.value,
            unit: unit.isEmpty ? null : unit,
            raw: raw,
          );
        }
      }
    }

    // Ranges ("2-3 cloves") are not single quantities.
    if (RegExp(r'^\d+\s*[-–]\s*\d').hasMatch(rest)) {
      return ParsedMeasure(unit: raw, raw: raw);
    }

    double? quantity;
    // Mixed number: "1 1/2".
    final mixed = RegExp(r'^(\d+)\s+(\d+)\s*/\s*(\d+)').firstMatch(rest);
    if (mixed != null) {
      final denominator = double.parse(mixed.group(3)!);
      if (denominator != 0) {
        quantity =
            double.parse(mixed.group(1)!) + double.parse(mixed.group(2)!) / denominator;
        rest = rest.substring(mixed.end).trim();
      }
    }
    // Plain fraction: "1/2".
    if (quantity == null) {
      final fraction = RegExp(r'^(\d+)\s*/\s*(\d+)').firstMatch(rest);
      if (fraction != null) {
        final denominator = double.parse(fraction.group(2)!);
        if (denominator != 0) {
          quantity = double.parse(fraction.group(1)!) / denominator;
          rest = rest.substring(fraction.end).trim();
        }
      }
    }
    // Plain number, possibly attached to its unit: "400g", "2".
    if (quantity == null) {
      final number = RegExp(r'^(\d+(?:\.\d+)?)').firstMatch(rest);
      if (number != null) {
        quantity = double.parse(number.group(1)!);
        rest = rest.substring(number.end).trim();
      }
    }

    if (quantity == null) {
      return ParsedMeasure(unit: raw, raw: raw);
    }
    return ParsedMeasure(
      quantity: quantity,
      unit: rest.isEmpty ? null : rest,
      raw: raw,
    );
  }
}

/// Formats a quantity for display: whole numbers without a decimal
/// point, common fractions as fractions (0.5 as "1/2"), everything else
/// rounded to at most two decimal places.
String formatQuantity(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  final fractions = <double, String>{
    0.25: '1/4',
    0.5: '1/2',
    0.75: '3/4',
  };
  final whole = value.floor();
  final remainder = value - whole;
  for (final entry in fractions.entries) {
    if ((remainder - entry.key).abs() < 0.02) {
      return whole > 0 ? '$whole ${entry.value}' : entry.value;
    }
  }
  if ((remainder - 1 / 3).abs() < 0.02) {
    return whole > 0 ? '$whole 1/3' : '1/3';
  }
  if ((remainder - 2 / 3).abs() < 0.02) {
    return whole > 0 ? '$whole 2/3' : '2/3';
  }
  final rounded = (value * 100).round() / 100;
  return rounded.toString();
}
