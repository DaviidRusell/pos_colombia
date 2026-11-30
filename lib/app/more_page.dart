import 'package:material_ui/material_ui.dart';

import '../features/customers/presentation/customers_page.dart';
import '../features/sales/presentation/sales_history_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/suppliers/presentation/suppliers_page.dart';
import '../features/printing/presentation/printer_settings_page.dart';
import '../features/data_transfer/presentation/data_page.dart';
import '../features/scale/presentation/scale_page.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Más')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Historial de ventas y facturas'),
            onTap: () => _open(context, const SalesHistoryPage()),
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Clientes'),
            onTap: () => _open(context, const CustomersPage()),
          ),
          ListTile(
            leading: const Icon(Icons.local_shipping),
            title: const Text('Proveedores'),
            onTap: () => _open(context, const SuppliersPage()),
          ),
          ListTile(
            leading: const Icon(Icons.print),
            title: const Text('Impresora'),
            onTap: () => _open(context, const PrinterSettingsPage()),
          ),
          ListTile(
            leading: const Icon(Icons.import_export),
            title: const Text('Datos y copias de seguridad'),
            onTap: () => _open(context, const DataPage()),
          ),
          ListTile(
            leading: const Icon(Icons.scale),
            title: const Text('Báscula'),
            onTap: () => _open(context, const ScalePage()),
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configuración'),
            onTap: () => _open(context, const SettingsPage()),
          ),
        ],
      ),
    );
  }
}
