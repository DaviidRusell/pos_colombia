import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/barcode_scanner_view.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/product_form_page.dart';
import '../../products/presentation/product_picker_page.dart';
import '../../products/presentation/product_providers.dart';
import '../domain/movement_type.dart';
import '../domain/stock_movement.dart';
import 'inventory_providers.dart';
import '../../../core/units/units.dart';
import '../../scale/presentation/weight_dialog.dart';

class _CountEntry {
  const _CountEntry(this.name, this.label);
  final String name;
  final String label;
}

/// Conteo con cámara: cada cantidad ingresada se SUMA al stock existente.
class CountPage extends ConsumerStatefulWidget {
  const CountPage({super.key});

  @override
  ConsumerState<CountPage> createState() => _CountPageState();
}

class _CountPageState extends ConsumerState<CountPage> {
  bool _busy = false;
  final List<_CountEntry> _entries = [];

  Future<void> _handleCode(String code) async {
    if (_busy) return;
    _busy = true;
    setState(() {});
    try {
      final repository = ref.read(productRepositoryProvider);
      var product = await repository.findByBarcode(code);

      if (product == null) {
        if (!mounted) return;
        final create = await _askCreate(code);
        if (create != true || !mounted) return;
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => ProductFormPage(initialBarcode: code),
          ),
        );
        product = await repository.findByBarcode(code);
        if (product == null) return;
      }
      await _countProduct(product);
    } on AppException catch (e) {
      _showMessage(e.message);
    } finally {
      _busy = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _searchManually() async {
    if (_busy) return;
    _busy = true;
    setState(() {});
    try {
      final picked = await Navigator.of(context).push<Product>(
        MaterialPageRoute(builder: (_) => const ProductPickerPage()),
      );
      if (picked != null) await _countProduct(picked);
    } on AppException catch (e) {
      _showMessage(e.message);
    } finally {
      _busy = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _countProduct(Product product) async {
    if (!mounted) return;
    final int? quantity;
    if (product.unit.isWeight) {
      quantity = await showWeightDialog(
        context,
        product: product,
        showTotal: false,
        showCurrentStock: true,
        confirmLabel: 'Sumar',
      );
    } else {
      quantity = await showDialog<int>(
        context: context,
        builder: (_) => _QuantityDialog(product: product),
      );
    }
    if (quantity == null) return;
    await ref.read(registerMovementProvider)(
      StockMovement(
        productId: product.id!,
        type: MovementType.count,
        quantity: quantity,
      ),
    );
    if (!mounted) return;
    setState(
      () => _entries.insert(
        0,
        _CountEntry(
          product.name,
          '+${formatQuantityWithUnit(quantity!, product.unit)}',
        ),
      ),
    );
  }

  Future<bool?> _askCreate(String code) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Producto no registrado'),
        content: Text('El código $code no existe. ¿Quieres crearlo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Omitir'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conteo con cámara'),
        actions: [
          IconButton(
            tooltip: 'Buscar manualmente',
            icon: const Icon(Icons.search),
            onPressed: _searchManually,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: ClipRect(
              child: BarcodeScannerView(paused: _busy, onScanned: _handleCode),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Sesión: ${_entries.length} lecturas',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Expanded(
            flex: 2,
            child: _entries.isEmpty
                ? const Center(child: Text('Escanea un producto para empezar'))
                : ListView.separated(
                    itemCount: _entries.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) => ListTile(
                      dense: true,
                      title: Text(_entries[i].name),
                      trailing: Text(_entries[i].label),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _QuantityDialog extends StatefulWidget {
  const _QuantityDialog({required this.product});
  final Product product;

  @override
  State<_QuantityDialog> createState() => _QuantityDialogState();
}

class _QuantityDialogState extends State<_QuantityDialog> {
  final _quantity = TextEditingController(text: '1');
  String? _error;

  @override
  void initState() {
    super.initState();
    _quantity.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _quantity.text.length,
    );
  }

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  void _confirm() {
    final value = int.tryParse(_quantity.text.trim()) ?? 0;
    if (value <= 0) {
      setState(() => _error = 'Ingresa una cantidad mayor a cero');
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Stock actual: ${widget.product.stock}'),
          const SizedBox(height: 12),
          TextField(
            controller: _quantity,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: 'Cantidad a sumar',
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _confirm(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _confirm, child: const Text('Sumar')),
      ],
    );
  }
}
