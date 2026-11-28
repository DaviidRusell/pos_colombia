import 'dashboard_models.dart';

const _weekdayLabels = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

/// Agrupa ventas en barras: por hora (hoy) o por día (semana y mes).
List<ChartBucket> bucketize(
  DashboardPeriod period,
  DateRange range,
  Iterable<({DateTime at, int total})> sales,
) {
  switch (period) {
    case DashboardPeriod.today:
      final totals = List<int>.filled(24, 0);
      for (final s in sales) {
        totals[s.at.hour] += s.total;
      }
      return [for (var h = 0; h < 24; h++) ChartBucket('$h', totals[h])];

    case DashboardPeriod.week:
      final totals = List<int>.filled(7, 0);
      for (final s in sales) {
        final i = _daysBetween(range.start, s.at);
        if (i >= 0 && i < 7) totals[i] += s.total;
      }
      return [
        for (var i = 0; i < 7; i++)
          ChartBucket(
            _weekdayLabels[DateTime(
                  range.start.year,
                  range.start.month,
                  range.start.day + i,
                ).weekday -
                1],
            totals[i],
          ),
      ];

    case DashboardPeriod.month:
      final days = DateTime(range.start.year, range.start.month + 1, 0).day;
      final totals = List<int>.filled(days, 0);
      for (final s in sales) {
        final i = _daysBetween(range.start, s.at);
        if (i >= 0 && i < days) totals[i] += s.total;
      }
      return [
        for (var i = 0; i < days; i++) ChartBucket('${i + 1}', totals[i]),
      ];
  }
}

int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
