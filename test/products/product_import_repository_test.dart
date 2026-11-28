import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/database/app_database.dart';
import 'package:pos_colombia/features/inventory/data/inventory_repository_impl.dart';
import 'package:pos_colombia/features/inventory/domain/movement_type.dart';
import 'package:pos_colombia/features/products/data/product_import_repository_impl.dart';
import 'package:pos_colombia/features/products/data/product_repository_impl.dart';
import 'package:pos_colombia/features/products/domain/product.dart';
import 'package:pos_colombia/features/products/domain/product_import.dart';

void main() {
  late AppDatabase db;
  late ProductRepositoryImpl products;
  late ProductImportRepositoryImpl importer;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    products = ProductRepositoryImpl(db);
    importer = ProductImportRepositoryImpl(db);
  });
  tearDown(() => db.close());

  ImportPlan plan({
    List<Product> create = const [],
    List<Product> update = const [],
  }) => ImportPlan(
    toCreate: create,
    toUpdate: update,
    unchanged: 0,
    skipped: 0,
    issues: const [],
  );

  test('el stock inicial de un producto nuevo queda como entrada', () async {
    await importer.apply(
      plan(
        create: const [
          Product(
            barcode: '1',
            name: 'Arroz',
            price: 3200,
            cost: 2500,
            stock: 20,
          ),
        ],
      ),
    );

    expect((await products.findByBarcode('1'))!.stock, 20);
    final history = await InventoryRepositoryImpl(db).watchHistory().first;
    expect(history.single.type, MovementType.entry);
    expect(history.single.reason, 'Importación inicial');
  });

  test('actualizar no cambia el stock', () async {
    final id = await products.save(
      const Product(barcode: '1', name: 'Arroz', price: 3000, stock: 8),
    );
    await importer.apply(
      plan(
        update: [
          Product(
            id: id,
            barcode: '1',
            name: 'Arroz Premium',
            price: 3500,
            stock: 8,
          ),
        ],
      ),
    );
    final p = (await products.findByBarcode('1'))!;
    expect(p.name, 'Arroz Premium');
    expect(p.stock, 8);
  });

  test('un código archivado se reactiva en lugar de fallar', () async {
    final id = await products.save(
      const Product(barcode: '1', name: 'Viejo', price: 1000),
    );
    await products.archive(id);

    await importer.apply(
      plan(
        create: const [Product(barcode: '1', name: 'Nuevo', price: 2000)],
      ),
    );

    expect((await products.findByBarcode('1'))!.name, 'Nuevo');
  });
}
