import 'dart:io';

import '../domain/backup_validator.dart';

/// Aplica una restauración pendiente. Debe ejecutarse al iniciar la app,
/// ANTES de abrir la base de datos. Si algo falla, vuelve a los datos previos.
class PendingRestore {
  PendingRestore(
    this.dbFile, {
    required this.schemaVersion,
    required this.verify,
  });

  final File dbFile;
  final int schemaVersion;

  /// Abre la base ya restaurada y lee datos; lanza si no sirve.
  final Future<void> Function() verify;

  File get _pending => File('${dbFile.path}.restore');
  File get _safety => File('${dbFile.path}.before_restore');

  /// Devuelve un mensaje para el usuario, o null si no había nada pendiente.
  Future<String?> run() async {
    if (!await _pending.exists()) return null;
    final hadDatabase = await dbFile.exists();
    try {
      final bytes = await _pending.readAsBytes();
      BackupValidator.validate(bytes, currentSchemaVersion: schemaVersion);
      if (await _safety.exists()) await _safety.delete();
      if (hadDatabase) await dbFile.copy(_safety.path);
      await _deleteSidecars();
      await dbFile.writeAsBytes(bytes, flush: true);
      await verify();
      await _pending.delete();
      return 'Copia de seguridad restaurada correctamente';
    } catch (_) {
      await _rollback(hadDatabase);
      return 'No se pudo restaurar la copia. Se conservaron tus datos actuales.';
    }
  }

  Future<void> _rollback(bool hadDatabase) async {
    try {
      await _deleteSidecars();
      if (hadDatabase && await _safety.exists()) {
        await _safety.copy(dbFile.path);
      } else if (!hadDatabase && await dbFile.exists()) {
        await dbFile.delete();
      }
      if (await _pending.exists()) await _pending.delete();
    } catch (_) {
      // Último recurso: no interrumpir el arranque de la app.
    }
  }

  Future<void> _deleteSidecars() async {
    for (final suffix in ['-wal', '-shm', '-journal']) {
      final file = File('${dbFile.path}$suffix');
      if (await file.exists()) await file.delete();
    }
  }
}
