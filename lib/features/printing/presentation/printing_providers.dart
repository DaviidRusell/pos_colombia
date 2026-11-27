import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../invoicing/data/invoice_pdf_builder.dart';
import '../../invoicing/presentation/invoice_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../data/bluetooth_thermal_gateway.dart';
import '../data/escpos_receipt_formatter.dart';
import '../domain/print_receipt.dart';
import '../domain/printer_gateway.dart';
import '../domain/receipt_formatter.dart';

final printerGatewayProvider = Provider<PrinterGateway>(
  (ref) => BluetoothThermalGateway(),
);

final receiptFormatterProvider = Provider<ReceiptFormatter>(
  (ref) => EscPosReceiptFormatter(),
);

final printReceiptProvider = Provider(
  (ref) => PrintReceipt(
    ref.watch(invoiceRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
    ref.watch(printerGatewayProvider),
    ref.watch(receiptFormatterProvider),
  ),
);

final invoicePdfBuilderProvider = Provider((ref) => InvoicePdfBuilder());
