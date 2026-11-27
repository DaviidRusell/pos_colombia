import '../../settings/domain/issuer_profile.dart';
import 'invoice_models.dart';

abstract interface class InvoiceRepository {
  Future<InvoiceRequest> buildRequest(int saleId, IssuerProfile issuer);
  Future<bool> isIssued(int saleId);
  Future<void> saveIssued(InvoiceRequest request, InvoiceResult result);
  Future<void> saveError(int saleId, String message);
  Future<InvoiceDocument?> findDocument(int saleId);

  /// Ventas sin factura emitida, de la más antigua a la más reciente.
  Future<List<int>> pendingSaleIds();
}
