import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/movement_type.dart';
import 'inventory_providers.dart';
import 'movement_form_page.dart';
import 'count_page.dart';
import '../../../core/units/units.dart';

class InventoryPage extends ConsumerWidget {
  const InventoryPage({super.key});

  Future<void> _chooseType(BuildContext context) async {
    final type = await showModalBottomSheet<MovementType>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final t in MovementType.values.where((t) => t.manual))
              ListTile(
                leading: Icon(
                  t.increasesStock ? Icons.add_circle : Icons.remove_circle,
                ),
                title: Text(t.label),
                onTap: () => Navigator.of(context).pop(t),
              ),
          ],
        ),
      ),
    );
    if (type != null && context.mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => MovementFormPage(type: type)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movements = ref.watch(movementsProvider);
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(
              context,
            ).push<void>(MaterialPageRoute(builder: (_) => const CountPage())),
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Conteo'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _chooseType(context),
        icon: const Icon(Icons.swap_vert),
        label: const Text('Movimiento'),
      ),
      body: movements.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) => items.isEmpty
            ? const Center(child: Text('Sin movimientos'))
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final m = items[i];
                  final sign = m.type.increasesStock ? '+' : '-';
                  return ListTile(
                    title: Text(
                      '${m.productName}  $sign'
                      '${formatQuantityWithUnit(m.quantity, m.unit)}',
                    ),
                    subtitle: Text(
                      [
                        m.type.label,
                        if (m.supplierName != null) m.supplierName!,
                        if (m.reason.isNotEmpty) m.reason,
                        if (m.createdAt != null)
                          dateFormat.format(m.createdAt!),
                      ].join(' · '),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
