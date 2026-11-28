import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/database_location.dart';
import '../../../core/database/database_provider.dart';
import '../data/backup_repository_impl.dart';
import '../domain/backup_repository.dart';

final backupRepositoryProvider = Provider<BackupRepository>(
  (ref) => BackupRepositoryImpl(
    ref.watch(databaseProvider),
    tempDirectory: getTemporaryDirectory,
    databaseFile: databaseFile,
  ),
);
