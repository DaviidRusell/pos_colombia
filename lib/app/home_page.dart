import 'package:material_ui/material_ui.dart';

import '../features/customers/presentation/customers_page.dart';
import '../features/inventory/presentation/inventory_page.dart';
import '../features/products/presentation/products_page.dart';
import '../features/sales/presentation/sales_page.dart';
import '../features/suppliers/presentation/suppliers_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  static const _pages = <Widget>[
    SalesPage(),
    ProductsPage(),
    InventoryPage(),
    CustomersPage(),
    SuppliersPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.point_of_sale),
            label: 'Venta',
          ),
          NavigationDestination(icon: Icon(Icons.sell), label: 'Productos'),
          NavigationDestination(
            icon: Icon(Icons.inventory_2),
            label: 'Inventario',
          ),
          NavigationDestination(icon: Icon(Icons.people), label: 'Clientes'),
          NavigationDestination(
            icon: Icon(Icons.local_shipping),
            label: 'Proveedores',
          ),
        ],
      ),
    );
  }
}
