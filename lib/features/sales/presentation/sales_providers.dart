import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../data/sale_repository_impl.dart';
import '../domain/cart.dart';
import '../domain/sale_repository.dart';
import '../domain/sale_summary.dart';
import '../domain/sale_usecases.dart';
import 'cart_notifier.dart';

import '../../../core/network/network_providers.dart';
import '../../invoicing/presentation/invoice_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/checkout_sale.dart';

final checkoutSaleProvider = Provider(
  (ref) => CheckoutSale(
    ref.watch(completeSaleProvider),
    ref.watch(issueInvoiceProvider),
    ref.watch(settingsRepositoryProvider),
    ref.watch(networkCheckerProvider),
  ),
);

final saleRepositoryProvider = Provider<SaleRepository>(
  (ref) => SaleRepositoryImpl(ref.watch(databaseProvider)),
);

final completeSaleProvider = Provider(
  (ref) => CompleteSale(ref.watch(saleRepositoryProvider)),
);

final salesHistoryProvider = StreamProvider<List<SaleSummary>>(
  (ref) => ref.watch(saleRepositoryProvider).watchRecent(),
);

final cartProvider = NotifierProvider<CartNotifier, Cart>(CartNotifier.new);
