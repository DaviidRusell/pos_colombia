import '../../../core/units/units.dart';

/// Producto vendible. Montos en pesos enteros, por [unit].
/// [stock] y [minStock] están en la unidad mínima (ver [UnitType]).
class Product {
  const Product({
    this.id,
    required this.barcode,
    required this.name,
    required this.price,
    this.cost = 0,
    this.taxPercent = 0,
    this.stock = 0,
    this.minStock = 0,
    this.unit = UnitType.unit,
  });

  final int? id;
  final String barcode;
  final String name;
  final int price;
  final int cost;
  final int taxPercent;
  final int stock;
  final int minStock;
  final UnitType unit;

  bool get isLowStock => stock <= minStock;
}
