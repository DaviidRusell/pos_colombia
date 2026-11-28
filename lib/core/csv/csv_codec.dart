/// Lector y escritor CSV (RFC 4180) con detección de delimitador.
abstract final class CsvCodec {
  static const _bom = '\uFEFF';

  static String encode(List<List<String>> rows, {String delimiter = ';'}) {
    String escape(String value) {
      final needsQuotes =
          value.contains(delimiter) ||
          value.contains('"') ||
          value.contains('\n') ||
          value.contains('\r');
      return needsQuotes ? '"${value.replaceAll('"', '""')}"' : value;
    }

    final body = rows.map((r) => r.map(escape).join(delimiter)).join('\r\n');
    return '$_bom$body\r\n';
  }

  static List<List<String>> decode(String input) {
    final text = input.startsWith(_bom) ? input.substring(1) : input;
    final delimiter = _detectDelimiter(text);
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      if (inQuotes) {
        if (c == '"') {
          if (i + 1 < text.length && text[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          field.write(c);
        }
      } else if (c == '"') {
        inQuotes = true;
      } else if (c == delimiter) {
        row.add(field.toString());
        field.clear();
      } else if (c == '\n' || c == '\r') {
        if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
        row.add(field.toString());
        field.clear();
        rows.add(row);
        row = <String>[];
      } else {
        field.write(c);
      }
    }
    if (field.isNotEmpty || row.isNotEmpty) {
      row.add(field.toString());
      rows.add(row);
    }
    return rows;
  }

  static String _detectDelimiter(String text) {
    final end = text.indexOf('\n');
    final firstLine = end == -1 ? text : text.substring(0, end);
    var best = ';';
    var bestCount = 0;
    for (final d in [';', ',', '\t']) {
      final count = d.allMatches(firstLine).length;
      if (count > bestCount) {
        best = d;
        bestCount = count;
      }
    }
    return best;
  }
}
