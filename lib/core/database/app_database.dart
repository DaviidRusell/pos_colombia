import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'database_location.dart';

part 'app_database.g.dart';

/// Versión actual del esquema. También valida copias de seguridad.
const kSchemaVersion = 6;

/// Tabla de productos. Montos en pesos enteros (COP).
@DataClassName('ProductRow')
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get barcode => text().unique()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  IntColumn get cost => integer().withDefault(const Constant(0))();
  IntColumn get price => integer()();
  IntColumn get taxPercent => integer().withDefault(const Constant(0))();
  TextColumn get unitType => text().withDefault(const Constant('unit'))();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  IntColumn get minStock => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('SupplierRow')
class Suppliers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get document => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get email => text().withDefault(const Constant(''))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

/// Historial de movimientos. [quantity] siempre es positiva;
/// el sentido (suma o resta) lo define [type].
@DataClassName('StockMovementRow')
class StockMovements extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  TextColumn get type => text()();
  IntColumn get quantity => integer()();
  IntColumn get unitCost => integer().nullable()();
  IntColumn get supplierId => integer().nullable().references(Suppliers, #id)();
  TextColumn get reason => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('CustomerRow')
class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get documentType => text().withDefault(const Constant('cc'))();
  TextColumn get document => text()();
  TextColumn get email => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get address => text().withDefault(const Constant(''))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

/// Venta. [customerId] nulo significa consumidor final.
/// Montos en pesos enteros: [subtotal] es la base sin IVA.
@DataClassName('SaleRow')
class Sales extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get customerId => integer().nullable().references(Customers, #id)();
  TextColumn get paymentMethod => text()();
  IntColumn get subtotal => integer()();
  IntColumn get taxTotal => integer()();
  IntColumn get total => integer()();
  TextColumn get invoiceStatus =>
      text().withDefault(const Constant('pending'))();
  TextColumn get invoiceError => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Ítem de venta con copia del nombre, código y precio al momento de vender.
@DataClassName('SaleItemRow')
class SaleItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get saleId => integer().references(Sales, #id)();
  IntColumn get productId => integer().references(Products, #id)();
  TextColumn get productName => text()();
  TextColumn get barcode => text()();
  IntColumn get quantity => integer()();
  IntColumn get unitPrice => integer()();
  IntColumn get taxPercent => integer()();
  IntColumn get taxAmount => integer()();
  IntColumn get lineTotal => integer()();
  IntColumn get unitCost => integer().withDefault(const Constant(0))();
  TextColumn get unitType => text().withDefault(const Constant('unit'))();
}

/// Factura emitida. [requestJson] es la copia fija de lo que se facturó.
@DataClassName('InvoiceRow')
class Invoices extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get saleId => integer().references(Sales, #id).unique()();
  TextColumn get number => text()();
  TextColumn get cufe => text()();
  TextColumn get qrData => text()();
  TextColumn get pdfUrl => text().nullable()();
  TextColumn get emailSentTo => text().nullable()();
  BoolColumn get isSimulated => boolean().withDefault(const Constant(false))();
  TextColumn get requestJson => text()();
  DateTimeColumn get issuedAt => dateTime()();
}

/// Configuración clave-valor (datos del emisor, etc.).
@DataClassName('SettingRow')
class AppSettings extends Table {
  TextColumn get settingKey => text()();
  TextColumn get settingValue => text()();

  @override
  Set<Column> get primaryKey => {settingKey};
}

@DriftDatabase(
  tables: [
    Products,
    Suppliers,
    StockMovements,
    Customers,
    Sales,
    SaleItems,
    Invoices,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: databaseName,
              native: DriftNativeOptions(
                databasePath: () async => (await databaseFile()).path,
              ),
            ),
      );

  @override
  int get schemaVersion => kSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(suppliers);
        await m.createTable(stockMovements);
      }
      if (from < 3) {
        await m.createTable(customers);
        await m.createTable(sales);
        await m.createTable(saleItems);
      }
      // Si venía de <3, `sales` ya se creó con invoiceError.
      if (from >= 3 && from < 4) {
        await m.addColumn(sales, sales.invoiceError);
      }
      // Si venía de <3, saleItems ya se creó con unitCost.
      if (from >= 3 && from < 5) {
        await m.addColumn(saleItems, saleItems.unitCost);
      }
      if (from < 4) {
        await m.createTable(invoices);
        await m.createTable(appSettings);
      }
      if (from < 6) {
        await m.addColumn(products, products.unitType);
      }
      if (from >= 3 && from < 6) {
        await m.addColumn(saleItems, saleItems.unitType);
      }
    },

    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
