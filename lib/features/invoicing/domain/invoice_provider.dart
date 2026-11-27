import 'invoice_models.dart';

/// Contrato con el proveedor de facturación electrónica.
///
/// Las implementaciones deben:
/// - lanzar solo [InvoiceException] (nunca errores de red crudos);
/// - encargarse del envío del correo al cliente cuando haya correo;
/// - devolver número, CUFE y datos del QR.
abstract interface class InvoiceProvider {
  String get name;
  Future<InvoiceResult> issue(InvoiceRequest request);
}
