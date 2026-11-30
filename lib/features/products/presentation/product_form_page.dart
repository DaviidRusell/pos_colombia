import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/units/units.dart';
import '../../../core/widgets/app_text_field.dart';
import '../domain/product.dart';
import 'product_providers.dart';

class ProductFormPage extends ConsumerStatefulWidget {
  const ProductFormPage({super.key, this.product, this.initialBarcode});
  final Product? product;
  final String? initialBarcode;

  @override
  ConsumerState<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends ConsumerState<ProductFormPage> {
  late UnitType _unit = widget.product?.unit ?? UnitType.unit;
  late final _barcode = TextEditingController(
    text: widget.product?.barcode ?? widget.initialBarcode,
  );
  late final _name = TextEditingController(text: widget.product?.name);
  late final _cost = TextEditingController(
    text: '${widget.product?.cost ?? 0}',
  );
  late final _price = TextEditingController(
    text: '${widget.product?.price ?? 0}',
  );
  late final _tax = TextEditingController(
    text: '${widget.product?.taxPercent ?? 0}',
  );
  late final _stock = TextEditingController(
    text: formatQuantity(widget.product?.stock ?? 0, _unit),
  );
  late final _minStock = TextEditingController(
    text: formatQuantity(widget.product?.minStock ?? 0, _unit),
  );

  @override
  void dispose() {
    for (final c in [_barcode, _name, _cost, _price, _tax, _stock, _minStock]) {
      c.dispose();
    }
    super.dispose();
  }

  int _int(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  int _quantity(String label, TextEditingController c) {
    final text = c.text.trim();
    if (text.isEmpty) return 0;
    final value = parseQuantity(text, _unit);
    if (value == null) throw ValidationException('$label no es válido');
    return value;
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref.read(saveProductProvider)(
        Product(
          id: widget.product?.id,
          barcode: _barcode.text,
          name: _name.text,
          cost: _int(_cost),
          price: _int(_price),
          taxPercent: _int(_tax),
          stock: _quantity('El stock', _stock),
          minStock: _quantity('El stock mínimo', _minStock),
          unit: _unit,
        ),
      );
      navigator.pop();
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _archive() async {
    final navigator = Navigator.of(context);
    await ref.read(archiveProductProvider)(widget.product!.id!);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.product != null;
    final per = _unit.isWeight ? ' por ${_unit.symbol}' : '';
    final inUnit = _unit.isWeight ? ' (${_unit.symbol})' : '';

    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Editar producto' : 'Nuevo producto'),
        actions: [
          if (editing)
            IconButton(icon: const Icon(Icons.archive), onPressed: _archive),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(label: 'Código de barras', controller: _barcode),
          AppTextField(label: 'Nombre', controller: _name),
          if (editing)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Se vende por: ${_unit.label}'),
              subtitle: const Text('La unidad no se puede cambiar después'),
            )
          else ...[
            const Text('Se vende por'),
            const SizedBox(height: 8),
            SegmentedButton<UnitType>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: UnitType.unit, label: Text('Unidad')),
                ButtonSegment(value: UnitType.kg, label: Text('Kilo')),
                ButtonSegment(value: UnitType.lb, label: Text('Libra')),
              ],
              selected: {_unit},
              onSelectionChanged: (s) => setState(() => _unit = s.first),
            ),
            const SizedBox(height: 12),
          ],
          AppTextField(label: 'Costo$per', controller: _cost, number: true),
          AppTextField(
            label: 'Precio de venta (IVA incluido)$per',
            controller: _price,
            number: true,
          ),
          AppTextField(label: 'IVA %', controller: _tax, number: true),
          Wrap(
            spacing: 8,
            children: [
              for (final v in [0, 5, 19])
                ActionChip(
                  label: Text('$v%'),
                  onPressed: () => setState(() => _tax.text = '$v'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Stock inicial$inUnit',
            controller: _stock,
            number: !_unit.isWeight,
            decimal: _unit.isWeight,
          ),
          AppTextField(
            label: 'Stock mínimo$inUnit',
            controller: _minStock,
            number: !_unit.isWeight,
            decimal: _unit.isWeight,
          ),
          FilledButton(onPressed: _save, child: const Text('Guardar')),
        ],
      ),
    );
  }
}
