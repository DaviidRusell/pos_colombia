import '../../../core/units/units.dart';

class DateRange {
  const DateRange(this.start, this.end);

  /// Inicio incluido.
  final DateTime start;

  /// Fin excluido.
  final DateTime end;
}

enum DashboardPeriod {
  today('Hoy', 'Ventas por hora'),
  week('7 días', 'Ventas por día'),
  month('Mes', 'Ventas por día del mes');

  const DashboardPeriod(this.label, this.chartTitle);
  final String label;
  final String chartTitle;

  DateRange rangeFor(DateTime now) {
    final day = DateTime(now.year, now.month, now.day);
    return switch (this) {
      DashboardPeriod.today => DateRange(
        day,
        DateTime(day.year, day.month, day.day + 1),
      ),
      DashboardPeriod.week => DateRange(
        DateTime(day.year, day.month, day.day - 6),
        DateTime(day.year, day.month, day.day + 1),
      ),
      DashboardPeriod.month => DateRange(
        DateTime(day.year, day.month, 1),
        DateTime(day.year, day.month + 1, 1),
      ),
    };
  }
}

class ChartBucket {
  const ChartBucket(this.label, this.value);
  final String label;
  final int value;
}

class TopProduct {
  const TopProduct({
    required this.name,
    required this.quantity,
    required this.revenue,
    required this.unit,
  });

  final String name;
  final int quantity;
  final int revenue;
  final UnitType unit;
}

class DashboardData {
  const DashboardData({
    required this.period,
    required this.salesCount,
    required this.total,
    required this.taxTotal,
    required this.profit,
    required this.hasMissingCost,
    required this.topProducts,
    required this.buckets,
  });

  final DashboardPeriod period;
  final int salesCount;
  final int total;
  final int taxTotal;

  /// Ventas sin IVA menos costo de lo vendido.
  final int profit;

  /// Hay ítems vendidos sin costo registrado: la ganancia puede estar inflada.
  final bool hasMissingCost;
  final List<TopProduct> topProducts;
  final List<ChartBucket> buckets;

  int get averageTicket => salesCount == 0 ? 0 : total ~/ salesCount;
}
