import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/customer.dart';
import '../domain/customer_repository.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  CustomerRepositoryImpl(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Customer>> watchAll({String query = ''}) {
    final select = _db.select(_db.customers)
      ..where((t) => t.isActive.equals(true))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    final text = query.trim();
    if (text.isNotEmpty) {
      select.where((t) => t.name.like('%$text%') | t.document.like('%$text%'));
    }
    return select.watch().map((rows) => rows.map(_toEntity).toList());
  }

  @override
  Future<int> save(Customer c) async {
    final document = c.document.trim();
    final same = await (_db.select(_db.customers)
          ..where((t) => t.document.equals(document) & t.isActive.equals(true)))
        .get();
    if (same.any((r) => r.id != c.id)) {
      throw const AppException('Ya existe un cliente con ese documento');
    }
    final companion = CustomersCompanion(
      name: Value(c.name.trim()),
      documentType: Value(c.documentType.name),
      document: Value(document),
      email: Value(c.email.trim()),
      phone: Value(c.phone.trim()),
      address: Value(c.address.trim()),
      isActive: const Value(true),
    );
    if (c.id == null) return _db.into(_db.customers).insert(companion);
    await (_db.update(_db.customers)..where((t) => t.id.equals(c.id!)))
        .write(companion);
    return c.id!;
  }

  @override
  Future<void> archive(int id) =>
      (_db.update(_db.customers)..where((t) => t.id.equals(id)))
          .write(const CustomersCompanion(isActive: Value(false)));

  Customer _toEntity(CustomerRow r) => Customer(
        id: r.id,
        name: r.name,
        document: r.document,
        documentType: DocumentType.values.byName(r.documentType),
        email: r.email,
        phone: r.phone,
        address: r.address,
      );
}