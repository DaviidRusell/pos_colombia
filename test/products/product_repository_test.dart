import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/database/app_database.dart';
import 'package:pos_colombia/core/errors/app_exception.dart';
import 'package:pos_colombia/features/products/data/product_repository_impl.dart';
import 'package:pos_colombia/features/products/domain/product.dart';

void main() {
  late AppDatabase db;
  late ProductRepositoryImpl repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ProductRepositoryImpl(db);
  });
  tearDown(() => db.close());

  const base = Product(barcode: '7701', name: 'Arroz', price: 4500);

  test('guarda y encuentra por código', () async {
    await repo.save(base);
    expect((await repo.findByBarcode('7701'))?.name, 'Arroz');
  });

  test('rechaza código duplicado', () async {
    await repo.save(base);
    expect(() => repo.save(base), throwsA(isA<DuplicateBarcodeException>()));
  });

  test('archivar lo oculta de la lista', () async {
    final id = await repo.save(base);
    await repo.archive(id);
    expect(await repo.watchAll().first, isEmpty);
  });
}
