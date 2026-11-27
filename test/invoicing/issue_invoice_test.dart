import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/database/app_database.dart';
import 'package:pos_colombia/core/errors/app_exception.dart';
import 'package:pos_colombia/core/network/network_checker.dart';
import 'package:pos_colombia/features/customers/domain/customer.dart';
import 'package:pos_colombia/features/invoicing/data/invoice_repository_impl.dart';
import 'package:pos_colombia/features/invoicing/data/simulated_invoice_provider.dart';
import 'package:pos_colombia/features/invoicing/domain/invoice_provider.dart';
import 'package:pos_colombia/features/invoicing/domain/invoice_status.dart';
import 'package:pos_colombia/features/invoicing/domain/issue_invoice.dart';
import 'package:pos_colombia/features/products/data/product_repository_impl.dart';
import 'package:pos_colombia/features/products/domain/product.dart';
import 'package:pos_colombia/features/sales/data/sale_repository_impl.dart';
import 'package:pos_colombia/features/sales/domain/cart.dart';
import 'package:pos_colombia/features/settings/data/settings_repository_impl.dart';
import 'package:pos_colombia/features/settings/domain/issuer_profile.dart';

class _FakeNetwork implements NetworkChecker {
  _FakeNetwork(this.online);
  bool online;

  @override
  Future<bool> get isOnline async => online;
}

void main() {
  late AppDatabase db;
  late SaleRepositoryImpl sales;
  late InvoiceRepositoryImpl invoices;
  late SettingsRepositoryImpl settings;
  late _FakeNetwork network;
  late int saleId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final products = ProductRepositoryImpl(db);
    sales = SaleRepositoryImpl(db);
    invoices = InvoiceRepositoryImpl(db);
    settings = SettingsRepositoryImpl(db);
    network = _FakeNetwork(true);

    await settings.saveIssuer(
      const IssuerProfile(name: 'Mi Tienda', nit: '900123456-7'),
    );
    await products.save(
      const Product(
        barcode: '1',
        name: 'Arroz',
        price: 11900,
        taxPercent: 19,
        stock: 10,
      ),
    );
    final arroz = (await products.findByBarcode('1'))!;
    saleId = await sales.create(
      Cart(lines: [CartLine(product: arroz, quantity: 2)]),
    );
  });
  tearDown(() => db.close());

  IssueInvoice useCase(InvoiceProvider provider) =>
      IssueInvoice(invoices, provider, settings, network);

  SimulatedInvoiceProvider okProvider() =>
      SimulatedInvoiceProvider(latency: Duration.zero);

  test('emite la factura y guarda el documento a consumidor final', () async {
    await useCase(okProvider())(saleId);

    final doc = await invoices.findDocument(saleId);
    expect(doc, isNotNull);
    expect(doc!.result.number, startsWith('SIM'));
    expect(doc.result.cufe.length, 96);
    expect(doc.request.total, 23800);
    expect(doc.request.customer.document, Customer.finalConsumerDocument);

    final sale = (await sales.watchRecent().first).single;
    expect(sale.invoiceStatus, InvoiceStatus.issued);
  });

  test(
    'un error del proveedor deja la venta en error y se puede reintentar',
    () async {
      final failing = useCase(
        SimulatedInvoiceProvider(
          latency: Duration.zero,
          failWith: 'Proveedor caído',
        ),
      );
      await expectLater(failing(saleId), throwsA(isA<InvoiceException>()));

      var sale = (await sales.watchRecent().first).single;
      expect(sale.invoiceStatus, InvoiceStatus.error);
      expect(sale.invoiceError, 'Proveedor caído');

      await useCase(okProvider())(saleId);
      sale = (await sales.watchRecent().first).single;
      expect(sale.invoiceStatus, InvoiceStatus.issued);
      expect(sale.invoiceError, isNull);
    },
  );

  test('sin internet no emite y no deja rastro', () async {
    network.online = false;
    await expectLater(
      useCase(okProvider())(saleId),
      throwsA(isA<OfflineException>()),
    );
    expect(await invoices.findDocument(saleId), isNull);
  });

  test('emitir dos veces no duplica la factura', () async {
    final issue = useCase(okProvider());
    await issue(saleId);
    await issue(saleId);
    expect(await invoices.pendingSaleIds(), isEmpty);
  });

  test('exige los datos del emisor', () async {
    await settings.saveIssuer(const IssuerProfile());
    await expectLater(
      useCase(okProvider())(saleId),
      throwsA(isA<ValidationException>()),
    );
  });
}
