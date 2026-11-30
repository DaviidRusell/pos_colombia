/// Unidades de venta. Las cantidades son enteros en la unidad mínima:
/// 1 para unidades; milésimas (1,25 kg = 1250) para productos por peso.
enum UnitType {
  unit('Unidad', 'und', 1),
  kg('Kilogramo', 'kg', 1000),
  lb('Libra', 'lb', 1000);

  const UnitType(this.label, this.symbol, this.scale);

  final String label;
  final String symbol;
  final int scale;

  bool get isWeight => scale > 1;

  /// Valor de [quantity] a un precio por unidad, redondeado al peso.
  int amountFor(int unitAmount, int quantity) => scale == 1
      ? unitAmount * quantity
      : (unitAmount * quantity + scale ~/ 2) ~/ scale;

  /// Convierte gramos leídos de una báscula a la cantidad de esta unidad.
  int fromGrams(int grams) => switch (this) {
        UnitType.unit => 0,
        UnitType.kg => grams,
        UnitType.lb => (grams / 0.45359237).round(),
      };
}

/// 1250 (kg) -> "1,25"; unidades -> "3".
String formatQuantity(int quantity, UnitType unit) {
  if (!unit.isWeight) return '$quantity';
  final whole = quantity ~/ 1000;
  final fraction = (quantity % 1000)
      .toString()
      .padLeft(3, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  return fraction.isEmpty ? '$whole' : '$whole,$fraction';
}

/// 1250 (kg) -> "1,25 kg"; unidades -> "3".
String formatQuantityWithUnit(int quantity, UnitType unit) => unit.isWeight
    ? '${formatQuantity(quantity, unit)} ${unit.symbol}'
    : '$quantity';

/// Texto escrito por el usuario -> cantidad entera. Null si no es válido.
/// En productos por peso acepta coma o punto decimal (hasta 3 decimales).
int? parseQuantity(String text, UnitType unit) {
  final normalized = text.trim().replaceAll(',', '.');
  if (!unit.isWeight) {
    return RegExp(r'^\d+$').hasMatch(normalized) ? int.parse(normalized) : null;
  }
  final match = RegExp(r'^(\d*)(?:\.(\d{1,3}))?$').firstMatch(normalized);
  if (match == null) return null;
  final wholeText = match.group(1)!;
  final fractionText = match.group(2);
  if (wholeText.isEmpty && fractionText == null) return null;
  final whole = wholeText.isEmpty ? 0 : int.parse(wholeText);
  final fraction = int.parse((fractionText ?? '').padRight(3, '0'));
  return whole * 1000 + fraction;
}