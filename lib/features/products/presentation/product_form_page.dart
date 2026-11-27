import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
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
    text: '${widget.product?.stock ?? 0}',
  );
  late final _minStock = TextEditingController(
    text: '${widget.product?.minStock ?? 0}',
  );

  @override
  void dispose() {
    for (final c in [_barcode, _name, _cost, _price, _tax, _stock, _minStock]) {
      c.dispose();
    }
    super.dispose();
  }

  int _int(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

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
          stock: _int(_stock),
          minStock: _int(_minStock),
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

  Widget _field(String label, TextEditingController c, {bool number = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          keyboardType: number ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final editing = widget.product != null;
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
          _field('Código de barras', _barcode),
          _field('Nombre', _name),
          _field('Costo', _cost, number: true),
          _field('Precio de venta (IVA incluido)', _price, number: true),
          _field('IVA %', _tax, number: true),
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
          _field('Stock inicial', _stock, number: true),
          _field('Stock mínimo', _minStock, number: true),
          FilledButton(onPressed: _save, child: const Text('Guardar')),
        ],
      ),
    );
  }
}
