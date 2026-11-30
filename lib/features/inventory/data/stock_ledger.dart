import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/movement_type.dart';
import '../../../core/units/units.dart';

/// Aplica un movimiento: valida stock, guarda el historial y actualiza el
/// producto. Debe llamarse dentro de una transacción de la base de datos.
class StockLedger {
  StockLedger(this._db);
  final AppDatabase _db;

  Future<void> apply({
    required int productId,
    required MovementType type,
    required int quantity,
    int? unitCost,
    int? supplierId,
    String reason = '',
  }) async {
    final product = await (_db.select(
      _db.products,
    )..where((t) => t.id.equals(productId))).getSingleOrNull();
    if (product == null) {
      throw const ValidationException('Producto no encontrado');
    }

    final delta = type.increasesStock ? quantity : -quantity;
    final newStock = product.stock + delta;
    if (newStock < 0) {
      final unit =
          UnitType.values.asNameMap()[product.unitType] ?? UnitType.unit;
      throw InsufficientStockException(
        product.stock,
        productName: product.name,
        availableText: formatQuantityWithUnit(product.stock, unit),
      );
    }

    await _db
        .into(_db.stockMovements)
        .insert(
          StockMovementsCompanion.insert(
            productId: productId,
            type: type.name,
            quantity: quantity,
            unitCost: Value(unitCost),
            supplierId: Value(supplierId),
            reason: Value(reason.trim()),
          ),
        );

    final updateCost = type == MovementType.entry && (unitCost ?? 0) > 0;
    await (_db.update(
      _db.products,
    )..where((t) => t.id.equals(productId))).write(
      ProductsCompanion(
        stock: Value(newStock),
        cost: updateCost ? Value(unitCost!) : const Value.absent(),
      ),
    );
  }
}
