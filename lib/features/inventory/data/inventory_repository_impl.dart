import 'package:drift/drift.dart';

import 'stock_ledger.dart';

import '../../../core/database/app_database.dart';

import '../domain/inventory_repository.dart';
import '../domain/movement_type.dart';
import '../domain/stock_movement.dart';
import '../../../core/units/units.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(this._db) : _ledger = StockLedger(_db);
  final AppDatabase _db;
  final StockLedger _ledger;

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
          unit:
              UnitType.values.asNameMap()[r.readTable(_db.products).unitType] ??
              UnitType.unit,
          supplierName: r.readTableOrNull(_db.suppliers)?.name,
        );
      }).toList(),
    );
  }

  @override
  Future<void> register(StockMovement m) {
    return _db.transaction(
      () => _ledger.apply(
        productId: m.productId,
        type: m.type,
        quantity: m.quantity,
        unitCost: m.unitCost,
        supplierId: m.supplierId,
        reason: m.reason,
      ),
    );
  }
}
