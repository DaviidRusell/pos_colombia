import 'dashboard_models.dart';

abstract interface class DashboardRepository {
  /// Resumen del período. Se vuelve a emitir cuando cambian las ventas.
  Stream<DashboardData> watchSummary(DashboardPeriod period);

  /// Cantidad de ventas con factura sin emitir (pendiente o con error).
  Stream<int> watchPendingInvoices();
}
