import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/customer.dart';
import 'customer_form_page.dart';
import 'customer_providers.dart';

/// Elige un cliente. Devuelve un [Customer] con `pop`
/// ([Customer.finalConsumer] si se elige consumidor final).
class CustomerPickerPage extends ConsumerStatefulWidget {
  const CustomerPickerPage({super.key});

  @override
  ConsumerState<CustomerPickerPage> createState() => _CustomerPickerPageState();
}

class _CustomerPickerPageState extends ConsumerState<CustomerPickerPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customersProvider(_query));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cliente'),
        actions: [
          IconButton(
            tooltip: 'Nuevo cliente',
            icon: const Icon(Icons.person_add),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const CustomerFormPage()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Consumidor final'),
            subtitle: const Text(Customer.finalConsumerDocument),
            onTap: () => Navigator.of(context).pop(Customer.finalConsumer),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Buscar por nombre o documento',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: customers.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (items) => ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) => ListTile(
                  title: Text(items[i].name),
                  subtitle: Text(
                    '${items[i].documentType.label} ${items[i].document}',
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
