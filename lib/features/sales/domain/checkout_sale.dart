import '../../../core/errors/app_exception.dart';
import '../../../core/network/network_checker.dart';
import '../../invoicing/domain/issue_invoice.dart';
import '../../settings/domain/settings_repository.dart';
import 'cart.dart';
import 'sale_usecases.dart';

class CheckoutResult {
  const CheckoutResult({required this.saleId, this.invoiceError});

  final int saleId;

  /// Mensaje si la venta se guardó pero la factura no se pudo emitir.
  final String? invoiceError;

  bool get invoiced => invoiceError == null;
}

/// Cobra: valida, guarda la venta (con stock) y emite la factura.
class CheckoutSale {
  const CheckoutSale(
    this._completeSale,
    this._issueInvoice,
    this._settings,
    this._network,
  );

  final CompleteSale _completeSale;
  final IssueInvoice _issueInvoice;
  final SettingsRepository _settings;
  final NetworkChecker _network;

  Future<CheckoutResult> call(Cart cart) async {
    if (cart.isEmpty) {
      throw const ValidationException('El carrito está vacío');
    }
    if (!(await _settings.loadIssuer()).isComplete) {
      throw const ValidationException(
        'Configura los datos del emisor en Más > Configuración antes de vender',
      );
    }
    if (!await _network.isOnline) throw const OfflineException();

    final saleId = await _completeSale(cart);
    try {
      await _issueInvoice(saleId);
      return CheckoutResult(saleId: saleId);
    } on AppException catch (e) {
      return CheckoutResult(saleId: saleId, invoiceError: e.message);
    }
  }
}