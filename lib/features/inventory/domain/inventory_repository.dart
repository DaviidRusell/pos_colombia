import 'stock_movement.dart';

abstract interface class InventoryRepository {
  Stream<List<StockMovement>> watchHistory({int limit = 200});

  /// Guarda el movimiento y actualiza el stock en una sola transacción.
  /// Lanza [InsufficientStockException] si el stock quedaría negativo.
  Future<void> register(StockMovement movement);
}
