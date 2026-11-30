import 'scale_models.dart';

/// Unidad en la que la báscula envía el peso.
enum ScaleUnit {
  kg(1000),
  g(1),
  lb(453.59237),
  oz(28.349523125);

  const ScaleUnit(this.gramsPerUnit);
  final double gramsPerUnit;
}

/// Interpreta una línea de texto de una báscula, por ejemplo
/// "ST,GS,  1.250kg", "+001.250 kg" o "W: 1250 g".
abstract final class WeightParser {
  static final _number = RegExp(
    r'([+-]?\d+(?:[.,]\d+)?)[\s,]*(kg|g|lb|oz)?',
    caseSensitive: false,
  );
  static final _unstable = RegExp(r'\bUS\b');

  static ScaleReading? parse(
    String frame, {
    ScaleUnit defaultUnit = ScaleUnit.kg,
  }) {
    final text = frame.trim();
    if (text.isEmpty) return null;
    final match = _number.firstMatch(text);
    if (match == null) return null;
    final value = double.tryParse(match.group(1)!.replaceAll(',', '.'));
    if (value == null || value < 0) return null;

    final unit =
        ScaleUnit.values.asNameMap()[match.group(2)?.toLowerCase()] ??
        defaultUnit;
    return ScaleReading(
      grams: (value * unit.gramsPerUnit).round(),
      stable: !_unstable.hasMatch(text.toUpperCase()),
    );
  }
}
