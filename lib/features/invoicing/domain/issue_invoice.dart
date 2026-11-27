import '../../../core/errors/app_exception.dart';
import '../../../core/network/network_checker.dart';
import '../../settings/domain/settings_repository.dart';
import 'invoice_provider.dart';
import 'invoice_repository.dart';

/// Emite la factura de una venta. Es idempotente: si ya está emitida, no hace nada.
class IssueInvoice {
  const IssueInvoice(
    this._repository,
    this._provider,
    this._settings,
    this._network,
  );

  final InvoiceRepository _repository;
  final InvoiceProvider _provider;
  final SettingsRepository _settings;
  final NetworkChecker _network;

  Future<void> call(int saleId) async {
    if (await _repository.isIssued(saleId)) return;
    if (!await _network.isOnline) throw const OfflineException();

    final issuer = await _settings.loadIssuer();
    if (!issuer.isComplete) {
      throw const ValidationException(
        'Configura los datos del emisor en Más > Configuración',
      );
    }

    final request = await _repository.buildRequest(saleId, issuer);
    try {
      final result = await _provider.issue(request);
      await _repository.saveIssued(request, result);
    } on InvoiceException catch (e) {
      await _repository.saveError(saleId, e.message);
      rethrow;
    }
  }
}

/// Reintenta las facturas pendientes o con error. Devuelve cuántas se emitieron.
class RetryPendingInvoices {
  const RetryPendingInvoices(this._repository, this._issue);

  final InvoiceRepository _repository;
  final IssueInvoice _issue;

  Future<int> call() async {
    var issued = 0;
    for (final saleId in await _repository.pendingSaleIds()) {
      try {
        await _issue(saleId);
        issued++;
      } on OfflineException {
        rethrow;
      } on ValidationException {
        rethrow;
      } on AppException {
        continue;
      }
    }
    return issued;
  }
}
