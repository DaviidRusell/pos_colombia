import '../../invoicing/domain/invoice_models.dart';
import '../../settings/domain/printer_config.dart';

/// Convierte una factura en los bytes que entiende la impresora.
abstract interface class ReceiptFormatter {
  Future<List<int>> formatInvoice(InvoiceDocument document, PaperWidth paper);
  Future<List<int>> formatTest(PaperWidth paper);
}
