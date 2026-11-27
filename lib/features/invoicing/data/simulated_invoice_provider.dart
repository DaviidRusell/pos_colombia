import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/invoice_models.dart';
import '../domain/invoice_provider.dart';

/// Proveedor de mentira para desarrollo. NO emite documentos válidos.
/// El CUFE es un hash SHA-384 de ejemplo, no el cálculo oficial de la DIAN.
class SimulatedInvoiceProvider implements InvoiceProvider {
  SimulatedInvoiceProvider({
    this.latency = const Duration(milliseconds: 700),
    this.failWith,
  });

  final Duration latency;

  /// Si no es nulo, toda emisión falla con este mensaje (para probar errores).
  final String? failWith;

  @override
  String get name => 'Simulado (sin validez fiscal)';

  @override
  Future<InvoiceResult> issue(InvoiceRequest request) async {
    await Future<void>.delayed(latency);
    if (failWith != null) throw InvoiceException(failWith!);

    final number = 'SIM${request.saleId.toString().padLeft(6, '0')}';
    final payload = [
      number,
      request.issuedAt.toIso8601String(),
      request.subtotal,
      request.taxTotal,
      request.total,
      request.issuer.nit,
      request.customer.document,
    ].join('|');
    final cufe = sha384.convert(utf8.encode(payload)).toString();
    final email = request.customer.email.trim();

    return InvoiceResult(
      number: number,
      cufe: cufe,
      qrData: 'SIMULADO|$number|$cufe',
      emailSentTo: email.isEmpty ? null : email,
      isSimulated: true,
    );
  }
}
