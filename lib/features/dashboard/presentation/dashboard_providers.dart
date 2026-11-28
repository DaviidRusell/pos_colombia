import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/product_providers.dart';
import '../data/dashboard_repository_impl.dart';
import '../domain/dashboard_models.dart';
import '../domain/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepositoryImpl(ref.watch(databaseProvider)),
);

class DashboardPeriodNotifier extends Notifier<DashboardPeriod> {
  @override
  DashboardPeriod build() => DashboardPeriod.today;

  void select(DashboardPeriod period) => state = period;
}

final dashboardPeriodProvider =
    NotifierProvider<DashboardPeriodNotifier, DashboardPeriod>(
      DashboardPeriodNotifier.new,
    );

final dashboardSummaryProvider = StreamProvider.autoDispose<DashboardData>((
  ref,
) {
  final period = ref.watch(dashboardPeriodProvider);
  return ref.watch(dashboardRepositoryProvider).watchSummary(period);
});

final pendingInvoicesProvider = StreamProvider.autoDispose<int>(
  (ref) => ref.watch(dashboardRepositoryProvider).watchPendingInvoices(),
);

final lowStockProvider = StreamProvider.autoDispose<List<Product>>(
  (ref) => ref
      .watch(productRepositoryProvider)
      .watchAll()
      .map((all) => all.where((p) => p.isLowStock).toList()),
);
