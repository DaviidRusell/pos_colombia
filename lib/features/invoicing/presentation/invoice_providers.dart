import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/network/network_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../data/invoice_repository_impl.dart';
import '../data/simulated_invoice_provider.dart';
import '../domain/invoice_models.dart';
import '../domain/invoice_provider.dart';
import '../domain/invoice_repository.dart';
import '../domain/issue_invoice.dart';

/// Proveedor de facturación en uso. Para pasar a producción, se cambia aquí.
final invoiceGatewayProvider = Provider<InvoiceProvider>(
  (ref) => SimulatedInvoiceProvider(),
);

final invoiceRepositoryProvider = Provider<InvoiceRepository>(
  (ref) => InvoiceRepositoryImpl(ref.watch(databaseProvider)),
);

final issueInvoiceProvider = Provider(
  (ref) => IssueInvoice(
    ref.watch(invoiceRepositoryProvider),
    ref.watch(invoiceGatewayProvider),
    ref.watch(settingsRepositoryProvider),
    ref.watch(networkCheckerProvider),
  ),
);

final retryPendingInvoicesProvider = Provider(
  (ref) => RetryPendingInvoices(
    ref.watch(invoiceRepositoryProvider),
    ref.watch(issueInvoiceProvider),
  ),
);

final invoiceDocumentProvider = FutureProvider.autoDispose
    .family<InvoiceDocument?, int>(
      (ref, saleId) =>
          ref.watch(invoiceRepositoryProvider).findDocument(saleId),
    );
