import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../../customers/data/customer_mapper.dart';
import '../../customers/domain/customer.dart';
import '../../sales/domain/payment_method.dart';
import '../../settings/domain/issuer_profile.dart';
import '../domain/invoice_models.dart';
import '../domain/invoice_repository.dart';

class InvoiceRepositoryImpl implements InvoiceRepository {
  InvoiceRepositoryImpl(this._db);
  final AppDatabase _db;

  @override
  Future<InvoiceRequest> buildRequest(int saleId, IssuerProfile issuer) async {
    final sale = await (_db.select(
      _db.sales,
    )..where((t) => t.id.equals(saleId))).getSingleOrNull();
    if (sale == null) throw const InvoiceException('Venta no encontrada');

    final items =
        await (_db.select(_db.saleItems)
              ..where((t) => t.saleId.equals(saleId))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();

    var customer = Customer.finalConsumer;
    final customerId = sale.customerId;
    if (customerId != null) {
      final row = await (_db.select(
        _db.customers,
      )..where((t) => t.id.equals(customerId))).getSingleOrNull();
      if (row != null) customer = row.toEntity();
    }

    return InvoiceRequest(
      saleId: saleId,
      issuedAt: DateTime.now(),
      issuer: issuer,
      customer: customer,
      paymentMethod: PaymentMethod.values.byName(sale.paymentMethod),
      lines: [
        for (final i in items)
          InvoiceLine(
            name: i.productName,
            barcode: i.barcode,
            quantity: i.quantity,
            unitPrice: i.unitPrice,
            taxPercent: i.taxPercent,
            taxAmount: i.taxAmount,
            lineTotal: i.lineTotal,
          ),
      ],
      subtotal: sale.subtotal,
      taxTotal: sale.taxTotal,
      total: sale.total,
    );
  }

  @override
  Future<bool> isIssued(int saleId) async {
    final row = await (_db.select(
      _db.invoices,
    )..where((t) => t.saleId.equals(saleId))).getSingleOrNull();
    return row != null;
  }

  @override
  Future<void> saveIssued(InvoiceRequest request, InvoiceResult result) {
    return _db.transaction(() async {
      await _db
          .into(_db.invoices)
          .insert(
            InvoicesCompanion.insert(
              saleId: request.saleId,
              number: result.number,
              cufe: result.cufe,
              qrData: result.qrData,
              pdfUrl: Value(result.pdfUrl),
              emailSentTo: Value(result.emailSentTo),
              isSimulated: Value(result.isSimulated),
              requestJson: jsonEncode(request.toJson()),
              issuedAt: request.issuedAt,
            ),
          );
      await (_db.update(
        _db.sales,
      )..where((t) => t.id.equals(request.saleId))).write(
        SalesCompanion(
          invoiceStatus: const Value('issued'),
          invoiceError: const Value<String?>(null),
        ),
      );
    });
  }

  @override
  Future<void> saveError(int saleId, String message) =>
      (_db.update(_db.sales)..where((t) => t.id.equals(saleId))).write(
        SalesCompanion(
          invoiceStatus: const Value('error'),
          invoiceError: Value<String?>(message),
        ),
      );

  @override
  Future<InvoiceDocument?> findDocument(int saleId) async {
    final row = await (_db.select(
      _db.invoices,
    )..where((t) => t.saleId.equals(saleId))).getSingleOrNull();
    if (row == null) return null;
    return InvoiceDocument(
      request: InvoiceRequest.fromJson(
        jsonDecode(row.requestJson) as Map<String, dynamic>,
      ),
      result: InvoiceResult(
        number: row.number,
        cufe: row.cufe,
        qrData: row.qrData,
        pdfUrl: row.pdfUrl,
        emailSentTo: row.emailSentTo,
        isSimulated: row.isSimulated,
      ),
    );
  }

  @override
  Future<List<int>> pendingSaleIds() async {
    final rows =
        await (_db.select(_db.sales)
              ..where((t) => t.invoiceStatus.equals('issued').not())
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return rows.map((r) => r.id).toList();
  }
}
  