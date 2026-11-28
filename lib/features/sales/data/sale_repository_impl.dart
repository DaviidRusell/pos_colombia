import 'package:drift/drift.dart';

import '../../invoicing/domain/invoice_status.dart';
import '../../../core/database/app_database.dart';
import '../../inventory/data/stock_ledger.dart';
import '../../inventory/domain/movement_type.dart';
import '../domain/cart.dart';
import '../domain/payment_method.dart';
import '../domain/sale_repository.dart';
import '../domain/sale_summary.dart';

class SaleRepositoryImpl implements SaleRepository {
  SaleRepositoryImpl(this._db) : _ledger = StockLedger(_db);
  final AppDatabase _db;
  final StockLedger _ledger;

  @override
  Future<int> create(Cart cart) {
    return _db.transaction(() async {
      final saleId = await _db
          .into(_db.sales)
          .insert(
            SalesCompanion.insert(
              customerId: Value(cart.customer.id),
              paymentMethod: cart.paymentMethod.name,
              subtotal: cart.subtotal,
              taxTotal: cart.taxTotal,
              total: cart.total,
            ),
          );

      for (final line in cart.lines) {
        final product = line.product;
        await _db
            .into(_db.saleItems)
            .insert(
              SaleItemsCompanion.insert(
                saleId: saleId,
                productId: product.id!,
                productName: product.name,
                barcode: product.barcode,
                quantity: line.quantity,
                unitPrice: product.price,
                taxPercent: product.taxPercent,
                taxAmount: line.tax,
                lineTotal: line.total,
                unitCost: Value(product.cost),
              ),
            );
        await _ledger.apply(
          productId: product.id!,
          type: MovementType.sale,
          quantity: line.quantity,
          reason: 'Venta #$saleId',
        );
      }
      return saleId;
    });
  }

  @override
  Stream<List<SaleSummary>> watchRecent({int limit = 100}) {
    final query =
        _db.select(_db.sales).join([
            leftOuterJoin(
              _db.customers,
              _db.customers.id.equalsExp(_db.sales.customerId),
            ),
          ])
          ..orderBy([
            OrderingTerm.desc(_db.sales.createdAt),
            OrderingTerm.desc(_db.sales.id),
          ])
          ..limit(limit);

    return query.watch().map(
      (rows) => rows.map((r) {
        final s = r.readTable(_db.sales);
        return SaleSummary(
          id: s.id,
          createdAt: s.createdAt,
          customerName:
              r.readTableOrNull(_db.customers)?.name ?? 'Consumidor final',
          total: s.total,
          paymentMethod: PaymentMethod.values.byName(s.paymentMethod),
          invoiceStatus: InvoiceStatus.values.byName(s.invoiceStatus),
          invoiceError: s.invoiceError,
        );
      }).toList(),
    );
  }
}
