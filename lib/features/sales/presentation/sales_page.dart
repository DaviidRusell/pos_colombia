import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../invoicing/presentation/invoice_page.dart';
import '../domain/checkout_sale.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/barcode_scanner_view.dart';
import '../../customers/domain/customer.dart';
import '../../customers/presentation/customer_picker_page.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/product_form_page.dart';
import '../../products/presentation/product_picker_page.dart';
import '../../products/presentation/product_providers.dart';
import '../domain/payment_method.dart';
import 'sales_history_page.dart';
import 'sales_providers.dart';
import '../../printing/presentation/printing_providers.dart';
import '../../settings/presentation/settings_providers.dart';

class SalesPage extends ConsumerStatefulWidget {
  const SalesPage({super.key});

  @override
  ConsumerState<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends ConsumerState<SalesPage> {
  bool _scannerOn = false;
  bool _saving = false;

  Future<void> _autoPrint(int saleId) async {
    final config = await ref.read(settingsRepositoryProvider).loadPrinter();
    if (!mounted || !config.autoPrint || !config.isConfigured) return;
    try {
      await ref.read(printReceiptProvider).invoice(saleId);
    } on AppException catch (e) {
      _message('No se imprimió: ${e.message}');
    }
  }

  void _message(String text, {SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action));
  }

  void _addToCart(Product product) {
    try {
      ref.read(cartProvider.notifier).add(product);
    } on AppException catch (e) {
      _message(e.message);
    }
  }

  Future<void> _onScanned(String code) async {
    final product = await ref
        .read(productRepositoryProvider)
        .findByBarcode(code);
    if (!mounted) return;
    if (product == null) {
      _message(
        'Producto no registrado: $code',
        action: SnackBarAction(
          label: 'Crear',
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => ProductFormPage(initialBarcode: code),
            ),
          ),
        ),
      );
      return;
    }
    _addToCart(product);
  }

  Future<void> _searchProduct() async {
    final picked = await Navigator.of(context).push<Product>(
      MaterialPageRoute(builder: (_) => const ProductPickerPage()),
    );
    if (picked != null) _addToCart(picked);
  }

  Future<void> _pickCustomer() async {
    final customer = await Navigator.of(context).push<Customer>(
      MaterialPageRoute(builder: (_) => const CustomerPickerPage()),
    );
    if (customer != null) {
      ref.read(cartProvider.notifier).setCustomer(customer);
    }
  }

  Future<void> _charge() async {
    final cart = ref.read(cartProvider);
    final notifier = ref.read(cartProvider.notifier);
    final checkout = ref.read(checkoutSaleProvider);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);

    CheckoutResult? result;
    try {
      result = await checkout(cart);
      notifier.clear();
    } on AppException catch (e) {
      _message(e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }

    if (result == null || !mounted) return;
    if (result.invoiced) {
      await _autoPrint(result.saleId);
      if (!mounted) return;
      await navigator.push<void>(
        MaterialPageRoute(builder: (_) => InvoicePage(saleId: result!.saleId)),
      );
    } else {
      _message(
        'Venta #${result.saleId} guardada. '
        'Factura pendiente: ${result.invoiceError}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final notifier = ref.read(cartProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Venta'),
        actions: [
          IconButton(
            tooltip: _scannerOn ? 'Apagar cámara' : 'Escanear',
            icon: Icon(_scannerOn ? Icons.videocam_off : Icons.qr_code_scanner),
            onPressed: () => setState(() => _scannerOn = !_scannerOn),
          ),
          IconButton(
            tooltip: 'Buscar producto',
            icon: const Icon(Icons.search),
            onPressed: _searchProduct,
          ),
          IconButton(
            tooltip: 'Historial',
            icon: const Icon(Icons.receipt_long),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const SalesHistoryPage()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_scannerOn)
            SizedBox(
              height: 180,
              child: ClipRect(
                child: BarcodeScannerView(
                  onScanned: _onScanned,
                  repeatDelay: const Duration(milliseconds: 1500),
                ),
              ),
            ),
          Expanded(
            child: cart.isEmpty
                ? const Center(child: Text('Escanea o busca un producto'))
                : ListView.separated(
                    itemCount: cart.lines.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final line = cart.lines[i];
                      final id = line.product.id!;
                      return Dismissible(
                        key: ValueKey(id),
                        background: Container(color: Colors.red),
                        onDismissed: (_) => notifier.remove(id),
                        child: ListTile(
                          title: Text(line.product.name),
                          subtitle: Text(
                            '${formatCop(line.product.price)} × ${line.quantity}'
                            ' = ${formatCop(line.total)}'
                            '${line.product.taxPercent > 0 ? ' · IVA ${line.product.taxPercent}%' : ''}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => notifier.decrease(id),
                              ),
                              Text('${line.quantity}'),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () => _addToCart(line.product),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Material(
            elevation: 8,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.person),
                      title: Text(cart.customer.name),
                      subtitle: Text(cart.customer.document),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _pickCustomer,
                    ),
                    SegmentedButton<PaymentMethod>(
                      showSelectedIcon: false,
                      segments: [
                        for (final m in PaymentMethod.values)
                          ButtonSegment(value: m, label: Text(m.label)),
                      ],
                      selected: {cart.paymentMethod},
                      onSelectionChanged: (s) =>
                          notifier.setPaymentMethod(s.first),
                    ),
                    const SizedBox(height: 8),
                    _TotalRow('Subtotal', cart.subtotal),
                    _TotalRow('IVA', cart.taxTotal),
                    _TotalRow('Total', cart.total, bold: true),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: cart.isEmpty || _saving ? null : _charge,
                        child: Text(_saving ? 'Guardando…' : 'Cobrar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow(this.label, this.value, {this.bold = false});
  final String label;
  final int value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(context).textTheme.titleLarge
        : Theme.of(context).textTheme.bodyMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(formatCop(value), style: style),
      ],
    );
  }
}
