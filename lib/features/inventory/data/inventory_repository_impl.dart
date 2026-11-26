import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/inventory_repository.dart';
import '../domain/movement_type.dart';
import '../domain/stock_movement.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(this._db);
  final AppDatabase _db;

  @override
  Stream<List<StockMovement>> watchHistory({int limit = 200}) {
    final query =
        _db.select(_db.stockMovements).join([
            innerJoin(
              _db.products,
              _db.products.id.equalsExp(_db.stockMovements.productId),
            ),
            leftOuterJoin(
              _db.suppliers,
              _db.suppliers.id.equalsExp(_db.stockMovements.supplierId),
            ),
          ])
          ..orderBy([
            OrderingTerm.desc(_db.stockMovements.createdAt),
            OrderingTerm.desc(_db.stockMovements.id),
          ])
          ..limit(limit);

    return query.watch().map(
      (rows) => rows.map((r) {
        final m = r.readTable(_db.stockMovements);
        return StockMovement(
          id: m.id,
          productId: m.productId,
          type: MovementType.values.byName(m.type),
          quantity: m.quantity,
          unitCost: m.unitCost,
          supplierId: m.supplierId,
          reason: m.reason,
          createdAt: m.createdAt,
          productName: r.readTable(_db.products).name,
          supplierName: r.readTableOrNull(_db.suppliers)?.name,
        );
      }).toList(),
    );
  }

  @override
  Future<void> register(StockMovement m) {
    return _db.transaction(() async {
      final product = await (_db.select(
        _db.products,
      )..where((t) => t.id.equals(m.productId))).getSingleOrNull();
      if (product == null) {
        throw const ValidationException('Producto no encontrado');
      }

      final delta = m.type.increasesStock ? m.quantity : -m.quantity;
      final newStock = product.stock + delta;
      if (newStock < 0) throw InsufficientStockException(product.stock);

      await _db
          .into(_db.stockMovements)
          .insert(
            StockMovementsCompanion.insert(
              productId: m.productId,
              type: m.type.name,
              quantity: m.quantity,
              unitCost: Value(m.unitCost),
              supplierId: Value(m.supplierId),
              reason: Value(m.reason.trim()),
            ),
          );

      final updateCost = m.type == MovementType.entry && (m.unitCost ?? 0) > 0;
      await (_db.update(
        _db.products,
      )..where((t) => t.id.equals(m.productId))).write(
        ProductsCompanion(
          stock: Value(newStock),
          cost: updateCost ? Value(m.unitCost!) : const Value.absent(),
        ),
      );
    });
  }
}
