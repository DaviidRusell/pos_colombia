import 'product_import.dart';

abstract interface class ProductImportRepository {
  /// Aplica el plan completo en una sola transacción: o entra todo o nada.
  Future<void> apply(ImportPlan plan);
}
