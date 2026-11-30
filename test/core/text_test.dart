import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/utils/text.dart';

void main() {
  test('toPdfSafe conserva tildes y cambia símbolos que el PDF no pinta', () {
    expect(toPdfSafe('Café Ñandú N°1'), 'Café Ñandú N°1');
    expect(
      toPdfSafe('Don Juan’s “especial” – 5€'),
      'Don Juan\'s "especial" - 5EUR',
    );
    expect(toPdfSafe('Arroz 😀'), 'Arroz ?');
  });
  test('quita tildes y caracteres especiales', () {
    expect(toPrintable('Café Ñandú'), 'Cafe Nandu');
    expect(toPrintable('2 × \$ 11.900'), '2 x \$ 11.900');
  });

  test('reemplaza caracteres no soportados por ?', () {
    expect(toPrintable('Total €5'), 'Total ?5');
  });
}
