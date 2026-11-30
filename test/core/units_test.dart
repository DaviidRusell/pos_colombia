import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/units/units.dart';

void main() {
  test('formatea cantidades por peso con coma y sin ceros sobrantes', () {
    expect(formatQuantity(1250, UnitType.kg), '1,25');
    expect(formatQuantity(1000, UnitType.kg), '1');
    expect(formatQuantity(50, UnitType.kg), '0,05');
    expect(formatQuantityWithUnit(2500, UnitType.lb), '2,5 lb');
    expect(formatQuantityWithUnit(7, UnitType.unit), '7');
  });

  test('interpreta lo que escribe el usuario', () {
    expect(parseQuantity('1,25', UnitType.kg), 1250);
    expect(parseQuantity('0.5', UnitType.kg), 500);
    expect(parseQuantity('.5', UnitType.kg), 500);
    expect(parseQuantity('12', UnitType.kg), 12000);
    expect(parseQuantity('1.2345', UnitType.kg), isNull);
    expect(parseQuantity('abc', UnitType.kg), isNull);
    expect(parseQuantity('', UnitType.kg), isNull);
    expect(parseQuantity('3', UnitType.unit), 3);
    expect(parseQuantity('3,5', UnitType.unit), isNull);
  });

  test('calcula el valor al peso más cercano', () {
    expect(UnitType.kg.amountFor(3200, 1250), 4000);
    expect(UnitType.kg.amountFor(3333, 1000), 3333);
    expect(UnitType.kg.amountFor(1000, 333), 333);
    expect(UnitType.unit.amountFor(11900, 3), 35700);
  });

  test('convierte gramos de la báscula a cada unidad', () {
    expect(UnitType.kg.fromGrams(1250), 1250);
    expect(UnitType.lb.fromGrams(1134), 2500);
  });
}
