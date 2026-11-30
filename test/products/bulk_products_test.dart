import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/database/app_database.dart';
import 'package:pos_colombia/core/errors/app_exception.dart';
import 'package:pos_colombia/core/units/units.dart';
import 'package:pos_colombia/features/dashboard/data/dashboard_repository_impl.dart';
import 'package:pos_colombia/features/dashboard/domain/dashboard_models.dart';
import 'package:pos_colombia/features/products/data/product_repository_impl.dart';
import 'package:pos_colombia/features/products/domain/product.dart';
import 'package:pos_colombia/features/sales/data/sale_repository_impl.dart';
import 'package:pos_colombia/features/sales/domain/cart.dart';

void main() {
  late AppDatabase db;
  late ProductRepositoryImpl products;
  late SaleRepositoryImpl sales;

  const bulk = Product(
    barcode: '9',
    name: 'Arroz a granel',
    price: 3200,
    cost: 2000,
    unit: UnitType.kg,
    stock: 50000,
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    products = ProductRepositoryImpl(db);
    sales = SaleRepositoryImpl(db);
  });
  tearDown(() => db.close());

  Future<Product> saved() async {
    await products.save(bulk);
    return (await products.findByBarcode('9'))!;
  }

  test('una venta a granel descuenta el peso y calcula el total', () async {
    final arroz = await saved();
    final cart = Cart(lines: [CartLine(product: arroz, quantity: 1250)]);
    expect(cart.total, 4000); // 1,25 kg × $3.200

    await sales.create(cart);

    expect((await products.findByBarcode('9'))!.stock, 48750);
  });

  test('vender más del stock a granel informa el disponible en kg', () async {
    final arroz = await saved();
    final cart = Cart(lines: [CartLine(product: arroz, quantity: 60000)]);

    await expectLater(
      sales.create(cart),
      throwsA(
        isA<InsufficientStockException>().having(
          (e) => e.message,
          'message',
          contains('50 kg'),
        ),
      ),
    );
    expect((await products.findByBarcode('9'))!.stock, 50000);
  });

  test('la ganancia a granel usa el costo por kilo', () async {
    final arroz = await saved();
    await sales.create(Cart(lines: [CartLine(product: arroz, quantity: 1250)]));

    final data = await DashboardRepositoryImpl(db)
        .watchSummary(DashboardPeriod.today)
        .first;

    expect(data.total, 4000);
    expect(data.profit, 1500); // 4000 - (1,25 kg × $2.000)
    expect(data.topProducts.single.unit, UnitType.kg);
  });

  test('la unidad no cambia si el producto ya tiene ventas', () async {
    final arroz = await saved();
    await sales.create(Cart(lines: [CartLine(product: arroz, quantity: 1000)]));

    await expectLater(
      products.save(
        Product(
          id: arroz.id,
          barcode: '9',
          name: 'Arroz a granel',
          price: 3200,
          unit: UnitType.unit,
        ),
      ),
      throwsA(isA<ValidationException>()),
    );
  });

  test('la unidad sí cambia si el producto no tiene historial', () async {
    final arroz = await saved();
    await products.save(
      Product(
        id: arroz.id,
        barcode: '9',
        name: 'Arroz a granel',
        price: 3200,
        unit: UnitType.lb,
      ),
    );
    expect((await products.findByBarcode('9'))!.unit, UnitType.lb);
  });
}
