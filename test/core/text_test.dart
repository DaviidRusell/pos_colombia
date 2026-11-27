import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/utils/text.dart';

void main() {
  test('quita tildes y caracteres especiales', () {
    expect(toPrintable('Café Ñandú'), 'Cafe Nandu');
    expect(toPrintable('2 × \$ 11.900'), '2 x \$ 11.900');
  });

  test('reemplaza caracteres no soportados por ?', () {
    expect(toPrintable('Total €5'), 'Total ?5');
  });
}
