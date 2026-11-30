import '../../../core/units/units.dart';
import 'movement_type.dart';

/// Movimiento de inventario. [productName], [supplierName] y [unit] solo se
/// llenan al leer el historial. [quantity] está en la unidad mínima del producto.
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
    this.unit = UnitType.unit,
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
  final UnitType unit;
}
