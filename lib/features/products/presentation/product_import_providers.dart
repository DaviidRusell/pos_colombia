import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../data/product_import_repository_impl.dart';
import '../domain/product_import_repository.dart';
import '../domain/product_import_usecases.dart';
import 'product_providers.dart';

final productImportRepositoryProvider = Provider<ProductImportRepository>(
  (ref) => ProductImportRepositoryImpl(ref.watch(databaseProvider)),
);

final exportProductsCsvProvider = Provider(
  (ref) => ExportProductsCsv(ref.watch(productRepositoryProvider)),
);

final planProductImportProvider = Provider(
  (ref) => PlanProductImport(ref.watch(productRepositoryProvider)),
);

final applyProductImportProvider = Provider(
  (ref) => ApplyProductImport(ref.watch(productImportRepositoryProvider)),
);
