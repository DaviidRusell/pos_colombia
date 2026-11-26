import 'movement_type.dart';

/// Movimiento de inventario. [productName] y [supplierName] solo se llenan
/// al leer el historial, para mostrarlos en pantalla.
class StockMovement {
  const StockMovement({
    this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    this.unitCost,
    this.supplierId,
    this.reason = '',
    this.createdAt,
    this.productName = '',
    this.supplierName,
  });

  final int? id;
  final int productId;
  final MovementType type;
  final int quantity;
  final int? unitCost;
  final int? supplierId;
  final String reason;
  final DateTime? createdAt;
  final String productName;
  final String? supplierName;
}
