import 'dart:convert';
import 'dart:typed_data';

import '../../../core/errors/app_exception.dart';

/// Comprueba que un archivo sea una copia SQLite de esta app y que no sea
/// de una versión más nueva. La prueba definitiva ocurre al abrirla.
abstract final class BackupValidator {
  static const _magic = 'SQLite format 3\u0000';

  /// Devuelve la versión del esquema de la copia.
  static int validate(List<int> bytes, {required int currentSchemaVersion}) {
    if (bytes.length < 100 || latin1.decode(bytes.sublist(0, 16)) != _magic) {
      throw const ValidationException(
        'El archivo no es una copia de seguridad válida',
      );
    }
    final header = Uint8List.fromList(bytes.sublist(0, 100));
    final version = ByteData.sublistView(header).getUint32(60);

    if (version < 1 ||
        !latin1.decode(bytes, allowInvalid: true).contains('products')) {
      throw const ValidationException('El archivo no es una copia de esta app');
    }
    if (version > currentSchemaVersion) {
      throw ValidationException(
        'La copia es de una versión más nueva de la app (v$version). '
        'Actualiza la app e intenta de nuevo.',
      );
    }
    return version;
  }
}
