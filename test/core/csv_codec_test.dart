import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/csv/csv_codec.dart';

void main() {
  test('ignora el BOM mal leído como ANSI', () {
    expect(CsvCodec.decode('\u00EF\u00BB\u00BFa;b\n1;2').first, ['a', 'b']);
  });

  test('puede exportar sin BOM', () {
    expect(
      CsvCodec.encode([
        ['a'],
      ], bom: false).startsWith('a'),
      isTrue,
    );
    expect(
      CsvCodec.encode([
        ['a'],
      ]).startsWith('\uFEFF'),
      isTrue,
    );
  });
  test('ida y vuelta con comillas, delimitadores y saltos de línea', () {
    final rows = [
      ['a', 'b;c', 'd"e'],
      ['línea 1\nlínea 2', '', 'x'],
    ];
    expect(CsvCodec.decode(CsvCodec.encode(rows)), rows);
  });

  test('detecta coma y punto y coma', () {
    expect(CsvCodec.decode('a,b\n1,2'), [
      ['a', 'b'],
      ['1', '2'],
    ]);
    expect(CsvCodec.decode('a;b\r\n1;2'), [
      ['a', 'b'],
      ['1', '2'],
    ]);
  });

  test('ignora el BOM', () {
    expect(CsvCodec.decode('\uFEFFa;b\n1;2').first, ['a', 'b']);
  });
}
