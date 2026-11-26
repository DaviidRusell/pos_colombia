import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../data/product_repository_impl.dart';
import '../domain/product.dart';
import '../domain/product_repository.dart';
import '../domain/product_usecases.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepositoryImpl(ref.watch(databaseProvider)),
);

final saveProductProvider = Provider(
  (ref) => SaveProduct(ref.watch(productRepositoryProvider)),
);

final archiveProductProvider = Provider(
  (ref) => ArchiveProduct(ref.watch(productRepositoryProvider)),
);

/// Texto de búsqueda actual en la lista de productos.
class ProductSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;
}

final productSearchProvider = NotifierProvider<ProductSearchNotifier, String>(
  ProductSearchNotifier.new,
);

final productsProvider = StreamProvider<List<Product>>((ref) {
  final query = ref.watch(productSearchProvider);
  return ref.watch(productRepositoryProvider).watchAll(query: query);
});

/// Búsqueda independiente de la lista principal, para selectores.
final productPickerProvider = StreamProvider.family<List<Product>, String>((
  ref,
  query,
) {
  return ref.watch(productRepositoryProvider).watchAll(query: query);
});
