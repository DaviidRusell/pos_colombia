import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/database/app_database.dart';
import 'package:pos_colombia/features/dashboard/data/dashboard_repository_impl.dart';
import 'package:pos_colombia/features/dashboard/domain/dashboard_models.dart';
import 'package:pos_colombia/features/dashboard/domain/sales_buckets.dart';
import 'package:pos_colombia/features/products/data/product_repository_impl.dart';
import 'package:pos_colombia/features/products/domain/product.dart';

void main() {
  late AppDatabase db;
  late DashboardRepositoryImpl repo;
  late int arrozId;
  late int aceiteId;
  final now = DateTime(2026, 11, 27, 15);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = DashboardRepositoryImpl(db, clock: () => now);
    final products = ProductRepositoryImpl(db);
    arrozId = await products.save(
      const Product(barcode: '1', name: 'Arroz', price: 11900, stock: 100),
    );
    aceiteId = await products.save(
      const Product(barcode: '2', name: 'Aceite', price: 5000, stock: 100),
    );
  });
  tearDown(() => db.close());

  Future<void> addSale(
    DateTime at, {
    required int total,
    int tax = 0,
    int quantity = 1,
    int cost = 0,
    int? productId,
    String name = 'Arroz',
  }) async {
    final saleId = await db
        .into(db.sales)
        .insert(
          SalesCompanion.insert(
            paymentMethod: 'cash',
            subtotal: total - tax,
            taxTotal: tax,
            total: total,
            createdAt: Value(at),
          ),
        );
    await db
        .into(db.saleItems)
        .insert(
          SaleItemsCompanion.insert(
            saleId: saleId,
            productId: productId ?? arrozId,
            productName: name,
            barcode: '1',
            quantity: quantity,
            unitPrice: total ~/ quantity,
            taxPercent: 0,
            taxAmount: tax,
            lineTotal: total,
            unitCost: Value(cost),
          ),
        );
  }

  Future<void> seedPeriods() async {
    await addSale(
      DateTime(2026, 11, 27, 10),
      total: 11900,
      tax: 1900,
      cost: 6000,
    );
    await addSale(DateTime(2026, 11, 26, 18), total: 5000, cost: 2000);
    await addSale(DateTime(2026, 11, 1, 9), total: 3000, cost: 1000);
    await addSale(DateTime(2026, 10, 31, 20), total: 9999, cost: 1000);
  }

  test('hoy suma solo el día y calcula la ganancia sin IVA', () async {
    await seedPeriods();
    final data = await repo.watchSummary(DashboardPeriod.today).first;
    expect(data.salesCount, 1);
    expect(data.total, 11900);
    expect(data.taxTotal, 1900);
    expect(data.profit, 4000); // 11900 - 1900 - 6000
    expect(data.hasMissingCost, isFalse);
    expect(data.averageTicket, 11900);
  });

  test('la semana incluye los últimos 7 días', () async {
    await seedPeriods();
    final data = await repo.watchSummary(DashboardPeriod.week).first;
    expect(data.salesCount, 2);
    expect(data.total, 16900);
  });

  test('el mes excluye el mes anterior', () async {
    await seedPeriods();
    final data = await repo.watchSummary(DashboardPeriod.month).first;
    expect(data.salesCount, 3);
    expect(data.total, 19900);
  });

  test('los más vendidos se ordenan por cantidad', () async {
    await addSale(DateTime(2026, 11, 27, 9), total: 11900, cost: 6000);
    await addSale(
      DateTime(2026, 11, 27, 12),
      total: 25000,
      quantity: 5,
      cost: 2000,
      productId: aceiteId,
      name: 'Aceite',
    );
    final data = await repo.watchSummary(DashboardPeriod.today).first;
    expect(data.topProducts.first.name, 'Aceite');
    expect(data.topProducts.first.quantity, 5);
  });

  test('avisa cuando hay ventas sin costo registrado', () async {
    await addSale(DateTime(2026, 11, 27, 9), total: 5000, cost: 0);
    final data = await repo.watchSummary(DashboardPeriod.today).first;
    expect(data.hasMissingCost, isTrue);
  });

  test('cuenta las facturas pendientes', () async {
    await addSale(DateTime(2026, 11, 27, 9), total: 5000);
    expect(await repo.watchPendingInvoices().first, 1);
  });

  test('las barras de hoy agrupan por hora', () async {
    final range = DashboardPeriod.today.rangeFor(now);
    final buckets = bucketize(DashboardPeriod.today, range, [
      (at: DateTime(2026, 11, 27, 10, 5), total: 3000),
      (at: DateTime(2026, 11, 27, 10, 40), total: 2000),
    ]);
    expect(buckets, hasLength(24));
    expect(buckets[10].value, 5000);
    expect(buckets[11].value, 0);
  });
}
