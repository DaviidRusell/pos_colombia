import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/issuer_profile.dart';
import '../domain/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._db);
  final AppDatabase _db;

  static const _keys = ['name', 'nit', 'address', 'phone', 'email'];
  static String _key(String field) => 'issuer.$field';

  @override
  Future<IssuerProfile> loadIssuer() async {
    final rows = await (_db.select(
      _db.appSettings,
    )..where((t) => t.settingKey.like('issuer.%'))).get();
    final map = {for (final r in rows) r.settingKey: r.settingValue};
    String read(String field) => map[_key(field)] ?? '';
    return IssuerProfile(
      name: read('name'),
      nit: read('nit'),
      address: read('address'),
      phone: read('phone'),
      email: read('email'),
    );
  }

  @override
  Future<void> saveIssuer(IssuerProfile p) async {
    final values = p.toJson();
    await _db.batch((batch) {
      batch.insertAllOnConflictUpdate(_db.appSettings, [
        for (final field in _keys)
          AppSettingsCompanion.insert(
            settingKey: _key(field),
            settingValue: ((values[field] as String?) ?? '').trim(),
          ),
      ]);
    });
  }
}
