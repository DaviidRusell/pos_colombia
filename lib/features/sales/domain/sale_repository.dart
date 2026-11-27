import 'cart.dart';
import 'sale_summary.dart';

abstract interface class SaleRepository {
  /// Guarda venta, ítems y descuento de stock en una sola transacción.
  /// Devuelve el id de la venta.
  Future<int> create(Cart cart);

  Stream<List<SaleSummary>> watchRecent({int limit = 100});
}
