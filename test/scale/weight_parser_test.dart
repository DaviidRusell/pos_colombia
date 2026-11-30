import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/features/scale/domain/weight_parser.dart';

void main() {
  test('lee formatos comunes de básculas', () {
    expect(WeightParser.parse('ST,GS,  1.250kg')!.grams, 1250);
    expect(WeightParser.parse('+001.250 kg')!.grams, 1250);
    expect(WeightParser.parse('W: 1250 g')!.grams, 1250);
    expect(WeightParser.parse('ST,GS,+001.250,kg\r\n')!.grams, 1250);
    expect(WeightParser.parse('2.500 lb')!.grams, 1134);
  });

  test('detecta peso inestable', () {
    expect(WeightParser.parse('US,GS,  0.830kg')!.stable, isFalse);
    expect(WeightParser.parse('ST,GS,  0.830kg')!.stable, isTrue);
  });

  test('usa la unidad por defecto cuando la línea no la trae', () {
    expect(WeightParser.parse('1.250')!.grams, 1250);
    expect(WeightParser.parse('1250', defaultUnit: ScaleUnit.g)!.grams, 1250);
  });

  test('ignora líneas sin peso o negativas', () {
    expect(WeightParser.parse(''), isNull);
    expect(WeightParser.parse('OVERLOAD'), isNull);
    expect(WeightParser.parse('-0.500kg'), isNull);
  });
}
  