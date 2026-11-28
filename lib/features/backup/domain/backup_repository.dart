import 'package:intl/intl.dart';

abstract interface class BackupRepository {
  /// Copia completa y consistente de la base de datos.
  Future<List<int>> createBackup();

  /// Valida la copia y la deja pendiente: se aplica al abrir la app de nuevo.
  Future<void> scheduleRestore(List<int> bytes);
}

String backupFileName(DateTime now) =>
    'pos_colombia_${DateFormat('yyyyMMdd_HHmm').format(now)}.sqlite';
