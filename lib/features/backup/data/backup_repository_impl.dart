import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/database/app_database.dart';
import '../domain/backup_repository.dart';
import '../domain/backup_validator.dart';

class BackupRepositoryImpl implements BackupRepository {
  BackupRepositoryImpl(
    this._db, {
    required this._tempDirectory,
    required this._databaseFile,
  });

  final AppDatabase _db;
  final Future<Directory> Function() _tempDirectory;
  final Future<File> Function() _databaseFile;

  @override
  Future<List<int>> createBackup() async {
    final dir = await _tempDirectory();
    final target = File(p.join(dir.path, 'backup_tmp.sqlite'));
    if (await target.exists()) await target.delete();
    try {
      // VACUUM INTO genera una copia consistente sin cerrar la base.
      await _db.customStatement('VACUUM INTO ?', [target.path]);
      return await target.readAsBytes();
    } finally {
      if (await target.exists()) await target.delete();
    }
  }

  @override
  Future<void> scheduleRestore(List<int> bytes) async {
    BackupValidator.validate(bytes, currentSchemaVersion: kSchemaVersion);
    final dbFile = await _databaseFile();
    await File('${dbFile.path}.restore').writeAsBytes(bytes, flush: true);
  }
}
