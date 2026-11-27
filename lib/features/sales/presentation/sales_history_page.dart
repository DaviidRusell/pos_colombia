import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/money.dart';
import '../../invoicing/domain/invoice_status.dart';
import '../../invoicing/presentation/invoice_page.dart';
import '../../invoicing/presentation/invoice_providers.dart';
import 'sales_providers.dart';

class SalesHistoryPage extends ConsumerWidget {
  const SalesHistoryPage({super.key});

  void _show(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _retryOne(
    BuildContext context,
    WidgetRef ref,
    int saleId,
  ) async {
    final issue = ref.read(issueInvoiceProvider);
    try {
      await issue(saleId);
      if (context.mounted) _show(context, 'Factura emitida');
    } on AppException catch (e) {
      if (context.mounted) _show(context, e.message);
    }
  }

  Future<void> _retryAll(BuildContext context, WidgetRef ref) async {
    final retry = ref.read(retryPendingInvoicesProvider);
    try {
      final count = await retry();
      if (context.mounted) _show(context, 'Facturas emitidas: $count');
    } on AppException catch (e) {
      if (context.mounted) _show(context, e.message);
    }
  }

  Widget _statusIcon(InvoiceStatus status) => switch (status) {
    InvoiceStatus.issued => const Icon(Icons.check_circle, color: Colors.green),
    InvoiceStatus.pending => const Icon(Icons.schedule, color: Colors.orange),
    InvoiceStatus.error => const Icon(Icons.error, color: Colors.red),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sales = ref.watch(salesHistoryProvider);
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de ventas'),
        actions: [
          IconButton(
            tooltip: 'Reintentar facturas pendientes',
            icon: const Icon(Icons.sync),
            onPressed: () => _retryAll(context, ref),
          ),
        ],
      ),
      body: sales.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) => items.isEmpty
            ? const Center(child: Text('Sin ventas'))
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final s = items[i];
                  final issued = s.invoiceStatus == InvoiceStatus.issued;
                  return ListTile(
                    title: Text('Venta #${s.id} · ${formatCop(s.total)}'),
                    subtitle: Text(
                      [
                        s.customerName,
                        s.paymentMethod.label,
                        dateFormat.format(s.createdAt),
                        if (!issued) 'Toca para reintentar la factura',
                        if (s.invoiceError != null) s.invoiceError!,
                      ].join(' · '),
                    ),
                    trailing: _statusIcon(s.invoiceStatus),
                    onTap: () {
                      if (issued) {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => InvoicePage(saleId: s.id),
                          ),
                        );
                      } else {
                        _retryOne(context, ref, s.id);
                      }
                    },
                  );
                },
              ),
      ),
    );
  }
}
