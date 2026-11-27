import '../../../core/errors/app_exception.dart';
import '../../invoicing/domain/invoice_repository.dart';
import '../../settings/domain/printer_config.dart';
import '../../settings/domain/settings_repository.dart';
import 'printer_gateway.dart';
import 'receipt_formatter.dart';

class PrintReceipt {
  const PrintReceipt(
    this._invoices,
    this._settings,
    this._gateway,
    this._formatter,
  );

  final InvoiceRepository _invoices;
  final SettingsRepository _settings;
  final PrinterGateway _gateway;
  final ReceiptFormatter _formatter;

  Future<void> invoice(int saleId) async {
    final config = await _requireConfig();
    final document = await _invoices.findDocument(saleId);
    if (document == null) {
      throw const AppException('La factura aún no se ha emitido');
    }
    await _send(
      config,
      await _formatter.formatInvoice(document, config.paperWidth),
    );
  }

  Future<void> test() async {
    final config = await _requireConfig();
    await _send(config, await _formatter.formatTest(config.paperWidth));
  }

  Future<PrinterConfig> _requireConfig() async {
    final config = await _settings.loadPrinter();
    if (!config.isConfigured) {
      throw const AppException('Configura la impresora en Más > Impresora');
    }
    return config;
  }

  Future<void> _send(PrinterConfig config, List<int> bytes) async {
    if (!await _gateway.hasPermission) {
      throw const AppException(
        'Falta el permiso de Bluetooth. Actívalo en los ajustes de la app.',
      );
    }
    if (!await _gateway.isBluetoothEnabled) {
      throw const AppException('Activa el Bluetooth del celular');
    }
    if (!await _gateway.isConnected) {
      final connected = await _gateway.connect(config.macAddress);
      if (!connected) {
        throw AppException(
          'No se pudo conectar con ${config.name}. '
          'Verifica que esté encendida y emparejada.',
        );
      }
    }
    if (!await _gateway.write(bytes)) {
      throw const AppException('No se pudo imprimir. Intenta de nuevo.');
    }
  }
}
