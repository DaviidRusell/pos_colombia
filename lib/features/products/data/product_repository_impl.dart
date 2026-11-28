import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/product.dart';
import '../domain/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Product>> watchAll({String query = ''}) {
    final select = _db.select(_db.products)
      ..where((t) => t.isActive.equals(true))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    final text = query.trim();
    if (text.isNotEmpty) {
      select.where((t) => t.name.like('%$text%') | t.barcode.like('%$text%'));
    }
    return select.watch().map((rows) => rows.map(_toEntity).toList());
  }

  @override
  Future<Product?> findByBarcode(String barcode) async {
    final row =
        await (_db.select(_db.products)..where(
              (t) => t.barcode.equals(barcode) & t.isActive.equals(true),
            ))
            .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<int> save(Product p) async {
    final barcode = p.barcode.trim();
    final existing = await (_db.select(
      _db.products,
    )..where((t) => t.barcode.equals(barcode))).getSingleOrNull();
    final companion = ProductsCompanion(
      barcode: Value(barcode),
      name: Value(p.name.trim()),
      cost: Value(p.cost),
      price: Value(p.price),
      taxPercent: Value(p.taxPercent),
      stock: Value(p.stock),
      minStock: Value(p.minStock),
      isActive: const Value(true),
    );

    if (existing != null && existing.id != p.id) {
      // Un producto archivado con ese código se reactiva al crear uno nuevo.
      if (existing.isActive || p.id != null) {
        throw const DuplicateBarcodeException();
      }
      await (_db.update(
        _db.products,
      )..where((t) => t.id.equals(existing.id))).write(companion);
      return existing.id;
    }
    if (p.id == null) return _db.into(_db.products).insert(companion);
    await (_db.update(
      _db.products,
    )..where((t) => t.id.equals(p.id!))).write(companion);
    return p.id!;
  }

  @override
  Future<List<Product>> listAll() async {
    final rows =
        await (_db.select(_db.products)
              ..where((t) => t.isActive.equals(true))
              ..orderBy([(t) => OrderingTerm.asc(t.name)]))
            .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<void> archive(int id) =>
      (_db.update(_db.products)..where((t) => t.id.equals(id))).write(
        const ProductsCompanion(isActive: Value(false)),
      );

  Product _toEntity(ProductRow r) => Product(
    id: r.id,
    barcode: r.barcode,
    name: r.name,
    cost: r.cost,
    price: r.price,
    taxPercent: r.taxPercent,
    stock: r.stock,
    minStock: r.minStock,
  );
}
