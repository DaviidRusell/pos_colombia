import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:printing/printing.dart';

import '../../../core/errors/app_exception.dart';
import '../../printing/presentation/printing_providers.dart';

import '../../../core/utils/money.dart';
import '../domain/invoice_models.dart';
import 'invoice_providers.dart';

import 'dart:typed_data';

class InvoicePage extends ConsumerWidget {
  const InvoicePage({super.key, required this.saleId});
  final int saleId;

  Future<void> _printThermal(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(printReceiptProvider).invoice(saleId);
      messenger.showSnackBar(
        const SnackBar(content: Text('Enviada a la impresora')),
      );
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<Uint8List?> _pdfBytes(WidgetRef ref) async {
    final doc = await ref.read(invoiceRepositoryProvider).findDocument(saleId);
    if (doc == null) return null;
    return ref.read(invoicePdfBuilderProvider).build(doc);
  }

  Future<void> _sharePdf(WidgetRef ref) async {
    final doc = await ref.read(invoiceRepositoryProvider).findDocument(saleId);
    if (doc == null) return;
    final bytes = await ref.read(invoicePdfBuilderProvider).build(doc);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'factura-${doc.result.number}.pdf',
    );
  }

  Future<void> _systemPrint(WidgetRef ref) async {
    final bytes = await _pdfBytes(ref);
    if (bytes == null) return;
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final document = ref.watch(invoiceDocumentProvider(saleId));
    final issued = document.value != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Factura electrónica'),
        actions: [
          if (issued)
            IconButton(
              tooltip: 'Imprimir con el sistema (AirPrint / PDF)',
              icon: const Icon(Icons.print_outlined),
              onPressed: () => _systemPrint(ref),
            ),
        ],
      ),
      body: document.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (doc) => doc == null
            ? const Center(child: Text('La factura aún no se ha emitido'))
            : _InvoiceView(document: doc),
      ),
      bottomNavigationBar: issued
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _printThermal(context, ref),
                        icon: const Icon(Icons.print),
                        label: const Text('Imprimir'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _sharePdf(ref),
                        icon: const Icon(Icons.picture_as_pdf),
                        label: const Text('PDF'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

class _InvoiceView extends StatelessWidget {
  const _InvoiceView({required this.document});
  final InvoiceDocument document;

  @override
  Widget build(BuildContext context) {
    final request = document.request;
    final result = document.result;
    final issuer = request.issuer;
    final textTheme = Theme.of(context).textTheme;
    final date = DateFormat('dd/MM/yyyy HH:mm').format(request.issuedAt);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (result.isSimulated)
          Container(
            padding: const EdgeInsets.all(8),
            margin: const EdgeInsets.only(bottom: 12),
            color: Colors.orange,
            child: const Text(
              'FACTURA SIMULADA - SIN VALIDEZ FISCAL',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        Text(issuer.name, style: textTheme.titleLarge),
        Text('NIT ${issuer.nit}'),
        if (issuer.address.isNotEmpty) Text(issuer.address),
        if (issuer.phone.isNotEmpty) Text('Tel. ${issuer.phone}'),
        const Divider(height: 24),
        Text('Factura N° ${result.number}', style: textTheme.titleMedium),
        Text(date),
        const SizedBox(height: 8),
        Text('Cliente: ${request.customer.name}'),
        Text(
          '${request.customer.documentType.label}: ${request.customer.document}',
        ),
        Text('Pago: ${request.paymentMethod.label}'),
        const Divider(height: 24),
        for (final line in request.lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(line.name),
                      Text(
                        '${line.quantity} × ${formatCop(line.unitPrice)}'
                        ' · IVA ${line.taxPercent}%',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(formatCop(line.lineTotal)),
              ],
            ),
          ),
        const Divider(height: 24),
        _row('Subtotal', request.subtotal),
        _row('IVA', request.taxTotal),
        _row('Total', request.total, style: textTheme.titleLarge),
        const SizedBox(height: 16),
        Center(
          child: QrImageView(
            data: result.qrData,
            size: 170,
            backgroundColor: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        const Text('CUFE', style: TextStyle(fontWeight: FontWeight.bold)),
        SelectableText(result.cufe, style: textTheme.bodySmall),
        const SizedBox(height: 12),
        Text(
          result.emailSentTo != null
              ? 'Factura enviada a ${result.emailSentTo}'
              : 'No se envió correo (el cliente no tiene correo registrado)',
        ),
      ],
    );
  }

  Widget _row(String label, int value, {TextStyle? style}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: style),
      Text(formatCop(value), style: style),
    ],
  );
}
