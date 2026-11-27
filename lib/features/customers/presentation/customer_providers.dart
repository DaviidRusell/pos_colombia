import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../data/customer_repository_impl.dart';
import '../domain/customer.dart';
import '../domain/customer_repository.dart';
import '../domain/customer_usecases.dart';

final customerRepositoryProvider = Provider<CustomerRepository>(
  (ref) => CustomerRepositoryImpl(ref.watch(databaseProvider)),
);

final saveCustomerProvider = Provider(
  (ref) => SaveCustomer(ref.watch(customerRepositoryProvider)),
);

final archiveCustomerProvider = Provider(
  (ref) => ArchiveCustomer(ref.watch(customerRepositoryProvider)),
);

/// Lista de clientes filtrada por [query] (vacío = todos).
final customersProvider = StreamProvider.family<List<Customer>, String>((
  ref,
  query,
) {
  return ref.watch(customerRepositoryProvider).watchAll(query: query);
});
