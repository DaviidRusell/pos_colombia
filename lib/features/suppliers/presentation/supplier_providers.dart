import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../data/supplier_repository_impl.dart';
import '../domain/supplier.dart';
import '../domain/supplier_repository.dart';
import '../domain/supplier_usecases.dart';

final supplierRepositoryProvider = Provider<SupplierRepository>(
  (ref) => SupplierRepositoryImpl(ref.watch(databaseProvider)),
);

final saveSupplierProvider = Provider(
  (ref) => SaveSupplier(ref.watch(supplierRepositoryProvider)),
);

final archiveSupplierProvider = Provider(
  (ref) => ArchiveSupplier(ref.watch(supplierRepositoryProvider)),
);

final suppliersProvider = StreamProvider<List<Supplier>>(
  (ref) => ref.watch(supplierRepositoryProvider).watchAll(),
);
