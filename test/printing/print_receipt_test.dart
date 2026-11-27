import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/database/app_database.dart';
import 'package:pos_colombia/core/errors/app_exception.dart';
import 'package:pos_colombia/core/network/network_checker.dart';
import 'package:pos_colombia/features/invoicing/data/invoice_repository_impl.dart';
import 'package:pos_colombia/features/invoicing/data/simulated_invoice_provider.dart';
import 'package:pos_colombia/features/invoicing/domain/issue_invoice.dart';
import 'package:pos_colombia/features/printing/domain/print_receipt.dart';
import 'package:pos_colombia/features/printing/domain/printer_gateway.dart';
import 'package:pos_colombia/features/printing/domain/receipt_formatter.dart';
import 'package:pos_colombia/features/invoicing/domain/invoice_models.dart';
import 'package:pos_colombia/features/products/data/product_repository_impl.dart';
import 'package:pos_colombia/features/products/domain/product.dart';
import 'package:pos_colombia/features/sales/data/sale_repository_impl.dart';
import 'package:pos_colombia/features/sales/domain/cart.dart';
import 'package:pos_colombia/features/settings/data/settings_repository_impl.dart';
import 'package:pos_colombia/features/settings/domain/issuer_profile.dart';
import 'package:pos_colombia/features/settings/domain/printer_config.dart';

class _Online implements NetworkChecker {
  @override
  Future<bool> get isOnline async => true;
}

class _FakeGateway implements PrinterGateway {
  bool connected = false;
  bool connectOk = true;
  bool writeOk = true;
  int connectCalls = 0;
  List<int>? written;

  @override
  Future<bool> get hasPermission async => true;
  @override
  Future<bool> get isBluetoothEnabled async => true;
  @override
  Future<List<PrinterDevice>> pairedDevices() async => const [];
  @override
  Future<bool> get isConnected async => connected;
  @override
  Future<bool> connect(String address) async {
    connectCalls++;
    connected = connectOk;
    return connectOk;
  }

  @override
  Future<bool> write(List<int> bytes) async {
    written = bytes;
    return writeOk;
  }

  @override
  Future<void> disconnect() async => connected = false;
}

class _FakeFormatter implements ReceiptFormatter {
  @override
  Future<List<int>> formatInvoice(InvoiceDocument d, PaperWidth p) async => [
    1,
    2,
    3,
  ];
  @override
  Future<List<int>> formatTest(PaperWidth p) async => [9];
}

void main() {
  late AppDatabase db;
  late SettingsRepositoryImpl settings;
  late InvoiceRepositoryImpl invoices;
  late _FakeGateway gateway;
  late PrintReceipt printReceipt;
  late int saleId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    settings = SettingsRepositoryImpl(db);
    invoices = InvoiceRepositoryImpl(db);
    gateway = _FakeGateway();
    printReceipt = PrintReceipt(invoices, settings, gateway, _FakeFormatter());

    await settings.saveIssuer(
      const IssuerProfile(name: 'Mi Tienda', nit: '900123456-7'),
    );
    final products = ProductRepositoryImpl(db);
    await products.save(
      const Product(barcode: '1', name: 'Arroz', price: 5000, stock: 5),
    );
    final arroz = (await products.findByBarcode('1'))!;
    saleId = await SaleRepositoryImpl(db)
        .create(Cart(lines: [CartLine(product: arroz, quantity: 1)]));
    await IssueInvoice(
      invoices,
      SimulatedInvoiceProvider(latency: Duration.zero),
      settings,
      _Online(),
    )(saleId);
  });
  tearDown(() => db.close());

  Future<void> configure() => settings.savePrinter(
    const PrinterConfig(macAddress: 'AA:BB', name: 'Termica'),
  );

  test('conecta y envía los bytes a la impresora', () async {
    await configure();
    await printReceipt.invoice(saleId);
    expect(gateway.connectCalls, 1);
    expect(gateway.written, [1, 2, 3]);
  });

  test('sin impresora configurada falla con mensaje claro', () async {
    await expectLater(
      printReceipt.invoice(saleId),
      throwsA(isA<AppException>()),
    );
  });

  test('falla si no logra conectar', () async {
    await configure();
    gateway.connectOk = false;
    await expectLater(
      printReceipt.invoice(saleId),
      throwsA(isA<AppException>()),
    );
    expect(gateway.written, isNull);
  });

  test('falla si la factura no existe', () async {
    await configure();
    await expectLater(printReceipt.invoice(9999), throwsA(isA<AppException>()));
  });
}
