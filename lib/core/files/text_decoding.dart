import 'dart:convert';

/// Decodifica un archivo de texto: UTF-8 y, si no es válido, ANSI (Latin-1),
/// que es lo que guarda Excel con "CSV (delimitado por comas)".
String decodeText(List<int> bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}
