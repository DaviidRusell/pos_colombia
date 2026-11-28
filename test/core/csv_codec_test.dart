import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/csv/csv_codec.dart';

void main() {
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
