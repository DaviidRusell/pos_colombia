import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/units/units.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/product_picker_page.dart';
import '../../scale/presentation/weight_dialog.dart';
import '../../suppliers/presentation/supplier_providers.dart';
import '../domain/movement_type.dart';
import '../domain/stock_movement.dart';
import 'inventory_providers.dart';

class MovementFormPage extends ConsumerStatefulWidget {
  const MovementFormPage({super.key, required this.type});
  final MovementType type;

  @override
  ConsumerState<MovementFormPage> createState() => _MovementFormPageState();
}

class _MovementFormPageState extends ConsumerState<MovementFormPage> {
  final _quantity = TextEditingController();
  final _unitCost = TextEditingController();
  final _reason = TextEditingController();
  Product? _product;
  int? _supplierId;

  UnitType get _unit => _product?.unit ?? UnitType.unit;

  @override
  void dispose() {
    _quantity.dispose();
    _unitCost.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickProduct() async {
    final picked = await Navigator.of(context).push<Product>(
      MaterialPageRoute(builder: (_) => const ProductPickerPage()),
    );
    if (picked != null) {
      setState(() {
        _product = picked;
        _quantity.clear();
      });
    }
  }

  Future<void> _useScale() async {
    final product = _product;
    if (product == null) return;
    final quantity = await showWeightDialog(
      context,
      product: product,
      showTotal: false,
      showCurrentStock: true,
      confirmLabel: 'Usar peso',
    );
    if (quantity != null) {
      setState(() => _quantity.text = formatQuantity(quantity, product.unit));
    }
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final product = _product;
    if (product == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Elige un producto')),
      );
      return;
    }
    try {
      await ref.read(registerMovementProvider)(
        StockMovement(
          productId: product.id!,
          type: widget.type,
          quantity: parseQuantity(_quantity.text, product.unit) ?? 0,
          unitCost: widget.type == MovementType.entry
              ? int.tryParse(_unitCost.text.trim())
              : null,
          supplierId: widget.type.usesSupplier ? _supplierId : null,
          reason: _reason.text,
        ),
      );
      navigator.pop();
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = widget.type;
    final suppliers = ref.watch(suppliersProvider).value ?? const [];
    final weight = _unit.isWeight;

    return Scaffold(
      appBar: AppBar(title: Text(type.label)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          OutlinedButton.icon(
            onPressed: _pickProduct,
            icon: const Icon(Icons.inventory_2_outlined),
            label: Text(
              _product == null
                  ? 'Elegir producto'
                  : '${_product!.name} (stock '
                        '${formatQuantityWithUnit(_product!.stock, _unit)})',
            ),
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: weight ? 'Cantidad (${_unit.symbol})' : 'Cantidad',
            controller: _quantity,
            number: !weight,
            decimal: weight,
          ),
          if (weight)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _useScale,
                icon: const Icon(Icons.scale),
                label: const Text('Pesar'),
              ),
            ),
          if (type == MovementType.entry)
            AppTextField(
              label: weight
                  ? 'Costo por ${_unit.symbol} (opcional)'
                  : 'Costo unitario (opcional)',
              controller: _unitCost,
              number: true,
            ),
          if (type.usesSupplier) ...[
            DropdownMenu<int>(
              expandedInsets: EdgeInsets.zero,
              label: const Text('Proveedor (opcional)'),
              dropdownMenuEntries: [
                for (final s in suppliers)
                  DropdownMenuEntry(value: s.id!, label: s.name),
              ],
              onSelected: (v) => _supplierId = v,
            ),
            const SizedBox(height: 12),
          ],
          if (type.requiresReason)
            AppTextField(label: 'Motivo', controller: _reason),
          FilledButton(onPressed: _save, child: const Text('Registrar')),
        ],
      ),
    );
  }
}
