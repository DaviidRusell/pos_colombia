import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/supplier.dart';
import '../domain/supplier_repository.dart';

class SupplierRepositoryImpl implements SupplierRepository {
  SupplierRepositoryImpl(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Supplier>> watchAll() {
    final select = _db.select(_db.suppliers)
      ..where((t) => t.isActive.equals(true))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return select.watch().map((rows) => rows.map(_toEntity).toList());
  }

  @override
  Future<int> save(Supplier s) async {
    final document = s.document.trim();
    if (document.isNotEmpty) {
      final same =
          await (_db.select(_db.suppliers)..where(
                (t) => t.document.equals(document) & t.isActive.equals(true),
              ))
              .get();
      if (same.any((r) => r.id != s.id)) {
        throw const AppException('Ya existe un proveedor con ese documento');
      }
    }
    final companion = SuppliersCompanion(
      name: Value(s.name.trim()),
      document: Value(document),
      phone: Value(s.phone.trim()),
      email: Value(s.email.trim()),
      isActive: const Value(true),
    );
    if (s.id == null) return _db.into(_db.suppliers).insert(companion);
    await (_db.update(
      _db.suppliers,
    )..where((t) => t.id.equals(s.id!))).write(companion);
    return s.id!;
  }

  @override
  Future<void> archive(int id) =>
      (_db.update(_db.suppliers)..where((t) => t.id.equals(id))).write(
        const SuppliersCompanion(isActive: Value(false)),
      );

  Supplier _toEntity(SupplierRow r) => Supplier(
    id: r.id,
    name: r.name,
    document: r.document,
    phone: r.phone,
    email: r.email,
  );
}
