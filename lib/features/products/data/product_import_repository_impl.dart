import '../../../core/database/app_database.dart';
import '../../inventory/data/stock_ledger.dart';
import '../../inventory/domain/movement_type.dart';
import '../domain/product.dart';
import '../domain/product_import.dart';
import '../domain/product_import_repository.dart';
import 'product_repository_impl.dart';

class ProductImportRepositoryImpl implements ProductImportRepository {
  ProductImportRepositoryImpl(this._db)
    : _products = ProductRepositoryImpl(_db),
      _ledger = StockLedger(_db);

  final AppDatabase _db;
  final ProductRepositoryImpl _products;
  final StockLedger _ledger;

  @override
  Future<void> apply(ImportPlan plan) {
    return _db.transaction(() async {
      for (final product in plan.toUpdate) {
        await _products.save(product);
      }
      for (final product in plan.toCreate) {
        final id = await _products.save(
          Product(
            barcode: product.barcode,
            name: product.name,
            price: product.price,
            cost: product.cost,
            taxPercent: product.taxPercent,
            minStock: product.minStock,
          ),
        );
        if (product.stock > 0) {
          await _ledger.apply(
            productId: id,
            type: MovementType.entry,
            quantity: product.stock,
            unitCost: product.cost > 0 ? product.cost : null,
            reason: 'Importación inicial',
          );
        }
      }
    });
  }
}
