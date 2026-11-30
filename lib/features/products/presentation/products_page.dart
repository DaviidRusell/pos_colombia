import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'product_form_page.dart';
import 'product_providers.dart';
import '../../../core/units/units.dart';
import '../../../core/utils/money.dart';

class ProductsPage extends ConsumerWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ProductFormPage()),
        ),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Buscar por nombre o código',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) =>
                  ref.read(productSearchProvider.notifier).update(v),
            ),
          ),
          Expanded(
            child: products.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (items) => items.isEmpty
                  ? const Center(child: Text('Sin productos'))
                  : ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final p = items[i];
                        return ListTile(
                          title: Text(p.name),
                          subtitle: Text(
                            '${p.barcode} · IVA ${p.taxPercent}% · '
                            'Stock ${formatQuantityWithUnit(p.stock, p.unit)}',
                          ),
                          trailing: Text(
                            p.unit.isWeight
                                ? '${formatCop(p.price)}/${p.unit.symbol}'
                                : formatCop(p.price),
                          ),
                          leading: p.isLowStock
                              ? const Icon(
                                  Icons.warning_amber,
                                  color: Colors.orange,
                                )
                              : null,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ProductFormPage(product: p),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
