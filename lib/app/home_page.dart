import 'package:material_ui/material_ui.dart';

import '../features/inventory/presentation/inventory_page.dart';
import '../features/products/presentation/products_page.dart';
import '../features/sales/presentation/sales_page.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import 'more_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  static const _pages = <Widget>[
    SalesPage(),
    DashboardPage(),
    ProductsPage(),
    InventoryPage(),
    MorePage(),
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
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Resumen'),
          NavigationDestination(icon: Icon(Icons.sell), label: 'Productos'),
          NavigationDestination(
            icon: Icon(Icons.inventory_2),
            label: 'Inventario',
          ),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'Más'),
        ],
      ),
    );
  }
}
