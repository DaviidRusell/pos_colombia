import '../../../core/database/app_database.dart';
import '../../../core/database/database_location.dart';
import 'pending_restore.dart';

/// Se llama desde main() antes de runApp. Nunca lanza.
Future<String?> applyPendingRestore() async {
  try {
    return await PendingRestore(
      await databaseFile(),
      schemaVersion: kSchemaVersion,
      verify: () async {
        final db = AppDatabase();
        try {
          await db.select(db.products).get();
          await db.select(db.sales).get();
        } finally {
          await db.close();
        }
      },
    ).run();
  } catch (_) {
    return null;
  }
}
