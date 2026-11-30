import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/units/units.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/barcode_scanner_view.dart';
import '../../customers/domain/customer.dart';
import '../../customers/presentation/customer_picker_page.dart';
import '../../invoicing/presentation/invoice_page.dart';
import '../../printing/presentation/printing_providers.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/product_form_page.dart';
import '../../products/presentation/product_picker_page.dart';
import '../../products/presentation/product_providers.dart';
import '../../scale/presentation/weight_dialog.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/cart.dart';
import '../domain/checkout_sale.dart';
import '../domain/payment_method.dart';
import 'sales_history_page.dart';
import 'sales_providers.dart';

class SalesPage extends ConsumerStatefulWidget {
  const SalesPage({super.key});

  @override
  ConsumerState<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends ConsumerState<SalesPage> {
  bool _scannerOn = false;
  bool _saving = false;
  bool _weighing = false;

  void _message(String text, {SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action));
  }

  int _quantityInCart(Product product) => ref
      .read(cartProvider)
      .lines
      .where((l) => l.product.id == product.id)
      .fold(0, (sum, l) => sum + l.quantity);

  Future<void> _addToCart(Product product) async {
    if (product.unit.isWeight) {
      await _weigh(product, replace: false);
      return;
    }
    try {
      ref.read(cartProvider.notifier).add(product);
    } on AppException catch (e) {
      _message(e.message);
    }
  }

  /// Pide el peso de un producto a granel. [replace] corrige la línea actual;
  /// si no, suma lo pesado a la línea.
  Future<void> _weigh(Product product, {required bool replace}) async {
    if (_weighing) return;
    final notifier = ref.read(cartProvider.notifier);
    final inCart = _quantityInCart(product);
    setState(() => _weighing = true);
    try {
      final quantity = await showWeightDialog(
        context,
        product: product,
        initialQuantity: replace ? inCart : null,
        maxQuantity: replace ? product.stock : product.stock - inCart,
        confirmLabel: replace ? 'Actualizar' : 'Agregar',
      );
      if (quantity == null) return;
      if (replace) {
        notifier.setQuantity(product, quantity);
      } else {
        notifier.addQuantity(product, quantity);
      }
    } on AppException catch (e) {
      _message(e.message);
    } finally {
      if (mounted) setState(() => _weighing = false);
    }
  }

  Future<void> _onScanned(String code) async {
    if (_weighing) return;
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
    await _addToCart(product);
  }

  Future<void> _searchProduct() async {
    final picked = await Navigator.of(context).push<Product>(
      MaterialPageRoute(builder: (_) => const ProductPickerPage()),
    );
    if (picked != null) await _addToCart(picked);
  }

  Future<void> _pickCustomer() async {
    final customer = await Navigator.of(context).push<Customer>(
      MaterialPageRoute(builder: (_) => const CustomerPickerPage()),
    );
    if (customer != null) {
      ref.read(cartProvider.notifier).setCustomer(customer);
    }
  }

  Future<void> _autoPrint(int saleId) async {
    final config = await ref.read(settingsRepositoryProvider).loadPrinter();
    if (!mounted || !config.autoPrint || !config.isConfigured) return;
    try {
      await ref.read(printReceiptProvider).invoice(saleId);
    } on AppException catch (e) {
      _message('No se imprimió: ${e.message}');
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
    final saleId = result.saleId;
    if (result.invoiced) {
      await _autoPrint(saleId);
      if (!mounted) return;
      await navigator.push<void>(
        MaterialPageRoute(builder: (_) => InvoicePage(saleId: saleId)),
      );
    } else {
      _message(
        'Venta #$saleId guardada. Factura pendiente: ${result.invoiceError}',
      );
    }
  }

  String _lineSubtitle(CartLine line) {
    final product = line.product;
    if (product.unit.isWeight) {
      return '${formatCop(product.price)}/${product.unit.symbol} × '
          '${formatQuantityWithUnit(line.quantity, product.unit)}'
          ' = ${formatCop(line.total)}'
          '${product.taxPercent > 0 ? ' · IVA ${product.taxPercent}%' : ''}';
    }
    return '${formatCop(product.price)} × ${line.quantity}'
        ' = ${formatCop(line.total)}'
        '${product.taxPercent > 0 ? ' · IVA ${product.taxPercent}%' : ''}';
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
                  paused: _weighing,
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
                      final weight = line.product.unit.isWeight;
                      return Dismissible(
                        key: ValueKey(id),
                        background: Container(color: Colors.red),
                        onDismissed: (_) => notifier.remove(id),
                        child: ListTile(
                          title: Text(line.product.name),
                          subtitle: Text(_lineSubtitle(line)),
                          onTap: weight
                              ? () => _weigh(line.product, replace: true)
                              : null,
                          trailing: weight
                              ? const Icon(Icons.edit_outlined)
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                      ),
                                      onPressed: () => notifier.decrease(id),
                                    ),
                                    Text('${line.quantity}'),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                      ),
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
