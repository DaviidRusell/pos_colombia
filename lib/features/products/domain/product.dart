/// Producto vendible. Montos en pesos enteros.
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
  });

  final int? id;
  final String barcode;
  final String name;
  final int price;
  final int cost;
  final int taxPercent;
  final int stock;
  final int minStock;

  bool get isLowStock => stock <= minStock;
}
