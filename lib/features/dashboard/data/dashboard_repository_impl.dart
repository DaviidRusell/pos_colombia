import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/dashboard_models.dart';
import '../domain/dashboard_repository.dart';
import '../domain/sales_buckets.dart';
import '../../../core/units/units.dart';

class _ProductTotals {
  _ProductTotals(this.name, this.unit);
  final String name;
  final UnitType unit;
  int quantity = 0;
  int revenue = 0;
}

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Stream<DashboardData> watchSummary(DashboardPeriod period) {
    // Emite cada vez que cambian las ventas; el cálculo se rehace con la hora actual.
    final trigger = _db
        .customSelect('SELECT 1', readsFrom: {_db.sales, _db.saleItems})
        .watch();
    return trigger.asyncMap((_) => _load(period));
  }

  Future<DashboardData> _load(DashboardPeriod period) async {
    final range = period.rangeFor(_clock());

    final sales =
        await (_db.select(_db.sales)..where(
              (t) =>
                  t.createdAt.isBiggerOrEqualValue(range.start) &
                  t.createdAt.isSmallerThanValue(range.end),
            ))
            .get();

    final itemRows =
        await (_db.select(_db.saleItems).join([
              innerJoin(
                _db.sales,
                _db.sales.id.equalsExp(_db.saleItems.saleId),
              ),
            ])..where(
              _db.sales.createdAt.isBiggerOrEqualValue(range.start) &
                  _db.sales.createdAt.isSmallerThanValue(range.end),
            ))
            .get();

    var profit = 0;
    var hasMissingCost = false;
    final byProduct = <int, _ProductTotals>{};
    for (final row in itemRows) {
      final item = row.readTable(_db.saleItems);
      final unit = UnitType.values.asNameMap()[item.unitType] ?? UnitType.unit;
      profit +=
          (item.lineTotal - item.taxAmount) -
          unit.amountFor(item.unitCost, item.quantity);
      if (item.unitCost == 0) hasMissingCost = true;
      final totals = byProduct.putIfAbsent(
        item.productId,
        () => _ProductTotals(item.productName, unit),
      );
      totals.quantity += item.quantity;
      totals.revenue += item.lineTotal;
    }

    // Por ingresos: no se pueden sumar unidades con kilos.
    final ranking = byProduct.values.toList()
      ..sort((a, b) => b.revenue.compareTo(a.revenue));

    return DashboardData(
      period: period,
      salesCount: sales.length,
      total: sales.fold(0, (sum, s) => sum + s.total),
      taxTotal: sales.fold(0, (sum, s) => sum + s.taxTotal),
      profit: profit,
      hasMissingCost: hasMissingCost,
      topProducts: [
        for (final t in ranking.take(5))
          TopProduct(name: t.name, quantity: t.quantity, revenue: t.revenue,unit: t.unit,),
      ],
      buckets: bucketize(
        period,
        range,
        sales.map((s) => (at: s.createdAt, total: s.total)),
      ),
    );
  }

  @override
  Stream<int> watchPendingInvoices() {
    final count = _db.sales.id.count();
    final query = _db.selectOnly(_db.sales)
      ..addColumns([count])
      ..where(_db.sales.invoiceStatus.equals('issued').not());
    return query.watch().map((rows) => rows.single.read(count) ?? 0);
  }
}
