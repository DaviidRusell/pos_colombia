/// Cálculo de IVA con precios que ya lo incluyen. Pesos enteros.
abstract final class TaxCalculator {
  /// IVA contenido en [gross] (valor con IVA) a la tarifa [ratePercent],
  /// redondeado al peso más cercano.
  static int includedTax(int gross, int ratePercent) {
    if (ratePercent <= 0 || gross <= 0) return 0;
    final divisor = 100 + ratePercent;
    return (gross * ratePercent * 2 + divisor) ~/ (2 * divisor);
  }
}
