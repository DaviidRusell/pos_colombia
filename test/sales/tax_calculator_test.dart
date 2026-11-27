import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/features/sales/domain/tax_calculator.dart';

void main() {
  test('IVA 19% contenido en un precio', () {
    expect(TaxCalculator.includedTax(11900, 19), 1900);
  });

  test('IVA 5% contenido en un precio', () {
    expect(TaxCalculator.includedTax(10500, 5), 500);
  });

  test('sin IVA devuelve cero', () {
    expect(TaxCalculator.includedTax(5000, 0), 0);
  });

  test('redondea al peso más cercano', () {
    // 1000 * 19 / 119 = 159.66
    expect(TaxCalculator.includedTax(1000, 19), 160);
  });
}
