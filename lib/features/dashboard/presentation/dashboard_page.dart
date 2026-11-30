import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/money.dart';
import '../../sales/presentation/sales_history_page.dart';
import '../domain/dashboard_models.dart';
import 'dashboard_providers.dart';
import 'sales_bar_chart.dart';
import '../../../core/units/units.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(dashboardPeriodProvider);
    final summary = ref.watch(dashboardSummaryProvider);
    final pending = ref.watch(pendingInvoicesProvider).value ?? 0;
    final lowStock = ref.watch(lowStockProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Resumen')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<DashboardPeriod>(
            showSelectedIcon: false,
            segments: [
              for (final p in DashboardPeriod.values)
                ButtonSegment(value: p, label: Text(p.label)),
            ],
            selected: {period},
            onSelectionChanged: (s) =>
                ref.read(dashboardPeriodProvider.notifier).select(s.first),
          ),
          const SizedBox(height: 12),
          if (pending > 0)
            Card(
              child: ListTile(
                leading: const Icon(Icons.warning_amber, color: Colors.orange),
                title: Text('$pending factura(s) sin emitir'),
                subtitle: const Text('Toca para revisarlas y reintentar'),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => const SalesHistoryPage()),
                ),
              ),
            ),
          summary.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text('Error: $e'),
            data: (data) => _SummaryBody(data: data),
          ),
          const SizedBox(height: 12),
          _LowStockCard(
            products: lowStock
                .map(
                  (p) =>
                      '${p.name} (${formatQuantityWithUnit(p.stock, p.unit)})',
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _SummaryBody extends StatelessWidget {
  const _SummaryBody({required this.data});
  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _Metric('Ventas', formatCop(data.total), Icons.payments),
            ),
            Expanded(
              child: _Metric(
                'N.° de ventas',
                '${data.salesCount}',
                Icons.receipt_long,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _Metric(
                'Ticket promedio',
                formatCop(data.averageTicket),
                Icons.shopping_basket,
              ),
            ),
            Expanded(
              child: _Metric(
                'Ganancia estimada',
                formatCop(data.profit),
                Icons.trending_up,
              ),
            ),
          ],
        ),
        if (data.hasMissingCost)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Hay productos vendidos sin costo registrado: la ganancia puede '
              'estar sobreestimada.',
              style: textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.period.chartTitle, style: textTheme.titleMedium),
                const SizedBox(height: 12),
                SizedBox(
                  height: 180,
                  child: SalesBarChart(
                    period: data.period,
                    buckets: data.buckets,
                  ),
                ),
              ],
            ),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Más vendidos', style: textTheme.titleMedium),
                if (data.topProducts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text('Sin ventas en este período'),
                  ),
                for (final p in data.topProducts)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(p.name),
                    subtitle: Text(formatCop(p.revenue)),
                    trailing: Text(
                      p.unit.isWeight
                          ? formatQuantityWithUnit(p.quantity, p.unit)
                          : '${p.quantity} uds',
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, this.icon);
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20),
            const SizedBox(height: 6),
            Text(label, style: textTheme.bodySmall),
            Text(
              value,
              style: textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _LowStockCard extends StatelessWidget {
  const _LowStockCard({required this.products});
  final List<String> products;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const maxShown = 5;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.inventory_2, size: 20),
                const SizedBox(width: 8),
                Text('Stock bajo', style: textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            if (products.isEmpty)
              const Text('Todo el inventario está por encima del mínimo'),
            for (final p in products.take(maxShown)) Text('• $p'),
            if (products.length > maxShown)
              Text(
                'y ${products.length - maxShown} más…',
                style: textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}
