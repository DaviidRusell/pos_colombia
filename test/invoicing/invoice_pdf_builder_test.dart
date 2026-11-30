import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/units/units.dart';
import 'package:pos_colombia/features/customers/domain/customer.dart';
import 'package:pos_colombia/features/invoicing/data/invoice_pdf_builder.dart';
import 'package:pos_colombia/features/invoicing/domain/invoice_models.dart';
import 'package:pos_colombia/features/sales/domain/payment_method.dart';
import 'package:pos_colombia/features/settings/domain/issuer_profile.dart';

void main() {
  final request = InvoiceRequest(
    saleId: 1,
    issuedAt: DateTime(2026, 11, 28, 10),
    issuer: const IssuerProfile(name: 'Mi Tienda', nit: '900123456-7'),
    customer: Customer.finalConsumer,
    paymentMethod: PaymentMethod.cash,
    lines: const [
      InvoiceLine(
        name: 'Arroz 500 g',
        barcode: '1',
        quantity: 2,
        unitPrice: 3200,
        taxPercent: 0,
        taxAmount: 0,
        lineTotal: 6400,
      ),
      InvoiceLine(
        name: 'Arroz a granel',
        barcode: '2',
        quantity: 1250,
        unitPrice: 3200,
        taxPercent: 0,
        taxAmount: 0,
        lineTotal: 4000,
        unit: UnitType.kg,
      ),
    ],
    subtotal: 10400,
    taxTotal: 0,
    total: 10400,
  );

  test('la tabla incluye el nombre de cada producto', () {
    final rows = InvoicePdfBuilder.tableRows(request);
    expect(rows, hasLength(3));
    expect(rows[0], ['Producto', 'Cant.', 'Precio', 'Total']);
    expect(rows[1].first, 'Arroz 500 g');
    expect(rows[2].first, 'Arroz a granel');
    expect(rows[2][1], '1,25 kg');
    expect(rows[2][2], contains('/kg'));
    expect(rows.every((r) => r.length == 4), isTrue);
  });

  test('genera un PDF válido', () async {
    final bytes = await InvoicePdfBuilder().build(
      InvoiceDocument(
        request: request,
        result: const InvoiceResult(
          number: 'SIM000001',
          cufe: 'abc',
          qrData: 'SIMULADO|SIM000001|abc',
          isSimulated: true,
        ),
      ),
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
