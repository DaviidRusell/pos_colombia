const _replacements = {
  'á': 'a',
  'é': 'e',
  'í': 'i',
  'ó': 'o',
  'ú': 'u',
  'ü': 'u',
  'ñ': 'n',
  'Á': 'A',
  'É': 'E',
  'Í': 'I',
  'Ó': 'O',
  'Ú': 'U',
  'Ü': 'U',
  'Ñ': 'N',
  '¿': '?',
  '¡': '!',
  '×': 'x',
  '·': '-',
  '\u00A0': ' ',
};

/// Convierte a ASCII imprimible para impresoras térmicas.
String toPrintable(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    final mapped = _replacements[char] ?? char;
    buffer.write(mapped.codeUnitAt(0) > 126 ? '?' : mapped);
  }
  return buffer.toString();
}
