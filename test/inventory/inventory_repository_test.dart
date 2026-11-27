import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/database/app_database.dart';
import 'package:pos_colombia/core/errors/app_exception.dart';
import 'package:pos_colombia/features/inventory/data/inventory_repository_impl.dart';
import 'package:pos_colombia/features/inventory/domain/movement_type.dart';
import 'package:pos_colombia/features/inventory/domain/stock_movement.dart';
import 'package:pos_colombia/features/products/data/product_repository_impl.dart';
import 'package:pos_colombia/features/products/domain/product.dart';

void main() {
  late AppDatabase db;
  late ProductRepositoryImpl products;
  late InventoryRepositoryImpl inventory;
  late int productId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    products = ProductRepositoryImpl(db);
    inventory = InventoryRepositoryImpl(db);
    productId = await products.save(
      const Product(barcode: '7701', name: 'Arroz', price: 4500, stock: 10),
    );
  });
  tearDown(() => db.close());

  Future<Product> current() async => (await products.findByBarcode('7701'))!;

  test('una entrada suma stock y actualiza el costo', () async {
    await inventory.register(
      StockMovement(
        productId: productId,
        type: MovementType.entry,
        quantity: 5,
        unitCost: 3000,
      ),
    );
    final p = await current();
    expect(p.stock, 15);
    expect(p.cost, 3000);
  });

  test('una baja resta stock', () async {
    await inventory.register(
      StockMovement(
        productId: productId,
        type: MovementType.writeOff,
        quantity: 4,
        reason: 'Vencido',
      ),
    );
    expect((await current()).stock, 6);
  });

  test('una devolución de cliente suma stock', () async {
    await inventory.register(
      StockMovement(
        productId: productId,
        type: MovementType.customerReturn,
        quantity: 2,
        reason: 'Empaque dañado',
      ),
    );
    expect((await current()).stock, 12);
  });

  test('un conteo suma al stock existente', () async {
    await inventory.register(
      StockMovement(
        productId: productId,
        type: MovementType.count,
        quantity: 7,
      ),
    );
    expect((await current()).stock, 17);
  });

  test('stock insuficiente falla y no deja rastro', () async {
    await expectLater(
      inventory.register(
        StockMovement(
          productId: productId,
          type: MovementType.writeOff,
          quantity: 99,
          reason: 'Pérdida',
        ),
      ),
      throwsA(isA<InsufficientStockException>()),
    );
    expect((await current()).stock, 10);
    expect(await inventory.watchHistory().first, isEmpty);
  });
}
