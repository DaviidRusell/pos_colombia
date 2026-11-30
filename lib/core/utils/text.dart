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

const _pdfReplacements = {
  '\u2018': "'",
  '\u2019': "'",
  '\u201C': '"',
  '\u201D': '"',
  '\u2013': '-',
  '\u2014': '-',
  '\u2026': '...',
  '\u20AC': 'EUR',
  '\u2022': '-',
  '\u00A0': ' ',
};

/// Deja solo caracteres que las fuentes estándar de PDF (Latin-1) pintan bien.
/// Conserva tildes y ñ; cambia comillas curvas, guiones largos, etc.
String toPdfSafe(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final mapped =
        _pdfReplacements[String.fromCharCode(rune)] ??
        String.fromCharCode(rune);
    for (final unit in mapped.runes) {
      final ok =
          unit == 10 ||
          (unit >= 32 && unit < 127) ||
          (unit >= 160 && unit <= 255);
      buffer.write(ok ? String.fromCharCode(unit) : '?');
    }
  }
  return buffer.toString();
}
