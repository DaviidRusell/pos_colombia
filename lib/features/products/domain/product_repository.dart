import 'product.dart';

abstract interface class ProductRepository {
  Stream<List<Product>> watchAll({String query = ''});
  Future<Product?> findByBarcode(String barcode);

  /// Crea o actualiza. Lanza [DuplicateBarcodeException] si el código existe.
  Future<int> save(Product product);

  /// Archiva el producto (no se borra, conserva el historial).
  Future<void> archive(int id);

  /// Todos los productos activos, ordenados por nombre.
  Future<List<Product>> listAll();
}
