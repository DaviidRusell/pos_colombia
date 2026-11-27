import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/database/app_database.dart';
import 'package:pos_colombia/core/errors/app_exception.dart';
import 'package:pos_colombia/features/products/data/product_repository_impl.dart';
import 'package:pos_colombia/features/products/domain/product.dart';
import 'package:pos_colombia/features/sales/data/sale_repository_impl.dart';
import 'package:pos_colombia/features/sales/domain/cart.dart';

void main() {
  late AppDatabase db;
  late ProductRepositoryImpl products;
  late SaleRepositoryImpl sales;
  late Product arroz;
  late Product aceite;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    products = ProductRepositoryImpl(db);
    sales = SaleRepositoryImpl(db);
    await products.save(
      const Product(
        barcode: '1',
        name: 'Arroz',
        price: 11900,
        taxPercent: 19,
        stock: 10,
      ),
    );
    await products.save(
      const Product(barcode: '2', name: 'Aceite', price: 5000, stock: 3),
    );
    arroz = (await products.findByBarcode('1'))!;
    aceite = (await products.findByBarcode('2'))!;
  });
  tearDown(() => db.close());

  test('una venta descuenta stock y calcula totales', () async {
    final cart = Cart(lines: [CartLine(product: arroz, quantity: 3)]);
    expect(cart.total, 35700);
    expect(cart.taxTotal, 5700);
    expect(cart.subtotal, 30000);

    await sales.create(cart);

    expect((await products.findByBarcode('1'))!.stock, 7);
    final history = await sales.watchRecent().first;
    expect(history.single.total, 35700);
    expect(history.single.customerName, 'Consumidor final');
  });

  test('si un ítem no tiene stock no se guarda nada', () async {
    final cart = Cart(
      lines: [
        CartLine(product: arroz, quantity: 2),
        CartLine(product: aceite, quantity: 99),
      ],
    );

    await expectLater(
      sales.create(cart),
      throwsA(isA<InsufficientStockException>()),
    );

    expect((await products.findByBarcode('1'))!.stock, 10);
    expect((await products.findByBarcode('2'))!.stock, 3);
    expect(await sales.watchRecent().first, isEmpty);
  });
}
