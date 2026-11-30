import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'product_providers.dart';
import '../../../core/units/units.dart';

/// Pantalla para elegir un producto. Devuelve el [Product] con `pop`.
class ProductPickerPage extends ConsumerStatefulWidget {
  const ProductPickerPage({super.key});

  @override
  ConsumerState<ProductPickerPage> createState() => _ProductPickerPageState();
}

class _ProductPickerPageState extends ConsumerState<ProductPickerPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productPickerProvider(_query));
    return Scaffold(
      appBar: AppBar(title: const Text('Elegir producto')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Buscar por nombre o código',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: products.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (items) => ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) => ListTile(
                  title: Text(items[i].name),
                  subtitle: Text(
                    '${items[i].barcode} · Stock '
                    '${formatQuantityWithUnit(items[i].stock, items[i].unit)}',
                  ),
                  onTap: () => Navigator.of(context).pop(items[i]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
